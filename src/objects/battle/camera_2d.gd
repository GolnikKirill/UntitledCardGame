extends Camera2D

var trauma: float = 0.0        # Текущая сила тряски (от 0.0 до 1.0)
var decay: float = 1.2         # Скорость затухания
var max_offset: float = 12.0   # Максимальный сдвиг в пикселях (для 360x640 идеально 8-15 px)

# Вызывайте при получении урона: add_trauma(0.5) — обычный удар, add_trauma(1.0) — сильный
func add_trauma(amount: float) -> void:
	trauma = clamp(trauma + amount, 0.0, 1.0)

func _process(delta: float) -> void:
	if trauma > 0.0:
		trauma = max(trauma - decay * delta, 0.0)
		_shake()
	elif offset != Vector2.ZERO:
		offset = Vector2.ZERO

func _shake() -> void:
	var amount := trauma
	# round() сохраняет чёткость пикселей при тряске
	var offset_x = round(max_offset * amount * randf_range(-1.0, 1.0))
	var offset_y = round(max_offset * amount * randf_range(-1.0, 1.0))
	offset = Vector2(offset_x, offset_y)
