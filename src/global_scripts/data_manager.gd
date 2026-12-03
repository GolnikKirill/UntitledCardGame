extends Node

var is_game_initialized: bool = false

var active_deck_data: Array = []
var collection_data: Array = []
var battle_room_number: int = 1
var battle_tier: int = 1
var battle_min_lvl: int = 1
var battle_max_lvl: int = 2

# --- НОВОЕ ---
var battle_min_enemies: int = 1
var battle_max_enemies: int = 1
var current_room_number: int = 1
# ------------

var saved_map_layout: Dictionary = {}
var chest_rewards: Array = []

# --- ПРОГРЕСС ИГРОКА ---
var unlocked_level: int = 11
var visited_special_rooms: Array[int] = [] # Оставим на всякий случай

# НОВОЕ: Разделяем сундуки и кузницы
var visited_chests: Array[int] = [] 
var visited_forges: Array[int] = []
var total_upgrade_charges: int = 0 # Общий запас прокачек

# Функция для сохранения прогресса после боя
func complete_battle(room_number: int):
	if room_number + 1 > unlocked_level:
		unlocked_level = room_number + 1
		print("Открыт новый уровень! Теперь доступно: ", unlocked_level)

# Функция для генерации стартовой колоды при первом запуске
func init_starting_cards():
	# Если игра уже инициализирована или карты есть, ничего не делаем
	if is_game_initialized or not active_deck_data.is_empty():
		return
		
	print("=== Генерация стартовой колоды (7 карт) ===")
	for i in range(7):
		var power = randi_range(20, 30)
		var element = randi_range(0, 3) # 0-3 это базовые стихии
		active_deck_data.append({
			"element": element,
			"power": power
		})
		
	is_game_initialized = true

func open_settings():
	var options_scene = load("res://options.tscn").instantiate()
	get_tree().current_scene.add_child(options_scene)
	if options_scene.has_method("open_settings"):
		options_scene.open_settings()
