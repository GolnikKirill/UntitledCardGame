extends CanvasLayer

@onready var transition_rect: ColorRect = $ColorRect
@onready var shader_mat: ShaderMaterial = transition_rect.material
@onready var transition_sound: AudioStreamPlayer = $TransitionSound

var _is_transitioning: bool = false


func _ready() -> void:
	shader_mat.set_shader_parameter("progress", 0.0)
	transition_rect.visible = false

func change_scene(scene_path: String, duration: float = 0.6) -> void:
	if _is_transitioning: return
	_is_transitioning = true
	
	transition_rect.visible = true
	transition_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	
	transition_sound.pitch_scale = 0.92
	transition_sound.play()
	
	# 1. Волна закрывает экран
	shader_mat.set_shader_parameter("reverse", false)
	var tween_out := create_tween()
	tween_out.tween_method(_set_progress, 0.0, 1.0, duration)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)
	await tween_out.finished

	# 2. Меняем сцену
	get_tree().change_scene_to_file(scene_path)

	# 3. Волна открывает новую сцену
	transition_sound.pitch_scale = 1.08
	transition_sound.play()
	
	shader_mat.set_shader_parameter("reverse", true)
	var tween_in := create_tween()
	tween_in.tween_method(_set_progress, 1.0, 0.0, duration)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)
	await tween_in.finished

	transition_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	transition_rect.visible = false
	
	_is_transitioning = false

func _set_progress(value: float) -> void:
	shader_mat.set_shader_parameter("progress", value)

func transition_out(duration: float = 0.6) -> void:
	transition_rect.visible = true
	transition_rect.mouse_filter = Control.MOUSE_FILTER_STOP

	shader_mat.set_shader_parameter("reverse", false)
	var tween_out := create_tween()
	tween_out.tween_method(_set_progress, 0.0, 1.0, duration)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)
	await tween_out.finished

func quit_game(duration: float = 0.6) -> void:
	if _is_transitioning:
		return
	_is_transitioning = true

	# Если есть MusicManager — параллельно глушим музыку
	MusicManager.fade_out_and_stop(duration)

	# Ждём, пока квадраты закроют экран
	await transition_out(duration)

	# Закрываем игру
	get_tree().quit()
