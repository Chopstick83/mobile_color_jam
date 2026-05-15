extends Node2D

@onready var main_grid: GridContainer = $MainGrid

@export var puzzle_texture : Texture2D 

# Board size
var grid_size_x : int = 8
var grid_size_y : int = 10

var board_cell_scene = preload("res://board_cell.tscn") 

var board_cells: Dictionary = {} 

var current_selected_game_piece: BoardCell = null
var current_selected_game_pieces: Array[BoardCell]

func _ready():
	main_grid.columns = grid_size_x
	for y in range(grid_size_y):
		for x in range(grid_size_x):
			var board_cell_instance: BoardCell = board_cell_scene.instantiate()
			board_cells[Vector2i(x, y)] = board_cell_instance
			main_grid.add_child(board_cell_instance)

			board_cell_instance.cell_coords = Vector2i(x, y)
			board_cell_instance.cell_selected.connect(_on_board_cell_selected)

			var make_empty = randf() < 0.2 # 임시 빈칸 생성
			var question = get_random_color()
			var answer = get_random_color()
			board_cell_instance.key_color = answer
			if not make_empty:
				board_cell_instance.set_puzzle_texture(puzzle_texture, question)
				board_cell_instance.is_correct = question == answer

	var viewport_size = get_viewport_rect().size
	var main_grid_size = main_grid.get_combined_minimum_size()

	main_grid.position.y = 10 
	main_grid.position.x = (viewport_size.x - main_grid_size.x) / 2

func get_random_color() -> Color:
	var colors = [Color.RED, Color.GREEN, Color.BLUE, Color.YELLOW, Color.WHITE]
	return colors[randi() % colors.size()]

func _on_board_cell_selected(clicked_cell: BoardCell): 
	print("퍼즐 조각 클릭됨: ", clicked_cell.cell_coords, ", 색상: ", clicked_cell.current_piece_color)
	
	if current_selected_game_piece == clicked_cell or (current_selected_game_piece != null and clicked_cell in current_selected_game_pieces):
		_clear_selection_and_highlights()
		return
	else:
		_clear_selection_and_highlights()
		current_selected_game_piece = clicked_cell
		
		clicked_cell.set_highlight(true)
		print("보드 셀 선택 ON: ", clicked_cell.cell_coords)
		_highlight_adjacent_cells(clicked_cell.cell_coords, clicked_cell.current_piece_color)

func _clear_selection_and_highlights():
	if current_selected_game_piece != null:
		current_selected_game_piece.set_highlight(false)
		current_selected_game_piece = null
	current_selected_game_pieces = []
	_clear_all_board_highlights()

func _clear_all_board_highlights():
	for cell in board_cells.values():
		cell.set_highlight(false) 

func _highlight_adjacent_cells(start_coords: Vector2i, target_color: Color):
	_clear_all_board_highlights() 

	current_selected_game_pieces = _find_adjacent_same_color_cells(start_coords, target_color)
	for cell in current_selected_game_pieces:
		cell.set_highlight(true) 

func _find_adjacent_same_color_cells(start_coords: Vector2i, target_color: Color) -> Array[BoardCell]: 
	var found_cells: Array[BoardCell] = [] 
	var visited: Dictionary = {}
	var queue: Array[Vector2i] = [start_coords]

	var directions = [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]

	while not queue.is_empty():
		var current_coords = queue.pop_front()
		if visited.has(current_coords):
			continue
		visited[current_coords] = true

		var current_cell: BoardCell = board_cells.get(current_coords) 
		if current_cell == null or current_cell.is_correct or current_cell.current_piece_color != target_color:
			continue

		found_cells.append(current_cell)

		for dir in directions:
			var neighbor_coords = current_coords + dir
			if board_cells.has(neighbor_coords) and not visited.has(neighbor_coords):
				queue.append(neighbor_coords)
	
	return found_cells
