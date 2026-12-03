extends AudioStreamPlayer

var _fade_tween: Tween

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func play_music(track: AudioStream, fade_duration: float = 1.0) -> void:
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
