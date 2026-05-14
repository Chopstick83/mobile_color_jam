class_name GamePiece
extends TextureButton

@onready var background_color_rect: ColorRect = $BackgroundColor
@onready var current_puzzle_piece_texture: TextureRect = $CurrentPuzzlePiece
@onready var highlight_rect: ColorRect = $Highlight

@export var cell_coords: Vector2i = Vector2i.ZERO # 보드 내에서의 (x, y) 좌표
@export var key_color: Color = Color.WHITE       # 이 칸의 정답 색상

# 현재 이 퍼즐 조각이 가지고 있는 색상 (사용자가 선택한 색상)
var current_piece_color: Color = Color.TRANSPARENT:
	set(value):
		current_piece_color = value
		_update_visuals() # 색상 변경 시 비주얼 업데이트

var is_correct: bool = false:                  # 이 칸의 퍼즐이 정답인지 여부
	set(value):
		is_correct = value
		if is_correct:
			disabled = true
			current_puzzle_piece_texture.visible = false
			highlight_rect.visible = false
		else:
			disabled = false
			current_puzzle_piece_texture.visible = true
			_update_visuals()

signal cell_selected(cell_node: GamePiece)

func _ready():
	pressed.connect(_on_BoardButton_pressed)
	_update_visuals()
	
	if is_correct:
		is_correct = true
	
	background_color_rect.color = key_color


func _update_visuals():
	if current_piece_color != Color.TRANSPARENT:
		current_puzzle_piece_texture.modulate = current_piece_color
		current_puzzle_piece_texture.visible = true
	else:
		current_puzzle_piece_texture.visible = false

func set_highlight(enable: bool):
	pass

func _on_BoardButton_pressed():
	if not is_correct:
		# 변경: cell_node (self)를 직접 emit
		cell_selected.emit(self)
	else:
		print("정답 처리된 셀은 선택할 수 없습니다.")

func set_puzzle_texture(texture: Texture2D, color: Color):
	current_puzzle_piece_texture.texture = texture
	current_piece_color = color
