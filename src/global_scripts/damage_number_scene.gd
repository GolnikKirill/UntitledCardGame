extends Label

func show_damage(amount: int, start_position: Vector2, is_critical: bool = false) -> void:
	text = str(amount)
	global_position = start_position

	if is_critical:
		modulate = Color(1.0, 0.35, 0.35)
		scale = Vector2(1.4, 1.4)
	else:
		scale = Vector2(0.5, 0.5)

	var random_x := randf_range(-25.0, 25.0)
	var peak_pos := start_position + Vector2(random_x * 0.6, -35.0)
	var end_pos := start_position + Vector2(random_x, -15.0)

	# Общая длительность анимации (было 0.65, стало 1.2)
	var duration := 1.2

	var tween := create_tween().set_parallel(true)

	# 1. Пружинистое увеличение
	var target_scale := 1.2 if is_critical else 1.0
	tween.tween_property(self, "scale", Vector2(target_scale, target_scale), 0.15)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# 2. Сдвиг по горизонтали
	tween.tween_property(self, "global_position:x", end_pos.x, duration)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	# 3. Дуга по вертикали: взлёт (35% времени) и плавный спад (65% времени)
	var y_tween := create_tween()
	y_tween.tween_property(self, "global_position:y", peak_pos.y, duration * 0.35)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	y_tween.tween_property(self, "global_position:y", end_pos.y, duration * 0.65)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	# 4. Растворение только в последние 30% времени полёта
	tween.tween_property(self, "modulate:a", 0.0, duration * 0.3).set_delay(duration * 0.7)

	# Удаляем ноду из памяти
	tween.chain().tween_callback(queue_free)
