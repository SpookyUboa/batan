extends Node3D
class_name GameManager

@export var tile : PackedScene
@export var road : PackedScene
@export var point : PackedScene
@export var value_chip : PackedScene
@export var expansion : bool

@onready var active_player_label: Label = $"../../Control/TurnManagerUI/TurnStateContainer/ActivePlayerLabel"

var tiles : Dictionary[Vector3, HexTile]
var roads : Dictionary[Vector3, Road]
var points : Dictionary[Vector3, Point]
var directions := [Vector3(1, -1, 0), Vector3(1, 0, -1), Vector3(0, 1, -1), Vector3(0, -1, 1), Vector3(-1, 1, 0), Vector3(-1, 0, 1)]
var counter_clockwise_directions := [Vector3(-1, 1, 0), Vector3(0, 1, -1), Vector3(1, 0, -1), Vector3(1, -1, 0), Vector3(0, -1, 1), Vector3(-1, 0, 1)]
var previous_neighbour : Vector3
var abcd = "ABCDEFGHIJKLMNOPQR"
var tile_values := {
	"A" : 5,
	"B" : 2,
	"C" : 6,
	"D" : 3,
	"E" : 8,
	"F" : 10,
	"G" : 9,
	"H" : 12,
	"I" : 11,
	"J" : 4,
	"K" : 8,
	"L" : 10,
	"M" : 9,
	"N" : 4,
	"O" : 5,
	"P" : 6,
	"Q" : 3,
	"R" : 11,
}
var game_state
var players 

var tile_pool : Dictionary[int, int]

var boundaries : Dictionary[String, int]
var count := 0

func _ready() -> void:
	game_state = preload("res://Scripts/game_state.tres")
	players = game_state.players.keys()
	EventBus.subscribe("player_button_clicked", _on_player_button_clicked)
	EventBus.subscribe("finish_turn_button_clicked", _on_finish_turn_button_clicked)
	if expansion:
		boundaries.get_or_add("x", 5)
		boundaries.get_or_add("-z", -4)
	else: 
		boundaries.get_or_add("x", 4)
		boundaries.get_or_add("-z", -3)
	boundaries.get_or_add("-x", -3)
	boundaries.get_or_add("-y", -3)
	boundaries.get_or_add("y", 4)
	boundaries.get_or_add("z", 4)
		
	populate_board()
	assign_values()
	
	
func assign_values() -> void:
	var current_tile := Vector3(0, -2, 2)
	var next_tile : Vector3
	var processed_tiles : Array[Vector3] = []
	var current_direction_index := 0
	var i : int = 0
	while  i < 18:
		if current_direction_index < counter_clockwise_directions.size():
			next_tile = current_tile + counter_clockwise_directions[current_direction_index]
		else:
			current_direction_index = -1
		if (is_playable_tile(next_tile) and !processed_tiles.has(next_tile) or current_tile == Vector3.ZERO):
			if tiles.get(current_tile).type != 5:
				set_value_chip(current_tile, i)
				i += 1
			processed_tiles.append(current_tile)
			current_tile = next_tile 
			
		else:
			current_direction_index += 1

func get_neighbors(tile: Vector3, playable: bool) -> Array[Vector3]:
	var neighbors : Array[Vector3] = []
	for d in directions: 
		if tiles.get(tile + d) and (!playable || get_ring(tile + d) < 3):
			neighbors.append(tile + d)
	return neighbors
	
func populate_board() -> void:
	for q in range(boundaries.get("-x"), boundaries.get("x")):
		for r in range(boundaries.get("-y"), boundaries.get("y")):
			for s in range(boundaries.get("-z"), boundaries.get("z")): 
				if q + r + s == 0:
					add_tile(Vector3(q, r, s))

func add_tile(coords: Vector3) -> void: 
	var tile1 : HexTile = tile.instantiate()
	tile1.hex_coordinates = coords
	add_child(tile1)
	var tile_position = global_from_cubic(coords)
		
	
	tile1.position = tile_position
	tiles.get_or_add(coords, tile1)
	if get_ring(coords) < 3:
		tile1.type = game_state.pick_tile()
		tile1.set_type(tile1.type)
	
	for d in directions:
		var neighbor_tile : Vector3 = coords + d
		if is_playable_tile(coords) or is_playable_tile(neighbor_tile):
			add_road(coords, d, tile_position)
			for o in directions: 
				var other_neighbor : Vector3 = coords + o
				if is_neighbouring_tile(neighbor_tile, other_neighbor) and tiles.get(other_neighbor):
					add_point(coords, neighbor_tile, other_neighbor)
					
func set_value_chip(coords: Vector3, value: int) -> void:
	print(str("ADDING VALUE:", tile_values.get(abcd[value])), " = ", abcd[value])
	var chip : ValueChip = value_chip.instantiate()
	add_child(chip)
	chip.position =  global_from_cubic(coords)
	chip.set_value(tile_values.get(abcd[value]))

func add_road(coordinates: Vector3, direction: Vector3, tile_position: Vector3) -> void: 
	var neighbour = coordinates + direction
	var auxTile = tiles.get(neighbour)
	var road_position : Vector3 = (global_from_cubic(coordinates) + global_from_cubic(neighbour)) / 2
	if auxTile and !roads.get(road_position):
		var road1 : Road = road.instantiate()
		add_child(road1)
		road1.tiles = [coordinates, neighbour]
		roads.get_or_add(road_position, road1)
		road1.position = road_position
		road1.look_at(global_from_cubic(coordinates))

func add_point(tile1: Vector3, tile2: Vector3, tile3: Vector3) -> void:
	var point_position : Vector3 =  (global_from_cubic(tile1) + global_from_cubic(tile2) + global_from_cubic(tile3)) / 3
	if !points.get(point_position):
		var point1: Point = point.instantiate()
		add_child(point1)
		points.get_or_add(point_position, point1)
		point1.position = point_position
		var intersection := Intersection.new()
		intersection.tiles = [tile1, tile2, tile3]
		point1.intersection = intersection
		point1.type = point1.types.EMPTY

func global_from_cubic(coords: Vector3) -> Vector3:
	coords = rotate_thirty_degrees(coords)
	var u := coords.y / 2.0 - coords.z / 2.0
	var v := (coords.y + coords.z) * sqrt(3) / 2.0
	return Vector3(u, 0, v)
	
func rotate_thirty_degrees(coords: Vector3) -> Vector3:
	return Vector3(coords.z + coords.x, coords.x + coords.y, coords.y + coords.z)
	

func get_ring(coords: Vector3) -> int:
	return max(abs(coords.x), abs(coords.y), abs(coords.z))

func is_playable_tile(tile : Vector3) -> bool:
	var q = (tile.x < boundaries.get("x") - 1 and tile.x > boundaries.get("-x"))
	var r = (tile.y < boundaries.get("y") - 1 and tile.y > boundaries.get("-y"))
	var s = (tile.z < boundaries.get("z") - 1 and tile.z > boundaries.get("-z"))
	return  q and r and s

func is_neighbouring_tile(a: Vector3, b: Vector3) -> bool: 
	for d in directions:
		if b == a + d:
			return true
	return false


func _on_player_button_clicked(player: int) -> void:
	game_state.active_player = player
	active_player_label.text = str("Active player: ", players[player])
	
func _on_finish_turn_button_clicked(result: bool) -> void: 
	var active_player = game_state.active_player
	active_player = active_player + 1
	if active_player >= players.size():
		active_player = 0
	game_state.active_player = active_player
	active_player_label.text = str("Active player: ", players[active_player])
