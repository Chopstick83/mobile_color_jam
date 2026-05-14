# res://piece.gd
class_name GamePiece 
extends TextureButton

# ... (기존 변수 및 @onready 선언) ...
@onready var background_color_rect: ColorRect = $BackgroundColor
@onready var current_puzzle_piece_texture: TextureRect = $CurrentPuzzlePiece
@onready var highlight_rect: ColorRect = $Highlight 

@export var cell_coords: Vector2i = Vector2i.ZERO
@export var var_key_color: Color = Color.WHITE

var current_piece_color: Color = Color.TRANSPARENT:
	set(value):
		current_piece_color = value
		_update_visuals()

var is_correct: bool = false:
	set(value):
		is_correct = value
		if is_correct:
			disabled = true
			current_puzzle_piece_texture.visible = false
			set_highlight(false) # <- 정답 처리 시 강조 해제 (위치 복구)
		else:
			disabled = false
			current_puzzle_piece_texture.visible = true
			_update_visuals()

signal cell_selected(cell_node: GamePiece)

const HIGHLIGHT_OFFSET: Vector2 = Vector2(5, -5)

var _is_highlighted: bool = false 
var _original_position: Vector2   
var _highlight_tween: Tween = null # <-- Tween 인스턴스를 저장할 변수 추가


func _ready():
	pressed.connect(_on_GamePiece_pressed)
	_update_visuals()
	
	if is_correct:
		is_correct = true
	
	background_color_rect.color = var_key_color
	
	call_deferred("initialize_original_position")
	
func initialize_original_position():
	_original_position = position

func _update_visuals():
	if current_piece_color != Color.TRANSPARENT:
		current_puzzle_piece_texture.modulate = current_piece_color
		current_puzzle_piece_texture.visible = true
	else:
		current_puzzle_piece_texture.visible = false

# set_highlight 함수 재구현 (상태 및 원래 위치 기반)
func set_highlight(enable: bool):
	if _is_highlighted == enable:
		return

	_is_highlighted = enable
	
	# 기존 Tween이 있다면 중지
	if _highlight_tween != null and _highlight_tween.is_running(): # <-- _highlight_tween 변수 사용
		_highlight_tween.kill()
		_highlight_tween = null # <-- Tween이 끝나면 변수 초기화

	# 새로운 Tween 생성
	_highlight_tween = create_tween() # <-- Tween 인스턴스 저장
	_highlight_tween.set_trans(Tween.TRANS_QUAD)
	_highlight_tween.set_ease(Tween.EASE_OUT)

	if enable:
		_highlight_tween.tween_property(self, "position", _original_position + HIGHLIGHT_OFFSET, 0.15)
	else:
		_highlight_tween.tween_property(self, "position", _original_position, 0.15)
	
	# Tween이 완료될 때 _highlight_tween 변수를 다시 null로 설정 (선택 사항, 깔끔한 관리를 위함)
	_highlight_tween.tween_callback(func(): _highlight_tween = null)


func _on_GamePiece_pressed():
	if not is_correct:
		cell_selected.emit(self)
	else:
		print("정답 처리된 셀은 선택할 수 없습니다.")

func set_puzzle_texture(texture: Texture2D, color: Color):
	current_puzzle_piece_texture.texture = texture
	current_piece_color = color
