extends CanvasLayer

@onready var panel = $VBoxContainer
@onready var close_button = $BackButton
@onready var music_slider = $VBoxContainer/MusicRow/MusicSlider
@onready var sound_slider = $VBoxContainer/SoundRow/SoundSlider

var is_closing: bool = false

func _ready():
	# Подключаем сигналы
	music_slider.value_changed.connect(_on_music_changed)
	sound_slider.value_changed.connect(_on_sound_changed)
	
	panel.visible = false
	$ColorRect.visible = false
	
	if close_button:
		close_button.pressed.connect(_on_close_pressed)
		
	# Загружаем настройки при старте
	load_settings()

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
	
	# Ждем окончания анимации и удаляем поп-ап
	await tween.finished
	queue_free()

# --- НАСТРОЙКИ ЗВУКА ---
func _on_music_changed(value: float):
	var db = linear_to_db(value / 100.0)
	AudioServer.set_bus_volume_db(1, db) # 1 - Music
	save_settings()

func _on_sound_changed(value: float):
	var db = linear_to_db(value / 100.0)
	AudioServer.set_bus_volume_db(2, db) # 2 - SFX
	save_settings()

# --- СОХРАНЕНИЕ / ЗАГРУЗКА ---
func save_settings():
	var config = ConfigFile.new()
	config.set_value("audio", "music_volume", music_slider.value)
	config.set_value("audio", "sound_volume", sound_slider.value)
	config.save("user://settings.cfg")

func load_settings():
	var config = ConfigFile.new()
	if config.load("user://settings.cfg") != OK:
		return
	music_slider.value = config.get_value("audio", "music_volume", 100.0)
	sound_slider.value = config.get_value("audio", "sound_volume", 100.0)
	
	# Применяем настройки
	_on_music_changed(music_slider.value)
	_on_sound_changed(sound_slider.value)
