extends Control

class_name Player

@onready var health_bar:ColorRect=$HealthBackground/HealthBar
@onready var health_label:Label=$HealthBackground/HealthBar/HealthLabel
@onready var damage_bar: ColorRect = $HealthBackground/DamageBar # Подложка в стиле Dark Souls
@onready var damage_flash: ColorRect = $DamageFlash
@onready var health_background: ColorRect = $HealthBackground

var flash_tween: Tween
var bar_shake_tween: Tween
var default_hb_pos: Vector2

var health_tween: Tween
var damage_bar_tween: Tween

@onready var exp_bar:ColorRect=$EXPBackground/EXPBar
@onready var level_label:Label=$EXPBackground/LevelLabel

@onready var attack_player:AudioStreamPlayer=$AttackPlayer
@onready var hit_player:AudioStreamPlayer=$HitPlayer
@onready var parry_player:AudioStreamPlayer=$ParryPlayer

@onready var camera:Camera2D=$Camera2D

var base_health:float=20

const LEVEL_HP_MULTIPLYER:float=1.11
const LEVEL_ATK_MULTIPLYER:float=1.06

const DAMAGE_NUMBER_SCENE = preload(FilePath.DAMAGE_NUMBER)

var mle:int=10
var experience_till_next_level:Array[int]=[mle*1,mle*(2+1),mle*(3+3),mle*(4+6),mle*(5+10)
,mle*(6+15),mle*(7+21),mle*(8+29),mle*(9+37)]
var experience:int=0:
	set(value):
		experience=value
		for lvl in range(len(experience_till_next_level)):
			if experience>=experience_till_next_level[lvl] and lvl+2>level:
				level=lvl+2
		_update_exp_ui()
		
var level: int = 1:
	set(value):
		if value > level and is_inside_tree():
			DataManager.pending_level_ups += (value - level)
		level = value
		var result_multiply = level - 1
		max_health = base_health * pow(LEVEL_HP_MULTIPLYER, result_multiply)
		attack_multiplyer = pow(LEVEL_ATK_MULTIPLYER, result_multiply)



@export var max_health:float=base_health:
	set(value):
		max_health=value
		health=value
		_update_health_ui(is_initializing)
@export var health:float=max_health:
	set(value):
		if value<1:
			health=0
			death()
		else:
			health=value
		_update_health_ui(is_initializing)
		
var default_health_bar_size_x:float=0
var default_exp_bar_size_x:float

var attack_multiplyer:float=1

var is_initializing: bool = true

func _ready() -> void:
	is_initializing = true
	CardGlobalTools.enemy_died.connect(_on_enemy_death)
	
	default_health_bar_size_x = health_bar.size.x
	default_hb_pos = health_background.position
	
	if !DataManager.default_player_exp_bar_size_x:
		DataManager.default_player_exp_bar_size_x = exp_bar.size.x
	default_exp_bar_size_x = DataManager.default_player_exp_bar_size_x
	
	if !DataManager.current_player_HP:
		DataManager.current_player_HP = health
	health = DataManager.current_player_HP
	
	_update_exp_ui()
	_update_health_ui(true)
	is_initializing = false


func _update_health_ui(instant: bool = false) -> void:
	if not is_inside_tree() or not health_bar:
		return
		
	if health_label:
		health_label.text = ("%.0f" % health) + "/" + ("%.0f" % max_health)
		
	var target_width: float = default_health_bar_size_x * (health / max_health)
	
	# Останавливаем старые анимации и ОБЯЗАТЕЛЬНО сбрасываем цвет в белый
	if health_tween and health_tween.is_running():
		health_tween.kill()
	health_bar.modulate = Color.WHITE
	
	if damage_bar_tween and damage_bar_tween.is_running():
		damage_bar_tween.kill()
	
	# Мгновенное обновление (при старте сцены)
	if instant:
		health_bar.size.x = target_width
		if damage_bar:
			damage_bar.size.x = target_width
		return
		
	# СЦЕНАРИЙ 1: ПОЛУЧЕНИЕ УРОНА (target_width меньше текущей полоски)
	if target_width < health_bar.size.x:
		health_tween = create_tween()
		health_tween.tween_property(health_bar, "size:x", target_width, 0.15)\
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			
		if damage_bar:
			damage_bar_tween = create_tween()
			damage_bar_tween.tween_interval(0.4)
			damage_bar_tween.tween_property(damage_bar, "size:x", target_width, 0.5)\
				.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
				
	# СЦЕНАРИЙ 2: ЛЕЧЕНИЕ (target_width строго больше текущей полоски)
	elif target_width > health_bar.size.x:
		if damage_bar:
			damage_bar.size.x = target_width
			
		health_tween = create_tween().set_parallel(true)
		health_tween.tween_property(health_bar, "size:x", target_width, 0.4)\
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		
		health_bar.modulate = Color(0.4, 2.0, 0.6) # Ярко-зеленое свечение
		health_tween.tween_property(health_bar, "modulate", Color.WHITE, 0.4)
	
	if damage_flash:
		if health > 0 and (health / max_health) <= 0.25:
			damage_flash.color.a = 0.15


		
