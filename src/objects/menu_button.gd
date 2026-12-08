# Прикрепите к кнопке Menu:
extends Button

func _ready() -> void:
	pressed.connect(DataManager.toggle_pause_menu)
