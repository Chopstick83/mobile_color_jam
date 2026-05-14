extends Node2D

@onready var main_grid: GridContainer = $MainGrid

@export var puzzle_texture : Texture2D 
@export var empty_texture : Texture2D 

# Board size
var grid_size_x : int = 8
var grid_size_y : int = 10

var GamePieceScene = preload("res://piece.tscn") 

var board_cells: Dictionary = {} 
var current_selected_game_piece: GamePiece = null

func _ready():
	main_grid.columns = grid_size_x
	for y in range(grid_size_y):
		for x in range(grid_size_x):
			var game_piece_instance: GamePiece = GamePieceScene.instantiate()
			board_cells[Vector2i(x, y)] = game_piece_instance
			main_grid.add_child(game_piece_instance)

			game_piece_instance.cell_coords = Vector2i(x, y)
			game_piece_instance.var_key_color = get_random_color()
			game_piece_instance.set_puzzle_texture(puzzle_texture, game_piece_instance.var_key_color)
			game_piece_instance.cell_selected.connect(_on_GamePiece_selected)

	var viewport_size = get_viewport_rect().size
	var main_grid_size = main_grid.get_combined_minimum_size()

	main_grid.position.y = 10 
	main_grid.position.x = (viewport_size.x - main_grid_size.x) / 2

func get_random_color() -> Color:
	var colors = [Color.RED, Color.GREEN, Color.BLUE, Color.YELLOW, Color.WHITE]
	return colors[randi() % colors.size()]

func _on_GamePiece_selected(clicked_piece_node: GamePiece): 
	print("퍼즐 조각 클릭됨: ", clicked_piece_node.cell_coords, ", 색상: ", clicked_piece_node.current_piece_color)
	
	if current_selected_game_piece == clicked_piece_node:
		_clear_selection_and_highlights()
		return
	else:
		if current_selected_game_piece:
			var cells_to_highlight = _find_adjacent_same_color_cells(current_selected_game_piece.cell_coords, current_selected_game_piece.current_piece_color)
			var is_same_group = false
			for cell in cells_to_highlight:
				if clicked_piece_node.cell_coords == cell.cell_coords:
					is_same_group = true
					break
			if is_same_group:
				_clear_selection_and_highlights()
				return

		_clear_selection_and_highlights()
		current_selected_game_piece = clicked_piece_node
		
		clicked_piece_node.set_highlight(true)
		print("보드 셀 선택 ON: ", clicked_piece_node.cell_coords)
		_highlight_adjacent_cells(clicked_piece_node.cell_coords, clicked_piece_node.current_piece_color)

func _clear_selection_and_highlights():
	if current_selected_game_piece != null:
		current_selected_game_piece.set_highlight(false)
		current_selected_game_piece = null
	
	_clear_all_board_highlights()

func _clear_all_board_highlights():
	for cell in board_cells.values():
		cell.set_highlight(false) 

func _highlight_adjacent_cells(start_coords: Vector2i, target_color: Color):
	_clear_all_board_highlights() 

	var cells_to_highlight = _find_adjacent_same_color_cells(start_coords, target_color)
	for cell in cells_to_highlight:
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

func _highlight_valid_placement_spots(item_color: Color):
	_clear_all_board_highlights() 
	for cell in board_cells.values():
		if cell.current_piece_color == Color.TRANSPARENT and cell.var_key_color == item_color:
			cell.set_highlight(true) 

func _check_stage_completion():
	for cell in board_cells.values():
		if not cell.is_correct:
			return 
	print("스테이지 완료!")
