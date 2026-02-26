extends VBoxContainer

signal finish_turn_button_clicked(result : bool)
@onready var button: Button = $FinishTurn

func _ready() -> void:
	button.pressed.connect(_on_finish_turn_button_clicked.bind(true))

func _on_finish_turn_button_clicked(result : bool):
	EventBus.emit("finish_turn_button_clicked", true)
