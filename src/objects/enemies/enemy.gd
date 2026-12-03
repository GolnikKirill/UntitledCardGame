@tool
extends Control
class_name Enemy

var level_multiplyer:int=1
@export var level: int=1:
	set(value):
		level=value
		level_multiplyer=round(level-1)
		max_health=value*EnemyGlobalTools.ENEMY_HP_MULTIPLYER**level_multiplyer
		resulting_power=base_power*EnemyGlobalTools.ENEMY_ATK_MULTIPLYER**level_multiplyer
		_update_graphics()
		update_level()

var base_power:float=1:
	set(value):
		base_power=value
		resulting_power=base_power*EnemyGlobalTools.ENEMY_ATK_MULTIPLYER**level_multiplyer
var resulting_power:float=1

var width:float
var scale_tween:Tween
var exhausted_tween:Tween
var damage_tween:Tween
var is_picked_up:bool=false
var is_turn_taken:bool=false:
	set(value):
		is_turn_taken=value
		if is_alive:
			set_exhausted_status(value)

@onready var enemy_rect: TextureRect = $EnemyRect

@onready var enemy_level: Label= $EnemyRect/LevelBackground/Level
@onready var act_rect: TextureRect=$TurnData/Act
@onready var element_rect: TextureRect=$TurnData/Element 
@onready var power_rect: Label=$TurnData/Act/Power 

@onready var HP:Label=$EnemyRect/HPBackground/HP
@onready var HP_bar:ColorRect=$EnemyRect/HPBackground/HPBar

@onready var turn_data:HBoxContainer=$TurnData

@onready var damage_player:AudioStreamPlayer=$DamagePlayer
@onready var parry_player:AudioStreamPlayer=$ParryPlayer
const DAMAGE_NUMBER_SCENE = preload("res://src/global_scripts/damage_number_scene.tscn")

var base_health:float=1:
	set(value):
		base_health=value
		max_health=value*EnemyGlobalTools.ENEMY_HP_MULTIPLYER**level_multiplyer
@export var max_health:float=1:
	set(value):
		max_health=value
		health=value
		update_enemy_health()
@export var health:float=1:
	set(value):
		if value<1:
			health=0
			death()
		else:
			health=value
var default_HP_bar_size_x:float=0
var is_alive:bool=true

var move_set:Array[Attack]

func _gui_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if is_turn_taken:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		EnemyGlobalTools.enemy_picked.emit(self)

func _update_graphics()->void:
	pass

func _ready() -> void:
	default_HP_bar_size_x=HP_bar.size.x
	_update_graphics()
	_init_move_set()
	width=size.x

func _total_damage(enemy_attack: Attack, player_attack: Attack) -> float:
	var enemy_element: GlobalTools.ElementType = enemy_attack.element
	var enemy_damage: float = enemy_attack.damage
	var card_element: GlobalTools.ElementType = player_attack.element
	var card_damage: float = player_attack.damage
	
	var dmg_number := DAMAGE_NUMBER_SCENE.instantiate()
	get_tree().current_scene.add_child(dmg_number)
	var is_crit:bool=true if GlobalTools.is_critical_elemetal_damage(card_element, enemy_element) else false
	
	enemy_damage *= GlobalTools.check_element_multiplier(enemy_element, card_element)
	card_damage *= GlobalTools.check_element_multiplier(card_element, enemy_element)
	var total_damage: float = card_damage - enemy_damage
	if total_damage < 0:
		total_damage = 0
		
	dmg_number.show_damage(total_damage, global_position + Vector2(0, -20), is_crit)
	
	return total_damage


