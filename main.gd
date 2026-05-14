extends Node2D

@onready var main_grid: GridContainer = $MainGrid
@onready var storage_grid: GridContainer = $StorageGrid

@export var puzzle_texture : Texture2D 
@export var empty_texture : Texture2D 

# Board size
var grid_size_x : int = 4
var grid_size_y : int = 8

const STORAGE_CAPACITY: int = 32 

var GamePieceScene = preload("res://piece.tscn") 
var StorageSlotScene = preload("res://storage_slot.tscn")

var board_cells: Dictionary = {} 
var storage_slots: Array[StorageSlot] = [] 
var stored_puzzle_colors: Array[Color] = [] 

var current_selected_game_piece: GamePiece = null
var current_selected_storage_slot_index: int = -1

func _ready():
	main_grid.columns = grid_size_x 
	for y in range(grid_size_y):
		for x in range(grid_size_x):
			var game_piece_instance: GamePiece = GamePieceScene.instantiate()
			main_grid.add_child(game_piece_instance)
			
			game_piece_instance.cell_coords = Vector2i(x, y)
			board_cells[Vector2i(x, y)] = game_piece_instance
			
			game_piece_instance.var_key_color = get_random_color() # key_color 이름 변경 반영
			game_piece_instance.set_puzzle_texture(puzzle_texture, game_piece_instance.var_key_color) # key_color 이름 변경 반영
			
			game_piece_instance.cell_selected.connect(_on_GamePiece_selected)

	var viewport_size = get_viewport_rect().size
	var main_grid_size = main_grid.get_combined_minimum_size()
	
	main_grid.position.y = 10 
	main_grid.position.x = (viewport_size.x - main_grid_size.x) / 2

	storage_grid.columns = 16 
	for i in range(STORAGE_CAPACITY):
		var storage_slot_instance: StorageSlot = StorageSlotScene.instantiate()
		storage_grid.add_child(storage_slot_instance)
		
		storage_slot_instance.slot_index = i
		storage_slots.append(storage_slot_instance)
		stored_puzzle_colors.append(Color.TRANSPARENT) 
		
		storage_slot_instance.slot_clicked.connect(_on_StorageSlot_clicked)

	var storage_grid_container_size = storage_grid.get_combined_minimum_size()
	storage_grid.position.y = viewport_size.y - storage_grid_container_size.y - 20 
	storage_grid.position.x = (viewport_size.x - storage_grid_container_size.x) / 2

func get_random_color() -> Color:
	var colors = [Color.RED, Color.GREEN, Color.BLUE, Color.YELLOW, Color.WHITE]
	return colors[randi() % colors.size()]

func _on_GamePiece_selected(clicked_piece_node: GamePiece): 
	print("퍼즐 조각 클릭됨: ", clicked_piece_node.cell_coords, ", 색상: ", clicked_piece_node.current_piece_color)
	
	if current_selected_storage_slot_index != -1:
		_place_item_from_storage(clicked_piece_node.cell_coords)
	elif current_selected_game_piece == clicked_piece_node:
		_clear_selection_and_highlights()
		print("보드 셀 선택 OFF")
	else:
		_clear_selection_and_highlights()

		current_selected_game_piece = clicked_piece_node
		
		# set_highlight 호출 주석 해제
		clicked_piece_node.set_highlight(true)
		print("보드 셀 선택 ON: ", clicked_piece_node.cell_coords)
		
		_highlight_adjacent_cells(clicked_piece_node.cell_coords, clicked_piece_node.current_piece_color)


func _on_StorageSlot_clicked(index: int, slot_color: Color):
	print("보관 슬롯 클릭됨: ", index, ", 색상: ", slot_color)

	if current_selected_game_piece != null and current_selected_game_piece.current_piece_color != Color.TRANSPARENT:
		if slot_color == Color.TRANSPARENT:
			_move_selected_cells_to_storage(index)
		else:
			print("이동하려는 슬롯에 이미 아이템이 있습니다.")
			_select_item_from_storage(index)
			
	elif current_selected_storage_slot_index == index:
		_clear_selection_and_highlights()
		print("스토리지 슬롯 선택 OFF")
	elif slot_color != Color.TRANSPARENT:
		_clear_selection_and_highlights()
		_select_item_from_storage(index)
		print("스토리지 슬롯 선택 ON: ", index)
	else:
		print("빈 보관 슬롯 클릭 또는 유효한 선택 없음.")
		_clear_selection_and_highlights()


func _clear_selection_and_highlights():
	if current_selected_game_piece != null:
		# set_highlight 호출 주석 해제
		current_selected_game_piece.set_highlight(false)
		current_selected_game_piece = null
	
	if current_selected_storage_slot_index != -1:
		# set_highlight 호출 주석 해제
		storage_slots[current_selected_storage_slot_index].set_highlight(false)
		current_selected_storage_slot_index = -1
	
	_clear_all_board_highlights()


func _clear_all_board_highlights():
	for cell in board_cells.values():
		# set_highlight 호출 주석 해제
		cell.set_highlight(false) 

func _highlight_adjacent_cells(start_coords: Vector2i, target_color: Color):
	_clear_all_board_highlights() 

	var cells_to_highlight = _find_adjacent_same_color_cells(start_coords, target_color)
	for cell in cells_to_highlight:
		# set_highlight 호출 주석 해제
		cell.set_highlight(true) 

