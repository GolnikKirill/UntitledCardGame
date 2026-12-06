## Усиливает стихийное превосходство игрока на 15%.
class_name ArtifactResonancePrism
extends ArtifactBase

func modify_combat(ctx: DamageContext) -> void:
	if ctx.is_critical:
		if ctx.is_player_attacking:
			ctx.attack_value *= 1.15
		else:
			ctx.defense_value *= 1.15