func take_damage(enemy_attack: Attack, player_attack: Attack):
	# --- НОВОЕ: Проверка на дебафф (карта Смерти) ---
	if player_attack.is_debuff:
		print("Враг ослаблен картой Смерти! Атака снижена.")
		# Визуальный эффект: враг на секунду становится фиолетовым
		if damage_tween and damage_tween.is_running():
			damage_tween.kill()
		damage_tween = create_tween()
		enemy_rect.modulate = Color(1.0, 0.3, 1.0, 1.0) # Фиолетовый
		damage_tween.tween_property(enemy_rect, "modulate", Color.WHITE, 0.5)
		return # Выходим, урон по здоровью не проходит
	# ------------------------------------------------
	
	# Старый код (если это не дебафф)
	var damage: float = _total_damage(enemy_attack, player_attack)
	health -= damage
	print("The enemy took damage: ", damage)
	if damage != 0:
		play_damage_flash()
		update_enemy_health()
	else:
		parry_player.play()

func death():
	is_alive=false
	if turn_data:
		turn_data.visible=false
	self.modulate.a=0.5

func update_level()->void:
	if !enemy_level: enemy_level= $EnemyRect/LevelBackground/Level
	enemy_level.text=str(level)
func update_enemy_health()->void:
	if !HP:return
	HP.text=("%.0f"%health)+"/"+("%.0f"%max_health)
	if !HP_bar:return
	HP_bar.size.x=default_HP_bar_size_x*health/max_health
func update_turn_data(enemy_attack:Attack,turn:int)->void:
	if not is_inside_tree(): return
	update_Act_Rect(turn)
	update_element_Rect(enemy_attack.element)
	update_act_power(enemy_attack.damage)
func update_Act_Rect(turn)->void:
	if !act_rect: return
	var path:String="res://src/sprites/type/Sword.png" if turn%2==1 else\
	"res://src/sprites/type/Shield.png"
	if ResourceLoader.exists(path):
		act_rect.texture = load(path)
func update_element_Rect(_element: GlobalTools.ElementType)->void:
	if !element_rect: return 
	var element_name: String = GlobalTools.ElementType.keys()[_element]
	var path:String="res://src/sprites/elements/"+element_name+".png"
	if ResourceLoader.exists(path):
		element_rect.texture=load(path)
func update_act_power(damage: float) -> void:
	if !power_rect: return
	power_rect.text="%.0f"%damage
	
func zoom_in():
	if scale_tween and scale_tween.is_running():
		scale_tween.kill()
	scale_tween=create_tween()
	
	scale_tween.tween_property(self,"scale",Vector2(1.2,1.2),0.5)\
	.set_trans(Tween.TRANS_CUBIC)\
	.set_ease(Tween.EASE_OUT)
	
func zoom_out():
	if scale_tween and scale_tween.is_running():
		scale_tween.kill()
	scale_tween=create_tween()
	
	scale_tween.tween_property(self,"scale",Vector2(1,1),0.5)\
	.set_trans(Tween.TRANS_CUBIC)\
	.set_ease(Tween.EASE_OUT)

func play_damage_flash():
	if damage_tween and damage_tween.is_running():
		damage_tween.kill()
	damage_tween = create_tween()
	
	# 1. Мгновенно делаем спрайт ярко-красным
	# Color(красный, зеленый, синий, альфа-канал)
	enemy_rect.modulate = Color(2.0, 0.3, 0.3, 1.0) # Значение 2.0 дает эффект небольшого свечения (HDR)
	
	# 2. Плавно за 0.2 секунды возвращаем цвет к обычному (белому)
	damage_tween.tween_property(enemy_rect, "modulate", Color.WHITE, 0.2)

	damage_player.play()

# Вызывать, когда враг закончил свой ход
func set_exhausted_status(exhausted:bool):
	if damage_tween and damage_tween.is_running():
		await damage_tween.finished
	if exhausted_tween and exhausted_tween.is_running():
		await exhausted_tween.finished
	exhausted_tween = create_tween()
	
	
	if exhausted:
		# Окрашиваем в темно-серый цвет за 0.3 секунды
		var target_color = Color(0.4, 0.4, 0.4, 1.0) 
		exhausted_tween.tween_property(enemy_rect, "modulate", target_color, 0.3)
	else:
		# Возвращаем обычный цвет (для начала нового хода/раунда)
		exhausted_tween.tween_property(enemy_rect, "modulate", Color.WHITE, 0.3)



func _init_move_set()->void:
	pass
