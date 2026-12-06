## Модель данных одного боевого действия (карты игрока или шага из паттерна врага).
## Хранит базовую силу, стихию и тип эффекта (лечение или проклятие) для передачи в [CombatCalculator].
class_name Attack
extends RefCounted

## Базовая величина урона, щита или лечения (до применения стихийных множителей и артефактов).
var damage: float

## Стихия действия из перечисления [enum GlobalTools.ElementType].
var element: GlobalTools.ElementType

## Если [code]true[/code] — действие восстанавливает здоровье вместо нанесения урона или защиты.
var is_heal: bool = false

## Если [code]true[/code] — действие накладывает ослабление (проклятие) на цель.
var is_debuff: bool = false


## Создает новый экземпляр боевого действия и автоматически определяет его тип по стихии.
## [param _damage]: базовое значение силы действия.
## [param _element]: стихия действия из [enum GlobalTools.ElementType].
func _init(_damage: float, _element: GlobalTools.ElementType) -> void:
	damage = _damage
	element = _element
	
	if _element == GlobalTools.ElementType.Life:
		is_heal = true
	elif _element == GlobalTools.ElementType.Curse:
		is_debuff = true
