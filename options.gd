extends Control

@onready var panel = $VBoxContainer
@onready var close_button = $BackButton

var is_closing: bool = false

func _ready():
	# Панель скрыта до вызова
	panel.visible = false
	$ColorRect.visible = false
	
	if close_button:
		close_button.pressed.connect(_on_close_pressed)

func open_settings():
	# Показываем фон и панель
	$ColorRect.visible = true
	panel.visible = true
	is_closing = false
	
	# Анимация появления (выпрыгивание из центра)
	panel.scale = Vector2(0.1, 0.1)
	panel.pivot_offset = panel.size / 2
	
	var tween = create_tween()
	tween.tween_property(panel, "scale", Vector2(1, 1), 0.4)\
		.set_trans(Tween.TRANS_BOUNCE)\
		.set_ease(Tween.EASE_OUT)

func _on_close_pressed():
	if is_closing: return
	is_closing = true
	
	# Анимация исчезновения (сжатие в точку)
	var tween = create_tween()
	tween.tween_property(panel, "scale", Vector2(0.1, 0.1), 0.2)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN)
	
	# Ждем окончания анимации и удаляем поп-ап полностью
	await tween.finished
	queue_free() # Удаляет сцену настроек из памяти
