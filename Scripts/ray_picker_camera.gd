extends Camera3D

@onready var ray_cast_3d: RayCast3D = $RayCast3D

var last_collider
var game_state : GameState

func _ready() -> void:
	game_state = preload("res://Scripts/game_state.tres")

	
func _process(delta: float) -> void:
	hover_over_tile()
	
func hover_over_tile() -> void:
	var mouse_position : Vector2 = get_viewport().get_mouse_position()
	ray_cast_3d.target_position = project_local_ray_normal(mouse_position) * 1000.0
	ray_cast_3d.force_raycast_update()
	
	if ray_cast_3d.is_colliding():
		var collider = ray_cast_3d.get_collider()
		
		if collider is Point:
			if Input.is_action_just_pressed("Click"):
				last_collider = collider
				for point in collider.neighboring_points():
					print(point.tiles)
				if collider.type in [collider.types.SETTLEMENT, collider.types.EMPTY]:
					collider.type = collider.types.CITY
					
				else:
					collider.type = collider.types.SETTLEMENT
				collider.player = game_state.active_player
		elif collider is Road:
			if Input.is_action_just_pressed("Click"):
				last_collider = collider
				if collider.visible:
					collider.visible = false
				else:
					collider.visible = true
				collider.player = game_state.active_player
