extends Control

class_name Player

@onready var health_bar:ColorRect=$HealthBackground/HealthBar
@onready var health_label:Label=$HealthBackground/HealthBar/HealthLabel

@onready var attack_player:AudioStreamPlayer=$AttackPlayer
@onready var hit_player:AudioStreamPlayer=$HitPlayer
@onready var parry_player:AudioStreamPlayer=$ParryPlayer


var base_health:float=100

var experience:int=0:
	set(value):
		experience=value
		if value>=50 and level<2:
			level=2
		if value>=130 and level<3:
			level=3
		if value>=250 and level<4:
			level=4

var level:int=1:
	set(value):
		level=value
		var result_multiply=1-level
		max_health=base_health*LEVEL_HP_MULTIPLYER**result_multiply
		attack_multiplyer=LEVEL_ATK_MULTIPLYER**result_multiply
const LEVEL_HP_MULTIPLYER:float=1.2
const LEVEL_ATK_MULTIPLYER:float=1.1


@export var max_health:float=100:
	set(value):
		max_health=value
		health=value
		_update_health_ui()
@export var health:float=max_health:
	set(value):
		if value<1:
			health=0
			death()
		else:
			health=value
		_update_health_ui()
var default_health_bar_size_x:float=0

var attack_multiplyer:float=1

func _ready() -> void:
	default_health_bar_size_x=health_bar.size.x
	_update_health_ui()

func _update_health_ui():
	if health_bar:
		health_bar.size.x=default_health_bar_size_x*health/max_health
	if health_label:
		health_label.text=("%.0f"%health)+"/"+("%.0f"%max_health)

func _total_damage(enemy_attack: Attack, player_attack: Attack) -> float:
	var enemy_element: GlobalTools.ElementType = enemy_attack.element
	var enemy_damage: float = enemy_attack.damage
	var card_element: GlobalTools.ElementType = player_attack.element
	var card_damage: float = player_attack.damage

	enemy_damage *= GlobalTools.check_element_multiplier(enemy_element, card_element)
	card_damage *= GlobalTools.check_element_multiplier(card_element, enemy_element)

	var total_damage: float = enemy_damage-card_damage
	if total_damage < 0:
		total_damage = 0

	return total_damage
	
func take_damage(enemy_attack:Attack,player_attack:Attack):
	var damage:float=_total_damage(enemy_attack,player_attack)
	health-=damage
	if damage!=0:
		hit_player.play()
	else:
		parry_player.play()

func death():
	pass

func heal(amount: float):
	health += amount
	# Ограничиваем здоровье максимальным значением
	if health > max_health:
		health = max_health
		
	print("Игрок вылечен на ", amount, "! Здоровье: ", health)

func play_attack_sound()->void:
	attack_player.play()
