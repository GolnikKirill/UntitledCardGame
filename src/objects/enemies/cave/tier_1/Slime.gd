@tool
extends Enemy

func _init_move_set() -> void:
	base_power=21
	base_health=50
	move_set = [
		Attack.new(resulting_power, GlobalTools.ElementType.Water),
		Attack.new(resulting_power*1.5, GlobalTools.ElementType.Water),
		Attack.new(resulting_power*0.5, GlobalTools.ElementType.Earth)
	]
	
	if move_set.size() > 0:
		update_turn_data(move_set[0], 0)
	if level==2:
		experience=12
func _update_graphics() -> void:
	if not enemy_rect: return
	var path = "res://src/sprites/enemies/tier_1/slime.png"
	if ResourceLoader.exists(path):
		enemy_rect.texture = load(path)
		pivot_offset=Vector2(size.x/2,size.y/2)