func _find_adjacent_same_color_cells(start_coords: Vector2i, target_color: Color) -> Array[GamePiece]: 
	var found_cells: Array[GamePiece] = [] 
	var visited: Dictionary = {}
	var queue: Array[Vector2i] = [start_coords]

	var directions = [
		Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0), 
		Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)  
	]

	while not queue.is_empty():
		var current_coords = queue.pop_front()
		if visited.has(current_coords):
			continue
		visited[current_coords] = true

		var current_cell: GamePiece = board_cells.get(current_coords) 
		if current_cell == null or current_cell.is_correct or current_cell.current_piece_color != target_color:
			continue

		found_cells.append(current_cell)

		for dir in directions:
			var neighbor_coords = current_coords + dir
			if board_cells.has(neighbor_coords) and not visited.has(neighbor_coords):
				queue.append(neighbor_coords)
	
	return found_cells


func _move_selected_cells_to_storage(target_storage_index: int):
	if current_selected_game_piece == null or current_selected_game_piece.current_piece_color == Color.TRANSPARENT:
		print("선택된 보드 셀이 없습니다.")
		return

	var cells_to_move = _find_adjacent_same_color_cells(current_selected_game_piece.cell_coords, current_selected_game_piece.current_piece_color)
	
	if cells_to_move.is_empty():
		print("이동할 인접한 동일 색상 셀이 없습니다.")
		return

	var current_storage_slot_idx = target_storage_index
	for cell_to_move in cells_to_move:
		if current_storage_slot_idx < STORAGE_CAPACITY and stored_puzzle_colors[current_storage_slot_idx] == Color.TRANSPARENT:
			stored_puzzle_colors[current_storage_slot_idx] = cell_to_move.current_piece_color
			
			cell_to_move.set_puzzle_texture(null, Color.TRANSPARENT) 
			
			storage_slots[current_storage_slot_idx].set_item(cell_to_move.current_piece_color, puzzle_texture)
			
			print("조각 (", cell_to_move.cell_coords, ") 보관 공간 ", current_storage_slot_idx, "로 이동")
			current_storage_slot_idx += 1
		else:
			print("보관 공간이 부족하거나 지정된 슬롯이 채워져 있습니다. 이동 중단.")
			break
			
	_sort_storage_slots() 
	_clear_selection_and_highlights() 


func _select_item_from_storage(index: int):
	_clear_selection_and_highlights() 

	if stored_puzzle_colors[index] == Color.TRANSPARENT:
		print("선택된 보관 슬롯에 아이템이 없습니다.")
		return
	
	current_selected_storage_slot_index = index
	# set_highlight 호출 주석 해제
	storage_slots[index].set_highlight(true)
	print("보관된 아이템 (색상: ", stored_puzzle_colors[index], ") 선택됨.")

	_highlight_valid_placement_spots(stored_puzzle_colors[index])


func _highlight_valid_placement_spots(item_color: Color):
	_clear_all_board_highlights() 
	for cell in board_cells.values():
		if cell.current_piece_color == Color.TRANSPARENT and cell.var_key_color == item_color: # key_color 이름 변경 반영
			# set_highlight 호출 주석 해제
			cell.set_highlight(true) 


func _sort_storage_slots():
	stored_puzzle_colors.sort_custom(func(a, b):
		if a == Color.TRANSPARENT and b != Color.TRANSPARENT: return false 
		if a != Color.TRANSPARENT and b == Color.TRANSPARENT: return true  
		return a.to_html() < b.to_html() 
	)

	for i in range(STORAGE_CAPACITY):
		var color = stored_puzzle_colors[i]
		storage_slots[i].set_item(color, puzzle_texture if color != Color.TRANSPARENT else null) 


func _place_item_from_storage(target_board_coords: Vector2i):
	if current_selected_storage_slot_index == -1:
		print("보관 슬롯에서 선택된 아이템이 없습니다.")
		return

	var selected_item_color = stored_puzzle_colors[current_selected_storage_slot_index]
	if selected_item_color == Color.TRANSPARENT:
		print("선택된 보관 슬롯에 유효한 아이템이 없습니다.")
		return

	var target_cell: GamePiece = board_cells.get(target_board_coords) 
	if target_cell == null:
		print("유효하지 않은 보드 좌표입니다.")
		return

	if target_cell.current_piece_color == Color.TRANSPARENT and target_cell.var_key_color == selected_item_color: # key_color 이름 변경 반영
		target_cell.set_puzzle_texture(puzzle_texture, selected_item_color)
		target_cell.is_correct = true 
		print("퍼즐 조각 (", target_board_coords, ") 정답 처리됨.")

		stored_puzzle_colors[current_selected_storage_slot_index] = Color.TRANSPARENT
		storage_slots[current_selected_storage_slot_index].set_item(Color.TRANSPARENT, null)
		_sort_storage_slots() 

		_check_stage_completion() 
	else:
		print("이 아이템을 여기에 놓을 수 없습니다. (칸이 비어있지 않거나 색상이 일치하지 않음)")
	
	_clear_selection_and_highlights() 

func _check_stage_completion():
	for cell in board_cells.values():
		if not cell.is_correct:
			return 
	
	print("스테이지 완료!")