func _update_exp_ui():
	if level_label:
		level_label.text="LV: "+str(level)
	if exp_bar:
		exp_bar.size.x=default_exp_bar_size_x*experience/experience_till_next_level[level-1]
		
	
func take_damage(damage: int, is_crit: bool = false) -> void:
	_spawn_popup_number(damage, Color(1.0, 0.25, 0.25) if is_crit else Color.WHITE, is_crit)

	if damage > 0:
		health = max(0, health - damage)
		if camera:
			camera.add_trauma(0.9 if is_crit else 0.5)
		play_hurt_animation(is_crit)
		if hit_player:
			hit_player.play()
	else:
		play_block_animation()
		if parry_player:
			parry_player.play()


func play_hurt_animation(is_crit: bool = false) -> void:
	# А. Красная вспышка экрана
	if damage_flash:
		if flash_tween and flash_tween.is_running():
			flash_tween.kill()
		flash_tween = create_tween()
		
		# При крите вспышка ярче (0.45 прозрачности), при обычном ударе мягче (0.28)
		var peak_alpha = 0.45 if is_crit else 0.28
		damage_flash.color.a = peak_alpha
		flash_tween.tween_property(damage_flash, "color:a", 0.0, 0.35)\
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			
	# Б. Резкая встряска (Shake) самой полоски здоровья
	if health_background:
		if bar_shake_tween and bar_shake_tween.is_running():
			bar_shake_tween.kill()
		bar_shake_tween = create_tween()
		
		var shake_power = 8.0 if is_crit else 4.0
		bar_shake_tween.tween_property(health_background, "position", default_hb_pos + Vector2(-shake_power, -2), 0.04)
		bar_shake_tween.tween_property(health_background, "position", default_hb_pos + Vector2(shake_power, 2), 0.04)
		bar_shake_tween.tween_property(health_background, "position", default_hb_pos + Vector2(-shake_power * 0.5, 0), 0.04)
		bar_shake_tween.tween_property(health_background, "position", default_hb_pos, 0.04)

func play_block_animation() -> void:
	if not health_background:
		return
	if bar_shake_tween and bar_shake_tween.is_running():
		bar_shake_tween.kill()

	bar_shake_tween = create_tween()
	health_background.modulate = Color(0.6, 1.3, 2.0)
	bar_shake_tween.tween_property(health_background, "modulate", Color.WHITE, 0.25)




func death():
	pass

func heal(amount: float) -> void:
	var old_hp = health
	health = min(max_health, health + amount)
	var actual_heal = roundi(health - old_hp)
	
	if actual_heal > 0:
		_spawn_popup_number(actual_heal, Color(0.3, 1.0, 0.4)) # Зеленый цвет
		
func _spawn_popup_number(amount: int, custom_color: Color = Color.WHITE, is_crit: bool = false) -> void:
	if not DAMAGE_NUMBER_SCENE or not health_bar:
		return
	var num = DAMAGE_NUMBER_SCENE.instantiate()
	get_tree().current_scene.add_child(num)
	
	# Позиция появления — по центру над полоской здоровья игрока
	var spawn_pos = health_bar.global_position + Vector2(health_bar.size.x / 2.0, -25.0)
	num.show_damage(amount, spawn_pos, is_crit)
	
	# Применяем кастомный цвет только для не-критических чисел (например, для зеленого хила),
	# чтобы не сбить красный цвет крита, который ставится внутри show_damage()
	if not is_crit and custom_color != Color.WHITE:
		num.modulate = custom_color

	
func play_attack_sound()->void:
	attack_player.play()

func _on_enemy_death(exp_amount:int):
	experience+=exp_amount
