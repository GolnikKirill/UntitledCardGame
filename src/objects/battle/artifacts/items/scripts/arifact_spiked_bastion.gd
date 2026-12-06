## Наносит ответный урон врагу при полном блокировании его атаки (0 полученного урона).
class_name ArtifactSpikedBastion
extends ArtifactBase

## Количество ответного урона, которое получает атакующий враг.
@export var thorns_damage: int = 4

func on_player_defended(_player: Player, attacker: Enemy, damage_taken: int) -> void:
	if damage_taken == 0 and attacker and attacker.is_alive:
		attacker.take_damage(thorns_damage, false)
