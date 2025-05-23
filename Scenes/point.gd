extends Node3D
class_name Point

@onready var mesh_instance: MeshInstance3D = $MeshInstance3D

enum types {SETTLEMENT, CITY, EMPTY}
var type : int:
	set(value):
		type = value
		mesh_instance.mesh = mesh_array[value]

var player : int:
	set(value):
		player = value
		mesh_instance.material_override = color_array[value]

@export var mesh_array : Array[Mesh]
@export var color_array : Array[Material]

var tiles : Array[Vector3] :
	set(value):
		tiles = value
	
