extends Node3D
class_name ValueChip

var letter : String:
	set(v):
		letter = v
var value : int
		

@onready var value_label: Label3D = $ValueLabel
@onready var chip_mesh: MeshInstance3D = $ChipMesh

func set_value(v: int) -> void:
	value = v
	value_label.text = str(v)
