extends VBoxContainer

signal player_button_clicked(player : int)

func _ready() -> void:
	var index = 0
	for button in get_children():
		if button is Button:
			button.pressed.connect(_on_player_button_clicked.bind(index))
			index += 1

func _on_player_button_clicked(player : int):
	EventBus.emit("player_button_clicked", player)
	
