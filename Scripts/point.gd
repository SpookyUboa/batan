extends Node3D
class_name Point

@onready var building_mesh: MeshInstance3D = $BuildingMesh
@onready var highlight_mesh: MeshInstance3D = $HighlightMesh

@export var mesh_array : Array[Mesh]
@export var color_array : Array[Material]

enum types {SETTLEMENT, CITY, EMPTY}
var type : int:
	set(value):
		type = value
		building_mesh.mesh = mesh_array[value]

var player : int:
	set(value):
		player = value
		building_mesh.material_override = color_array[value]
		highlight_mesh.material_override = color_array[value]

var intersection : Intersection :
	set(value):
		intersection = value
		
func neighboring_points() -> Array[Intersection]:
	var neighboring_points : Array[Intersection]
	for t in intersection.tiles: 
		var other_tiles = intersection.tiles.duplicate()
		other_tiles.erase(t)
		var reflected_tile := reflect_tile(t, other_tiles)
		var target_intersection := Intersection.new()
		target_intersection.tiles = [reflected_tile, other_tiles[0], other_tiles[1]]
		neighboring_points.append(target_intersection)
	
	return neighboring_points

func find_axis(tile1 : Vector3, tile2: Vector3) -> int: 
	if tile1.x == tile2.x:
		return 0
	if tile1.y == tile2.y:
		return 1
	if tile1.z == tile2.z:
		return 2
	return -1
	
	
func reflect_tile(tile: Vector3, other_tiles : Array[Vector3]) -> Vector3:
		var reflected_tile = (other_tiles[0] - tile) + other_tiles[1]
		return reflected_tile
	
func distance_to_point(point : Point) -> int:
	var target_position := intersection.tiles
	return 0 
