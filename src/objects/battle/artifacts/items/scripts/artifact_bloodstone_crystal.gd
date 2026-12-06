## Восстанавливает игроку здоровье за каждого убитого врага в бою.
class_name ArtifactVampireCrystal
extends ArtifactBase

## Количество здоровья, восстанавливаемое при убийстве врага.
@export var heal_on_kill: float = 4.0

func on_enemy_killed(player: Player, _dead_enemy: Enemy) -> void:
	if player:
		player.heal(heal_on_kill)
