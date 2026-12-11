## Основной класс игрока. Управляет здоровьем, опытом, уровнем, звуками и эффектами экрана.
class_name Player
extends Control

const DAMAGE_NUMBER_SCENE = preload(FilePath.DAMAGE_NUMBER)

@onready var stat_bar: PlayerStatisticBar = $PlayerStatisticBar
@onready var damage_flash: ColorRect = $DamageFlash
@onready var camera: Camera2D = $Camera2D
@onready var card_manager:CardManager=$card_manager

@onready var hit_player: AudioStreamPlayer = $HitPlayer
@onready var parry_player: AudioStreamPlayer = $ParryPlayer
@onready var heal_player: AudioStreamPlayer = $HealPlayer
@onready var lvl_up_player: AudioStreamPlayer = $LevelUpPlayer

var is_initializing: bool = true
var flash_tween: Tween

var base_health: float = BalanceConfig.PLAYER_BASE_HP
var experience_till_next_level: Array[int] = [10,]

var level: int = 1:
	set(value):
		if value > level and is_inside_tree() and not is_initializing:
			DataManager.pending_level_ups += (value - level)
			if lvl_up_player:
				lvl_up_player.play()
		level = value
		var result_multiply = level - 1
		max_health = base_health * pow(BalanceConfig.PLAYER_HP_PER_LVL_MULT,
		 result_multiply)
		attack_multiplyer = pow(BalanceConfig.PLAYER_ATK_PER_LVL_MULT, 
		result_multiply)
		DataManager.current_player_level=level

var attack_multiplyer: float = 1.0

var max_health: float = base_health:
	set(value):
		max_health = value
		_update_health_ui(is_initializing)

var health: float = max_health:
	set(value):
		health = clamp(value, 0.0, max_health)
		_update_health_ui(is_initializing)

var experience: int = 0:
	set(value):
		experience = value
		_check_level_up()
		_update_exp_ui(is_initializing)


func _ready() -> void:
	is_initializing = true
	
	for i in range(1,100):
		var last_exp:int=experience_till_next_level[i-1]
		experience_till_next_level.append(last_exp+2*(i+1))
		print(experience_till_next_level[i])
	
	CardGlobalTools.enemy_died.connect(_on_enemy_death)
	
	# Восстанавливаем опыт и уровень из DataManager
	level=DataManager.current_player_level
	experience = DataManager.current_player_experience
	
	# Восстанавливаем здоровье из DataManager (если первый запуск — ставим полное)
	if DataManager.current_player_HP <= 0.0:
		DataManager.current_player_HP = max_health
	health = DataManager.current_player_HP
	
	_update_health_ui(true)
	_update_exp_ui(true)
	is_initializing = false


## Наносит урон игроку или проигрывает анимацию блока, если урон равен 0.
func take_damage(damage: int, is_crit: bool = false) -> void:
	_spawn_popup_number(damage, Color(1.0, 0.25, 0.25) if is_crit else Color.WHITE, is_crit)
	
	if damage > 0:
		health = max(0.0, health - damage)
		if camera:
			camera.add_trauma(0.9 if is_crit else 0.5)
		if stat_bar:
			stat_bar.play_hurt_shake(is_crit)
		_play_screen_flash(is_crit)
		if hit_player:
			hit_player.play()
	else:
		if stat_bar:
			stat_bar.play_block_flash()
		if parry_player:
			parry_player.play()


## Восстанавливает здоровье игроку и показывает зеленые цифры лечения.
func heal(amount: float) -> void:
	var old_hp = health
	health = min(max_health, health + amount)
	var actual_heal = roundi(health - old_hp)
	
	if actual_heal > 0:
		_spawn_popup_number(actual_heal, Color(0.3, 1.0, 0.4), false)
		if heal_player:
			heal_player.play()


func _on_enemy_death(exp_amount: int) -> void:
	experience += exp_amount


func _check_level_up() -> void:
	while level <= experience_till_next_level.size() and experience >= experience_till_next_level[level - 1]:
		experience -= experience_till_next_level[level - 1]
		level += 1
		# При повышении уровня слегка подлечиваем игрока (на 20% от макс. ХП)
		heal(max_health * BalanceConfig.PLAYER_LEVELUP_HEAL_RATIO)


func _update_health_ui(instant: bool = false) -> void:
	if not is_inside_tree():
		return
	if stat_bar:
		stat_bar.update_health(health, max_health, instant)
	if damage_flash:
		if health > 0 and (health / max_health) <= 0.25:
			damage_flash.color.a = 0.15
		elif not (flash_tween and flash_tween.is_running()):
			damage_flash.color.a = 0.0


func _update_exp_ui(instant: bool = false) -> void:
	if not is_inside_tree() or not stat_bar:
		return
	var req_exp: int = experience_till_next_level[min(level - 1, experience_till_next_level.size() - 1)]
	stat_bar.update_exp(experience, req_exp, level, instant)


func _play_screen_flash(is_crit: bool) -> void:
	if not damage_flash:
		return
	if flash_tween and flash_tween.is_running():
		flash_tween.kill()
		
	damage_flash.color.a = 0.45 if is_crit else 0.25
	var target_alpha = 0.15 if (health > 0 and (health / max_health) <= 0.25) else 0.0
	
	flash_tween = create_tween()
	flash_tween.tween_property(damage_flash, "color:a", target_alpha, 0.35)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _spawn_popup_number(amount: int, custom_color: Color = Color.WHITE, is_crit: bool = false) -> void:
	if not DAMAGE_NUMBER_SCENE:
		return
	var num = DAMAGE_NUMBER_SCENE.instantiate()
	get_tree().current_scene.add_child(num)
	
	# Позиция вылета цифр над панелью статистики
	var spawn_pos = stat_bar.global_position + Vector2(stat_bar.size.x / 2.0, -10.0) if stat_bar else Vector2(180, 420)
	num.show_damage(amount, spawn_pos, is_crit)
	
	if not is_crit and custom_color != Color.WHITE:
		num.modulate = custom_color
