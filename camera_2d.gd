extends Camera2D

# 줌 속도 조절을 위한 상수
const ZOOM_SPEED = 0.001
const MIN_ZOOM = 1.0
const MAX_ZOOM = 2.0

# 터치 상태 추적을 위한 변수
var active_touches = {} # { index: Vector2(position) }
var initial_pinch_distance = 0.0
var initial_zoom_level = Vector2(1, 1)

# 마우스 드래그를 위한 변수 (PC 테스트용)
var dragging_mouse = false

func _ready():
	make_current()
	# 터치 이벤트를 멀티 터치로 받을 수 있도록 설정 (필요한 경우)
	# Project Settings -> Input -> Use Mouse as Touchscreen -> "Enable" 로 설정되어 있는지 확인
	# 또는 Project Settings -> Input Devices -> Pointing -> Emulate Touch From Mouse를 활성화할 수도 있습니다.
	# 하지만 실제 모바일에서는 InputEventScreenTouch/Drag/PanGesture가 자동으로 발생합니다.
	
	limit_left = 0
	limit_top = 0
	limit_right = get_viewport_rect().size.x
	limit_bottom = get_viewport_rect().size.y

	# 맵의 시작점에 카메라를 배치
	position = Vector2(limit_left, limit_top) # 또는 맵의 중심


func _input(event):
	# --- 마우스 클릭/릴리즈 처리 (PC 테스트용) ---
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			dragging_mouse = event.pressed
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom *= (1.0 - ZOOM_SPEED * 10)
			zoom.x = clamp(zoom.x, MIN_ZOOM, MAX_ZOOM)
			zoom.y = clamp(zoom.y, MIN_ZOOM, MAX_ZOOM)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom *= (1.0 + ZOOM_SPEED * 10)
			zoom.x = clamp(zoom.x, MIN_ZOOM, MAX_ZOOM)
			zoom.y = clamp(zoom.y, MIN_ZOOM, MAX_ZOOM)

	# --- 마우스 이동 처리 (PC 테스트용) ---
	elif event is InputEventMouseMotion:
		if dragging_mouse:
			position -= event.relative * zoom
			
	# --- 터치 이벤트 처리 ---
	elif event is InputEventScreenTouch:
		if event.pressed:
			active_touches[event.index] = event.position
		else:
			if active_touches.has(event.index):
				active_touches.erase(event.index)
			# 손가락이 떨어질 때 핀치 관련 변수 초기화
			if active_touches.size() < 2:
				initial_pinch_distance = 0.0
				initial_zoom_level = zoom # 마지막 줌 레벨로 초기화

	# --- 터치 드래그/핀치 제스처 처리 ---
	# Godot 4.x에서는 InputEventPanGesture를 사용하는 것이 가장 좋습니다.
	# InputEventScreenDrag는 터치 개수를 확인하여 이동 또는 핀치로 분기합니다.
	elif event is InputEventScreenDrag:
		# 터치 개수를 확인하여 드래그 (이동) 또는 핀치로 분리
		if active_touches.size() == 1:
			# 한 손가락 드래그 (카메라 이동)
			position -= event.relative * zoom
		elif active_touches.size() >= 2:
			# 두 손가락 이상 드래그 (핀치 제스처를 직접 구현하거나 InputEventPanGesture를 기다림)
			# 여기서는 InputEventPanGesture를 사용하는 것이 더 정확하므로,
			# active_touches를 업데이트하는 용도로만 사용하고 실제 핀치는 _process에서 처리합니다.
			if active_touches.has(event.index):
				active_touches[event.index] = event.position

	# --- InputEventPanGesture (자동 핀치 제스처 감지) ---
	# 이 이벤트는 Godot이 자동으로 멀티 터치 핀치 제스처를 감지했을 때 발생합니다.
	elif event is InputEventPanGesture:
		# 이 이벤트는 이미 핀치 제스처로 감지된 것이므로, 터치 개수를 다시 확인할 필요 없음
		zoom *= event.magnification
		zoom.x = clamp(zoom.x, MIN_ZOOM, MAX_ZOOM)
		zoom.y = clamp(zoom.y, MIN_ZOOM, MAX_ZOOM)
		# 핀치 제스처가 발생했으니, 드래그 이동은 이 시점부터 멈춰야 함 (InputEventScreenDrag를 무시)
		return # 이 이벤트를 처리했으니 더 이상 다른 드래그 이벤트로 이어지지 않도록 함

	# --- 직접 핀치 제스처 구현 (InputEventPanGesture가 정확히 작동하지 않을 경우 대비) ---
	# _process 함수에서 active_touches를 사용하여 핀치 로직을 구현하는 것이 더 좋음
	# _input에서는 이벤트가 순차적으로 오기 때문에 현재 터치 상태를 정확히 반영하기 어려울 수 있음.
	# 하지만 간단한 구현을 위해 여기에 포함합니다.
	if active_touches.size() >= 2:
		var touch_indices = active_touches.keys().slice(0, 2) # 첫 두 개의 터치만 사용
		var touch1_pos = active_touches[touch_indices[0]]
		var touch2_pos = active_touches[touch_indices[1]]
		
		var current_pinch_distance = touch1_pos.distance_to(touch2_pos)
		
		if initial_pinch_distance == 0.0:
			initial_pinch_distance = current_pinch_distance
			initial_zoom_level = zoom # 현재 줌 레벨 저장
		else:
			var zoom_factor = current_pinch_distance / initial_pinch_distance

			# 이전 줌 레벨에 새로운 팩터를 곱하여 최종 줌 레벨을 결정
			var target_zoom = initial_zoom_level * zoom_factor
			
			zoom = target_zoom
			
			zoom.x = clamp(zoom.x, MIN_ZOOM, MAX_ZOOM)
			zoom.y = clamp(zoom.y, MIN_ZOOM, MAX_ZOOM)
			
	elif active_touches.size() < 2:
		# 두 손가락이 모두 떨어지거나 하나만 남았을 때 초기화
		initial_pinch_distance = 0.0
