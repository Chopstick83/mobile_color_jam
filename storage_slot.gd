class_name StorageSlot
extends Button

@onready var background_color_rect: ColorRect = $BackgroundColor
@onready var stored_item_texture: TextureRect = $StoredItemTexture
@onready var highlight_rect: ColorRect = $Highlight

@export var slot_index: int = -1 # 슬롯의 고유 인덱스

# 현재 슬롯에 저장된 아이템의 색상
var current_stored_color: Color = Color.TRANSPARENT:
	set(value):
		current_stored_color = value
		_update_visuals() # 색상 변경 시 비주얼 업데이트

# 커스텀 시그널 정의
signal slot_clicked(index: int, color: Color)

func _ready():
	pressed.connect(_on_StorageSlot_pressed)
	_update_visuals()

# 슬롯의 비주얼을 업데이트하는 함수
func _update_visuals():
	if current_stored_color != Color.TRANSPARENT:
		# 아이템이 있으면 텍스처를 표시하고 색상을 변경
		stored_item_texture.modulate = current_stored_color
		stored_item_texture.visible = true
		background_color_rect.color = Color.DARK_GRAY # 아이템이 있는 슬롯 배경
	else:
		# 아이템이 없으면 숨김
		stored_item_texture.visible = false
		background_color_rect.color = Color.LIGHT_GRAY # 아이템이 없는 슬롯 배경

# 강조 효과를 설정하는 함수
func set_highlight(enable: bool):
	highlight_rect.visible = enable

# 슬롯에 아이템을 저장하거나 비우는 함수 (Main 스크립트에서 호출)
func set_item(color: Color, texture: Texture2D = null):
	current_stored_color = color # current_stored_color setter가 _update_visuals를 호출

	# 실제 텍스처를 직접 설정해야 하는 경우 (puzzle_texture를 받아옴)
	if texture != null and color != Color.TRANSPARENT:
		stored_item_texture.texture = texture
	else:
		stored_item_texture.texture = null # 텍스처 제거


func _on_StorageSlot_pressed():
	slot_clicked.emit(slot_index, current_stored_color)
