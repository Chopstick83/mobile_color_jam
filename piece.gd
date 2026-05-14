class_name GamePiece 
extends TextureButton

@onready var background_color_rect: ColorRect = $BackgroundColor
@onready var current_puzzle_piece_texture: TextureRect = $CurrentPuzzlePiece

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
			set_highlight(false) 
		else:
			disabled = false
			current_puzzle_piece_texture.visible = true
			_update_visuals()

signal cell_selected(cell_node: GamePiece)

const HIGHLIGHT_OFFSET: Vector2 = Vector2(5, -5)

var _is_highlighted: bool = false 
var _original_texture_position: Vector2
var _highlight_tween: Tween = null


func _ready():
	pressed.connect(_on_GamePiece_pressed)
	_update_visuals()
	
	if is_correct:
		is_correct = true
	
	background_color_rect.color = var_key_color
	
	# 변경: _original_texture_position을 초기화하는 함수를 지연 호출
	call_deferred("initialize_original_texture_position")

# 추가: _original_texture_position을 초기화하는 함수
func initialize_original_texture_position():
	# TextureRect의 초기 position을 저장합니다.
	_original_texture_position = current_puzzle_piece_texture.position

func _update_visuals():
	if current_piece_color != Color.TRANSPARENT:
		current_puzzle_piece_texture.modulate = current_piece_color
		current_puzzle_piece_texture.visible = true
	else:
		current_puzzle_piece_texture.visible = false

func set_highlight(enable: bool):
	if _is_highlighted == enable:
		return

	_is_highlighted = enable
	
	if _highlight_tween != null and _highlight_tween.is_running():
		_highlight_tween.kill()
		_highlight_tween = null

	_highlight_tween = create_tween()
	_highlight_tween.set_trans(Tween.TRANS_QUAD)
	_highlight_tween.set_ease(Tween.EASE_OUT)

	if enable:
		# ----------------------------------------------------
		# 변경: current_puzzle_piece_texture의 position을 애니메이션
		_highlight_tween.tween_property(current_puzzle_piece_texture, "position", _original_texture_position + HIGHLIGHT_OFFSET, 0.15)
		# ----------------------------------------------------
	else:
		# ----------------------------------------------------
		# 변경: current_puzzle_piece_texture의 position을 원래 위치로 복구
		_highlight_tween.tween_property(current_puzzle_piece_texture, "position", _original_texture_position, 0.15)
		# ----------------------------------------------------
	
	_highlight_tween.tween_callback(func(): _highlight_tween = null)

func _on_GamePiece_pressed():
	if not is_correct:
		cell_selected.emit(self)
	else:
		print("정답 처리된 셀은 선택할 수 없습니다.")

func set_puzzle_texture(texture: Texture2D, color: Color):
	current_puzzle_piece_texture.texture = texture
	current_piece_color = color
