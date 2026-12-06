extends Control

func _ready():
	$AnvilButton.disabled = DataManager.total_upgrade_charges <= 0
	$ChargesLabel.text = "x%d" % DataManager.total_upgrade_charges
	$AnvilButton.pressed.connect(_on_anvil_pressed)
	$DeleteButton.pressed.connect(_on_delete_pressed)
	$InvButton.pressed.connect(_on_inv_pressed)
	$ExitButton.pressed.connect(_on_exit_pressed)

func _on_anvil_pressed():
	if DataManager.total_upgrade_charges > 0:
		get_tree().change_scene_to_file(FilePath.FORGE_UPGRADE)
	else:
		print("Нет прокачек!")
		
func _on_delete_pressed():
	print("Переход в удаление")
	get_tree().change_scene_to_file(FilePath.FORGE_DELETE)

func _on_inv_pressed():
	print("Переход в колоду")
	get_tree().change_scene_to_file(FilePath.INVENTORY)

func _on_exit_pressed():
	print("Выход на карту")
	get_tree().change_scene_to_file(FilePath.GAME_MAP)
