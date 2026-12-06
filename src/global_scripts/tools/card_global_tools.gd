## Глобальный менеджер (Autoload) для работы с картами и боевыми событиями.
## Отвечает за генерацию новых экземпляров карт и передачу сигналов между рукой, полем боя и игроком.
extends Node

## Вызывается, когда игрок нажимает на карту в руке.
## [param _card]: выбранный экземпляр карты.
@warning_ignore("unused_signal")
signal card_picked(_card: Card)

## Вызывается после завершения розыгрыша или сброса карты (триггер для добора новой карты из колоды).
## [param _card]: использованный экземпляр карты.
@warning_ignore("unused_signal")
signal card_is_used(_card: Card)

## Вызывается при гибели любого врага на поле боя для начисления опыта игроку.
## [param experience]: количество опыта, которое дает побежденный враг.
@warning_ignore("unused_signal")
signal enemy_died(experience: int)

## Предзагруженная сцена шаблона карты для быстрого создания экземпляров.
@onready var card_scene: PackedScene = preload(FilePath.CARD_SCENE)


## Создает карту со случайной силой в заданном диапазоне и случайной стихией.
## [param min_power]: минимальное базовое значение силы карты.
## [param max_power]: максимальное базовое значение силы карты.
## Возвращает скрытый экземпляр [Card], добавленный в дерево узлов.
func pick_random_card(min_power: int, max_power: int) -> Card:
	var _power: int = randi_range(min_power, max_power)
	var _element: GlobalTools.ElementType
	match randi_range(0, 5):
		0: _element = GlobalTools.ElementType.Water
		1: _element = GlobalTools.ElementType.Fire
		2: _element = GlobalTools.ElementType.Plant
		3: _element = GlobalTools.ElementType.Earth
		
	var _created_card: Card = card_scene.instantiate()
	_created_card.power = _power
	_created_card.element = _element
	
	add_child(_created_card)
	_created_card.hide()
	return _created_card


## Создает карту заданной стихии со случайной силой в указанном диапазоне.
## [param min_power]: минимальное базовое значение силы карты.
## [param max_power]: максимальное базовое значение силы карты.
## [param element]: стихия карты из перечисления [enum GlobalTools.ElementType].
## Возвращает скрытый экземпляр [Card], добавленный в дерево узлов.
func create_card(min_power: int, max_power: int, element: GlobalTools.ElementType) -> Card:
	var _power: int = randi_range(min_power, max_power)
	var _created_card: Card = card_scene.instantiate()
	_created_card.power = _power
	_created_card.element = element
	add_child(_created_card)
	_created_card.hide()
	return _created_card
