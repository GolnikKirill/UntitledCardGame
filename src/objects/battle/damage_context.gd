## Контекст одного боевого столкновения (паттерн Pipeline).
## Передается по цепочке через все артефакты для модификации параметров удара.
class_name DamageContext
extends RefCounted

## true — атакует игрок; false — атакует враг.
var is_player_attacking: bool

## Текущее значение силы атаки (изменяется стихиями и артефактами).
var attack_value: float

## Текущее значение защиты (блокирует часть или весь урон).
var defense_value: float

## Стихия атакующей стороны.
var attack_element: GlobalTools.ElementType

## Стихия защищающейся стороны.
var defense_element: GlobalTools.ElementType

## Флаг критического удара (true, если сработало преимущество стихии > 1.0).
var is_critical: bool = false

## Итоговый урон, который будет вычтен из здоровья цели.
var final_damage: int = 0
