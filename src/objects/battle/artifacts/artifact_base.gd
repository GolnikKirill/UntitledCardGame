## Базовый ресурс для создания артефактов и пассивных трейтов.
class_name ArtifactBase
extends Resource

## Уникальный строковый идентификатор артефакта для сохранения в JSON.
@export var id: String

## Название артефакта, отображаемое в интерфейсе игрока.
@export var title: String

## Иконка артефакта для отображения в сундуках, инвентаре и панели боя.
@export var icon: Texture2D

## Описание эффекта артефакта для всплывающей подсказки.
@export_multiline var description: String


## Вызывается во время расчета любого столкновения (атаки или защиты).
func modify_combat(_ctx: DamageContext) -> void:
	pass

## Вызывается в начале каждого раунда боя.
func on_turn_start(_player: Player) -> void:
	pass

## Вызывается в конце фазы защиты игрока (когда враг атаковал, а игрок закрылся картой).
## [param _player]: узел игрока.
## [param _attacker]: враг, который наносил удар.
## [param _damage_taken]: итоговый урон, прошедший по игроку (0, если удар полностью заблокирован).
func on_player_defended(_player: Player, _attacker: Enemy, _damage_taken: int) -> void:
	pass

## Вызывается в момент гибели врага на поле боя.
## [param _player]: узел игрока.
## [param _dead_enemy]: побежденный враг.
func on_enemy_killed(_player: Player, _dead_enemy: Enemy) -> void:
	pass
