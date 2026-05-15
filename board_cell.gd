class_name BoardCell
extends Button

@onready var background_color_rect: ColorRect = $BackgroundColor
@onready var current_puzzle_piece_texture: TextureRect = $CurrentPuzzlePiece

@export var cell_coords: Vector2i = Vector2i.ZERO

var key_color: Color = Color.WHITE:
	set(value):
		background_color_rect.color = value

var current_piece_color: Color = Color.TRANSPARENT:
	set(value):
		current_piece_color = value
		_update_visuals()

var is_correct: bool = false:
	set(value):
		is_correct = value
		if is_correct:
			disabled = true
			#current_puzzle_piece_texture.visible = false
			set_highlight(false) 
		else:
			disabled = false
			current_puzzle_piece_texture.visible = true
			_update_visuals()

signal cell_selected(cell_node: BoardCell)

const HIGHLIGHT_OFFSET: Vector2 = Vector2(5, -5)

var _is_highlighted: bool = false 
var _original_texture_position: Vector2
var _highlight_tween: Tween = null

func _ready():
	pressed.connect(_on_board_cell_pressed)
	_update_visuals()
	
	if is_correct:
		is_correct = true
	
	call_deferred("initialize_original_texture_position")

func initialize_original_texture_position():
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
		_highlight_tween.tween_property(current_puzzle_piece_texture, "position", _original_texture_position + HIGHLIGHT_OFFSET, 0.15)
	else:
		_highlight_tween.tween_property(current_puzzle_piece_texture, "position", _original_texture_position, 0.15)
	_highlight_tween.tween_callback(func(): _highlight_tween = null)

func _on_board_cell_pressed():
	print(cell_coords)
	if current_piece_color == Color.TRANSPARENT:
		print("퍼즐이 없는 곳입니다")
	elif not is_correct:
		cell_selected.emit(self)
	else:
		print("정답 처리된 셀은 선택할 수 없습니다.")

func set_puzzle_texture(texture: Texture2D, color: Color):
	current_puzzle_piece_texture.texture = texture
	current_piece_color = color
