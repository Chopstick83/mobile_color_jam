# res://storage_slot.gd
class_name StorageSlot 
extends Button

@onready var background_color_rect: ColorRect = $BackgroundColor
@onready var stored_item_texture: TextureRect = $StoredItemTexture # <-- 이 노드를 움직일 것

@export var slot_index: int = -1

var current_stored_color: Color = Color.TRANSPARENT:
	set(value):
		current_stored_color = value
		_update_visuals()

signal slot_clicked(index: int, color: Color)

const HIGHLIGHT_OFFSET: Vector2 = Vector2(5, -5)

var _is_highlighted: bool = false 
var _original_texture_position: Vector2   # <-- TextureRect의 원래 위치를 저장할 변수
var _highlight_tween: Tween = null

func _ready():
	pressed.connect(_on_StorageSlot_pressed)
	_update_visuals()
	
	# ----------------------------------------------------
	# 변경: _original_texture_position을 초기화하는 함수를 지연 호출
	call_deferred("initialize_original_texture_position")
	# ----------------------------------------------------

# ----------------------------------------------------
# 추가: _original_texture_position을 초기화하는 함수
func initialize_original_texture_position():
	# TextureRect의 초기 position을 저장합니다.
	_original_texture_position = stored_item_texture.position
	print("StorageSlot ", slot_index, " - Original Texture Position Initialized: ", _original_texture_position) # 디버깅용
# ----------------------------------------------------

func _update_visuals():
	if current_stored_color != Color.TRANSPARENT:
		stored_item_texture.modulate = current_stored_color
		stored_item_texture.visible = true
		background_color_rect.color = Color.DARK_GRAY
	else:
		stored_item_texture.visible = false
		background_color_rect.color = Color.LIGHT_GRAY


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
		# 변경: stored_item_texture의 position을 애니메이션
		_highlight_tween.tween_property(stored_item_texture, "position", _original_texture_position + HIGHLIGHT_OFFSET, 0.15)
		# ----------------------------------------------------
	else:
		# ----------------------------------------------------
		# 변경: stored_item_texture의 position을 원래 위치로 복구
		_highlight_tween.tween_property(stored_item_texture, "position", _original_texture_position, 0.15)
		# ----------------------------------------------------
		
	_highlight_tween.tween_callback(func(): _highlight_tween = null)


func set_item(color: Color, texture: Texture2D = null):
	current_stored_color = color

	if texture != null and color != Color.TRANSPARENT:
		stored_item_texture.texture = texture
	else:
		stored_item_texture.texture = null


func _on_StorageSlot_pressed():
	slot_clicked.emit(slot_index, current_stored_color)
