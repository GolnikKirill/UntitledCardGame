## Глобальный менеджер (Autoload) для управления врагами, их прогрессией и спавном.
## Автоматически сканирует директории сцен врагов по тирам и создает их экземпляры для боевой сцены.
extends Node

## Вызывается при клике игрока по врагу на поле боя.
## [param this_enemy]: выбранный экземпляр врага.
@warning_ignore("unused_signal")
signal enemy_picked(this_enemy: Enemy)

## Множитель увеличения максимального здоровья врага за каждый уровень выше 1-го (+20%).
const ENEMY_HP_MULTIPLYER: float = BalanceConfig.ENEMY_HP_PER_LVL_MULT

## Множитель увеличения базовой силы атаки/защиты врага за каждый уровень выше 1-го (+10%).
const ENEMY_ATK_MULTIPLYER: float = BalanceConfig.ENEMY_ATK_PER_LVL_MULT

## Список директорий со сценами врагов для разных уровней сложности.
var enemy_folders: Array[String] = [
	FilePath.DIR_ENEMIES + "cave/tier_1/",
	FilePath.DIR_ENEMIES + "cave/tier_2/",
	FilePath.DIR_ENEMIES + "cave/bosses/"
]

## Пул предзагруженных сцен врагов ([PackedScene]), сгруппированный по номеру тира (1, 2, 3).
var enemy_pool: Dictionary = {
	1: [] as Array[PackedScene],
	2: [] as Array[PackedScene],
	3: [] as Array[PackedScene]
}


func _ready() -> void:
	# Сканируем папки и наполняем пулы врагов при запуске игры
	_load_tier_from_folder(FilePath.DIR_ENEMIES + "cave/tier_1/", 1)
	_load_tier_from_folder(FilePath.DIR_ENEMIES + "cave/tier_2/", 2)
	_load_tier_from_folder(FilePath.DIR_ENEMIES + "cave/bosses/", 3)


## Сканирует указанную папку, загружает все сцены врагов ([code].tscn[/code] и [code].remap[/code] для экспортированных билдов)
## и добавляет их в [member enemy_pool] под соответствующим тиром.
## [param folder_path]: путь к директории со сценами врагов.
## [param tier]: числовой тир сложности (1, 2 или 3).
func _load_tier_from_folder(folder_path: String, tier: int) -> void:
	var dir = DirAccess.open(folder_path)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir() and (file_name.ends_with(".tscn") or file_name.ends_with(".remap")):
				var clean_name = file_name.replace(".remap", "")
				var enemy_scene = load(folder_path + clean_name)
				if enemy_scene is PackedScene:
					enemy_pool[tier].append(enemy_scene)
			file_name = dir.get_next()
		dir.list_dir_end()


## Создает и возвращает случайный экземпляр врага из пула указанного тира.
## [param tier]: требуемый тир врага (1 — обычные, 2 — элитные/мини-боссы, 3 — боссы).
## Возвращает готовый узел [Enemy] или [code]null[/code], если пул для данного тира пуст.
func spawn_enemy_by_tier(tier: int) -> Enemy:
	if not enemy_pool.has(tier) or enemy_pool[tier].is_empty():
		push_error("Ошибка: Нет врагов для тира " + str(tier))
		return null
		
	var random_scene: PackedScene = enemy_pool[tier].pick_random()
	var enemy_instance: Enemy = random_scene.instantiate()
	
	return enemy_instance
