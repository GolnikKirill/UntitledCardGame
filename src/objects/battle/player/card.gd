@tool
class_name Card
extends Control


@export var element: GlobalTools.ElementType = GlobalTools.ElementType.Fire:
	set(value):
		element = value
		_update_attack_data()
		_update_graphics()
@export var power: int = 1:
	set(value):
		power = value
		_update_attack_data()
		_update_graphics()
@export var cardEnemy: Enemy
@onready var cardRect: TextureRect = $CardRect
@onready var cardValue: Label= $CardRect/Power 
var card_attack: Attack


var card_tween:Tween
var is_picked_up:bool=false

var start_y:float=0.0
var max_y:float=0.0

func _ready() -> void:
	_update_graphics()
	
	# Задаем размер, чтобы GridContainer и HBoxContainer могли их расставить
	custom_minimum_size = Vector2(80, 160)
	size = Vector2(80, 160)
	
	# ВАЖНО: Принудительно показываем карту (она по умолчанию скрыта)
	show() 
	
	max_y = size.y / 2
	if not Engine.is_editor_hint():
		start_y = global_position.y


func _gui_input(event: InputEvent) -> void:
	# Если мы в инвентаре — не реагируем на клики (чтобы работал Drag & Drop)
	var current_scene = get_tree().current_scene
	if current_scene and current_scene.name == "inventory":
		return
		
	if Engine.is_editor_hint():
		return
		
	# В битве — при клике левой кнопкой мыши выбираем карту
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		CardGlobalTools.card_picked.emit(self)

func _update_graphics() -> void:
	if not is_inside_tree() or cardRect == null:
		return
	var element_name: String = GlobalTools.ElementType.keys()[element].to_lower()		
	var cardPath = FilePath.DIR_CARDS + element_name + "_card" + ".png"
	if element_name == "curse" and cardValue:
		cardValue.add_theme_color_override("font_color", Color.WHITE)
	if ResourceLoader.exists(cardPath):
		cardRect.texture = load(cardPath)
	if cardValue:
		cardValue.text = str(power)

# Измените методы внутри скрипта Card:
func _update_attack_data() -> void:
	card_attack = Attack.new(power, element)

func move_card_up():
	# ИСПРАВЛЕНИЕ: Убиваем именно сохраненный в классе твин
	if card_tween and card_tween.is_running():
		card_tween.kill()
		
	card_tween = create_tween()
	# ИСПРАВЛЕНИЕ: Работаем через локальный position, так как картой управляет менеджер Control
	card_tween.tween_property(self, "position:y", start_y - max_y, 0.5)\
	.set_trans(Tween.TRANS_CUBIC)\
	.set_ease(Tween.EASE_OUT)

func move_card_down():
	# ИСПРАВЛЕНИЕ: Убиваем именно сохраненный в классе твин
	if card_tween and card_tween.is_running():
		card_tween.kill()
		
	card_tween = create_tween()
	# ИСПРАВЛЕНИЕ: Возвращаем строго на start_y, который ей насчитал CardManager
	card_tween.tween_property(self, "position:y", start_y, 0.5)\
	.set_trans(Tween.TRANS_CUBIC)\
	.set_ease(Tween.EASE_OUT)

# --- ЛОГИКА ПЕРЕТАСКИВАНИЯ (DRAG AND DROP) ---

func _get_drag_data(_at_position: Vector2) -> Variant:
	# --- НОВОЕ: Свайп разрешен ТОЛЬКО в инвентаре ---
	var current_scene = get_tree().current_scene
	if current_scene and current_scene.name != "inventory":
		return null
	# ------------------------------------------------
	
	# Создаем визуальный образ карты, который будет лететь за мышкой
	var drag_preview = TextureRect.new()
	drag_preview.texture = $CardRect.texture
	drag_preview.custom_minimum_size = size
	drag_preview.size = size
	drag_preview.modulate = Color(1, 1, 1, 0.8) 
	set_drag_preview(drag_preview)
	
	# Возвращаем саму карту, чтобы знать, что тащим
	return self

# --- ПРИЕМ КАРТ ДРУГ НА ДРУГА (СВАП) ---

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	# Разрешаем дроп, только если тащат другую карту (и мы в инвентаре)
	var current_scene = get_tree().current_scene
	if current_scene and current_scene.name != "inventory":
		return false
		
	if data is Card and data != self:
		return true
	return false

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var incoming_card = data as Card
	
	# Если карты из разных зон (одна в колоде, другая в коллекции)
	if get_meta("is_in_deck") != incoming_card.get_meta("is_in_deck"):
		var my_parent = get_parent()
		var incoming_parent = incoming_card.get_parent()
		
		# Меняем местами визуально
		my_parent.remove_child(self)
		incoming_parent.remove_child(incoming_card)
		
		my_parent.add_child(incoming_card)
		incoming_parent.add_child(self)
		
		# Меняем метки
		var my_was_in_deck = get_meta("is_in_deck")
		set_meta("is_in_deck", incoming_card.get_meta("is_in_deck"))
		incoming_card.set_meta("is_in_deck", my_was_in_deck)
		
		# Просим инвентарь сохранить новые данные
		var inventory = get_tree().current_scene
		if inventory.has_method("update_data_from_ui"):
			inventory.update_data_from_ui()
