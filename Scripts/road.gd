extends Node3D
class_name Road

@export var color_array : Array[Material]
@onready var mesh_instance: MeshInstance3D = $MeshInstance3D

var player : int:
	set(value):
		player = value
		mesh_instance.material_override = color_array[value]

var tiles : Array[Vector3] :
	set(value):
		tiles = value
