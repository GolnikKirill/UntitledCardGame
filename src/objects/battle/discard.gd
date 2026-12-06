extends Control

class_name Discard

@onready var sprite:Sprite2D=$Sprite2D
@onready var damage_player:AudioStreamPlayer=$AudioStreamPlayer

var is_turn_taken=false:
	set(value):
		is_turn_taken=value
		set_exhausted_status(value)
var is_picked=false

var scale_tween:Tween
var exhausted_tween:Tween
var damage_tween:Tween


func _ready() -> void:
	pass

func _gui_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if is_turn_taken:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		GlobalTools.discard_is_picked.emit()

func set_exhausted_status(exhausted:bool):
	if damage_tween and damage_tween.is_running():
		await damage_tween.finished
	if exhausted_tween and exhausted_tween.is_running():
		await exhausted_tween.finished
	exhausted_tween = create_tween()
	
	
	if exhausted:
		# Окрашиваем в темно-серый цвет за 0.3 секунды
		var target_color = Color(0.4, 0.4, 0.4, 1.0) 
		exhausted_tween.tween_property(sprite, "modulate", target_color, 0.3)
	else:
		# Возвращаем обычный цвет (для начала нового хода/раунда)
		exhausted_tween.tween_property(sprite, "modulate", Color.WHITE, 0.3)

func discard_card():
	play_damage_flash()

func play_damage_flash():
	if damage_tween and damage_tween.is_running():
		damage_tween.kill()
	damage_tween = create_tween()
	
	# 1. Мгновенно делаем спрайт ярко-белым
	# Color(красный, зеленый, синий, альфа-канал)
	sprite.modulate = Color(2.0, 2., 2., 1.0) # Значение 2.0 дает эффект небольшого свечения (HDR)
	
	# 2. Плавно за 0.2 секунды возвращаем цвет к обычному (белому)
	damage_tween.tween_property(sprite, "modulate", Color.WHITE, 0.2)

	damage_player.play()
func zoom_in():
	if scale_tween and scale_tween.is_running():
		scale_tween.kill()
	scale_tween=create_tween()
	
	scale_tween.tween_property(self,"scale",Vector2(1.5,1.5),0.5)\
	.set_trans(Tween.TRANS_CUBIC)\
	.set_ease(Tween.EASE_OUT)
	
func zoom_out():
	if scale_tween and scale_tween.is_running():
		scale_tween.kill()
	scale_tween=create_tween()
	
	scale_tween.tween_property(self,"scale",Vector2(1,1),0.5)\
	.set_trans(Tween.TRANS_CUBIC)\
	.set_ease(Tween.EASE_OUT)
