@tool
extends Enemy

func _init_move_set() -> void:
	base_power=29
	base_health=90
	move_set = [
		Attack.new(resulting_power, GlobalTools.ElementType.Water),
		Attack.new(resulting_power*1.4, GlobalTools.ElementType.Water),
		Attack.new(resulting_power*0.6, GlobalTools.ElementType.Plant)
	]
	experience=25
	if move_set.size() > 0:
		update_turn_data(move_set[0], 0)
	

func _update_graphics() -> void:
	if not enemy_rect: return
	var path = "res://src/sprites/enemies/tier_2/slime_nymph.png"
	if ResourceLoader.exists(path):
		enemy_rect.texture = load(path)
		pivot_offset=Vector2(size.x/2,size.y/2)
