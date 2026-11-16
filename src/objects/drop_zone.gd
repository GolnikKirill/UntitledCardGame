extends HBoxContainer

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if data is Card:
		return true
	return false

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var card = data as Card
	if (name == "DeckGrid" and card.get_meta("is_in_deck", false)) or \
	   (name == "CollectionGrid" and not card.get_meta("is_in_deck", false)):
		return
		
	card.get_parent().remove_child(card)
	add_child(card)
	card.set_meta("is_in_deck", name == "DeckGrid")
	
	var inventory = get_tree().current_scene
	if inventory.has_method("update_data_from_ui"):
		inventory.update_data_from_ui()
