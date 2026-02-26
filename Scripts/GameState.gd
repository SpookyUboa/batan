extends Resource
class_name GameState

enum type {HILLS, PASTURE, FOREST, MOUNTAINS, FIELD, DESERT, INACTIVE}
enum resource {BRICK, WOOL, LUMBER, ORE, GRAIN}
enum players {BLUE, WHITE, YELLOW, GREEN, RED, BROWN}

@export var player_colors : Array[Material]
var active_player := 0

var tile_pool = {type.HILLS: 3, type.PASTURE: 4, type.FOREST: 4, type.MOUNTAINS: 3, type.FIELD: 4, type.DESERT: 1}

func pick_tile() -> int:
	var i = randi() % (type.size() - 1)
	var value = tile_pool.get(i)
	if tile_pool.get(i):
		tile_pool.set(i, value - 1)
		if tile_pool.get(i) == 0:
			tile_pool.erase(i)
		return i
	else: 
		return pick_tile()
	 
