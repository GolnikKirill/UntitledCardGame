## Универсальный артефакт для модификации атаки или защиты игрока.
## Позволяет настраивать плоские (+3) и процентные (*1.15) бонусы с привязкой к стихии прямо в инспекторе.
class_name ArtifactStatBoost
extends ArtifactBase

## Плоская прибавка к атаке игрока (рекомендуемый диапазон под 40 ХП: от -3 до +5).
@export var flat_attack_bonus: float = 0.0

## Множитель атаки игрока (например, 1.15 для +15% к урону).
@export var attack_multiplier: float = 1.0

## Плоская прибавка к защите игрока (рекомендуемый диапазон: от -3 до +5).
@export var flat_defense_bonus: float = 0.0

## Множитель защиты игрока (например, 1.15 для +15% к щиту).
@export var defense_multiplier: float = 1.0

## Если включено — бонус сработает только при использовании указанной стихии.
@export var restrict_to_element: bool = false

## Целевая стихия для активации бонуса.
@export var target_element: GlobalTools.ElementType = GlobalTools.ElementType.Fire


func modify_combat(ctx: DamageContext) -> void:
	if ctx.is_player_attacking:
		if not restrict_to_element or ctx.attack_element == target_element:
			ctx.attack_value = (ctx.attack_value + flat_attack_bonus) * attack_multiplier
	else:
		if not restrict_to_element or ctx.defense_element == target_element:
			ctx.defense_value = (ctx.defense_value + flat_defense_bonus) * defense_multiplier
