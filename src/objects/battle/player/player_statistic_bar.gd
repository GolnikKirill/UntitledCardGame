## UI-компонент полосок здоровья и опыта игрока с анимацией Dark Souls,
## пульсацией сердца и ускоряющимся вращением блика орба опыта.
class_name PlayerStatisticBar
extends Control

@onready var bg_node: Sprite2D = $StatisticBarBackground
@onready var damage_bar: TextureProgressBar = $StatisticBarBackground/DamageBar
@onready var hp_bar: TextureProgressBar = $StatisticBarBackground/HpBar
@onready var exp_bar: TextureProgressBar = $StatisticBarBackground/ExpBar
@onready var heart_icon: Sprite2D = $StatisticBarBackground/HeartIcon
@onready var orb_spec_icon: Sprite2D = $StatisticBarBackground/ExpOrbBaseIcon/ExpOrbSpecIcon

# Текстовые метки из вашего дерева сцены (HP и level)
@onready var health_label: Label = $StatisticBarBackground/HP
@onready var exp_label: Label = $StatisticBarBackground/level

var hp_tween: Tween
var damage_tween: Tween
var exp_tween: Tween
var shake_tween: Tween
var heart_tween: Tween

var default_bg_pos: Vector2
var current_exp_ratio: float = 0.0


func _ready() -> void:
	if bg_node:
		default_bg_pos = bg_node.position
	if heart_icon:
		_start_heart_beat()


func _process(delta: float) -> void:
	# Блик орба вращается плавно при 0% опыта (35 град/сек) и разгоняется до 360 град/сек к новому уровню
	if orb_spec_icon:
		var spin_speed: float = lerp(35.0, 360.0, current_exp_ratio)
		orb_spec_icon.rotation_degrees += spin_speed * delta


## Обновляет шкалу здоровья (мгновенно при старте, с желтым следом при уроне, с зеленой вспышкой при лечении).
func update_health(current_hp: float, max_hp: float, instant: bool = false) -> void:
	if not hp_bar or max_hp <= 0:
		return
		
	if health_label:
		health_label.text = ("%.0f" % current_hp) + "/" + ("%.0f" % max_hp)
		
	if hp_tween and hp_tween.is_running():
		hp_tween.kill()
	hp_bar.modulate = Color.WHITE
	
	if damage_tween and damage_tween.is_running():
		damage_tween.kill()
		
	hp_bar.max_value = max_hp
	if damage_bar:
		damage_bar.max_value = max_hp
		
	if instant:
		hp_bar.value = current_hp
		if damage_bar:
			damage_bar.value = current_hp
		return
		
	# СЦЕНАРИЙ 1: ПОЛУЧЕНИЕ УРОНА
	if current_hp < hp_bar.value:
		hp_tween = create_tween()
		hp_tween.tween_property(hp_bar, "value", current_hp, 0.15)\
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			
		if damage_bar:
			damage_tween = create_tween()
			damage_tween.tween_interval(0.35)
			damage_tween.tween_property(damage_bar, "value", current_hp, 0.45)\
				.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
				
	# СЦЕНАРИЙ 2: ЛЕЧЕНИЕ
	elif current_hp > hp_bar.value:
		if damage_bar:
			damage_bar.value = current_hp
			
		hp_tween = create_tween().set_parallel(true)
		hp_tween.tween_property(hp_bar, "value", current_hp, 0.4)\
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			
		hp_bar.modulate = Color(0.4, 2.0, 0.6)
		hp_tween.tween_property(hp_bar, "modulate", Color.WHITE, 0.4)


## Обновляет шкалу опыта, текст уровня ("LVL: X") и скорость вращения блика орба.
func update_exp(current_exp: int, required_exp: int, level: int, instant: bool = false) -> void:
	if not exp_bar or required_exp <= 0:
		return
		
	current_exp_ratio = clamp(float(current_exp) / float(required_exp), 0.0, 1.0)
	if exp_label:
		exp_label.text = "LVL: " + str(level)
		
	exp_bar.max_value = required_exp
	
	if instant:
		exp_bar.value = current_exp
		return
		
	if exp_tween and exp_tween.is_running():
		exp_tween.kill()
	exp_tween = create_tween()
	exp_tween.tween_property(exp_bar, "value", float(current_exp), 0.35)\
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Встряска всей панели характеристик при получении урона.
func play_hurt_shake(is_crit: bool = false) -> void:
	if not bg_node:
		return
	if shake_tween and shake_tween.is_running():
		shake_tween.kill()
		
	var power = 7.0 if is_crit else 3.5
	shake_tween = create_tween()
	shake_tween.tween_property(bg_node, "position", default_bg_pos + Vector2(-power, -2), 0.04)
	shake_tween.tween_property(bg_node, "position", default_bg_pos + Vector2(power, 2), 0.04)
	shake_tween.tween_property(bg_node, "position", default_bg_pos, 0.04)


## Синий металлический отблеск всей панели при полном блокировании удара (0 урона).
func play_block_flash() -> void:
	if not bg_node:
		return
	if shake_tween and shake_tween.is_running():
		shake_tween.kill()
		
	shake_tween = create_tween()
	bg_node.modulate = Color(0.6, 1.3, 2.0)
	shake_tween.tween_property(bg_node, "modulate", Color.WHITE, 0.25)


## Бесконечная анимация двойного пульса сердца ("тук-тук").
func _start_heart_beat() -> void:
	if not heart_icon:
		return
	if heart_tween and heart_tween.is_running():
		heart_tween.kill()
		
	heart_tween = create_tween().set_loops()
	heart_tween.tween_property(heart_icon, "scale", Vector2(1.16, 1.16), 0.12).set_trans(Tween.TRANS_QUAD)
	heart_tween.tween_property(heart_icon, "scale", Vector2(1.0, 1.0), 0.12)
	heart_tween.tween_property(heart_icon, "scale", Vector2(1.08, 1.08), 0.1)
	heart_tween.tween_property(heart_icon, "scale", Vector2(1.0, 1.0), 0.15)
	heart_tween.tween_interval(0.55)
