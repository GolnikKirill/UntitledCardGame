extends AudioStreamPlayer

## Звук нажатия на любую кнопку в интерфейсе.
const UI_CLICK_SOUNDS: Array[AudioStream] = [
	preload("res://src/sounds/UI/UI_003.wav"),
	preload("res://src/sounds/UI/UI_004.wav"),
	preload("res://src/sounds/UI/UI_005.wav"),
]

var _fade_tween: Tween
var _should_loop: bool = true
var _sfx_click_player: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	finished.connect(_on_track_finished)
	_init_ui_click_sound()

## Настраивает глобальный перехватчик кликов для всех кнопок в игре.
func _init_ui_click_sound() -> void:
	_sfx_click_player = AudioStreamPlayer.new()
	_sfx_click_player.bus = "SFX"
	_sfx_click_player.volume_db = -6.0
	add_child(_sfx_click_player)
	
	# Подписываемся на появление любого узла в дереве сцен
	get_tree().node_added.connect(_on_node_added)

func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		# Убираем стандартную обводку фокуса при нажатии у всех кнопок в игре
		node.focus_mode = Control.FOCUS_NONE
		
		if not node.has_meta("no_click_sound"):
			if not node.pressed.is_connected(play_ui_click):
				node.pressed.connect(play_ui_click)


## Проигрывает звук клика с легким случайным изменением тона.
func play_ui_click() -> void:
	if _sfx_click_player and not UI_CLICK_SOUNDS.is_empty():
		_sfx_click_player.stream = UI_CLICK_SOUNDS.pick_random()
		_sfx_click_player.pitch_scale = randf_range(0.95, 1.05)
		_sfx_click_player.play()

func play_music(track: AudioStream, fade_duration: float = 1.0, loop: bool = true) -> void:
	_should_loop = loop
	if stream == track and playing:
		return

	if _fade_tween:
		_fade_tween.kill()

	stream = track
	volume_db = -40.0
	play()

	_fade_tween = create_tween()
	_fade_tween.tween_property(self, "volume_db", 0.0, fade_duration)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_OUT)

func fade_out_and_stop(fade_duration: float = 1.0) -> void:
	_should_loop = false
	if not playing:
		return

	if _fade_tween:
		_fade_tween.kill()

	_fade_tween = create_tween()
	_fade_tween.tween_property(self, "volume_db", -40.0, fade_duration)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN)

	await _fade_tween.finished
	stop()

func _on_track_finished() -> void:
	if _should_loop and stream:
		play()
