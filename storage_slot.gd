# res://storage_slot.gd
class_name StorageSlot 
extends Button

# ... (기존 변수 및 @onready 선언) ...
@onready var background_color_rect: ColorRect = $BackgroundColor
@onready var stored_item_texture: TextureRect = $StoredItemTexture
@onready var highlight_rect: ColorRect = $Highlight 

@export var slot_index: int = -1

var current_stored_color: Color = Color.TRANSPARENT:
	set(value):
		current_stored_color = value
		_update_visuals()

signal slot_clicked(index: int, color: Color)

const HIGHLIGHT_OFFSET: Vector2 = Vector2(5, -5)

var _is_highlighted: bool = false 
var _original_position: Vector2   
var _highlight_tween: Tween = null # <-- Tween 인스턴스를 저장할 변수 추가

func _ready():
	pressed.connect(_on_StorageSlot_pressed)
	_update_visuals()
	
	call_deferred("initialize_original_position")

func initialize_original_position():
	_original_position = position

func _update_visuals():
	if current_stored_color != Color.TRANSPARENT:
		stored_item_texture.modulate = current_stored_color
		stored_item_texture.visible = true
		background_color_rect.color = Color.DARK_GRAY
	else:
		stored_item_texture.visible = false
		background_color_rect.color = Color.LIGHT_GRAY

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


func set_item(color: Color, texture: Texture2D = null):
	current_stored_color = color

	if texture != null and color != Color.TRANSPARENT:
		stored_item_texture.texture = texture
	else:
		stored_item_texture.texture = null


func _on_StorageSlot_pressed():
	slot_clicked.emit(slot_index, current_stored_color)
