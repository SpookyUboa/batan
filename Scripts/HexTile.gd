extends Node3D
class_name HexTile

@export var hex_coordinates := Vector3(0, 0, 0)
@export var value := 0
@export var type : int
@export var textures : Array[Texture2D]

@onready var type_label: Label3D = $TypeLabel
@onready var value_label: Label3D = $ValueLabel
@onready var sprite_3d: Sprite3D = $Sprite3D

func set_text(type: String, value: String) -> void:
	value_label.text = value

func set_type(type: int) -> void: 
	sprite_3d.visible = true
	sprite_3d.texture = textures[type]
