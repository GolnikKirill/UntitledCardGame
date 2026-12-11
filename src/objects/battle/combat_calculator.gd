## Статический калькулятор боевого столкновения.
## Рассчитывает итоговый урон с учетом стихийных множителей и активных артефактов.
class_name CombatCalculator

## Выполняет полный цикл расчета столкновения между атакующим и защищающимся.
## [param attacker_action]: действие того, кто наносит удар.
## [param defender_action]: действие того, кто защищается (или лечится).
## [param is_player_attacking]: true, если в этом ходу атакует игрок.
## [param artifacts]: массив активных артефактов игрока.
# В CombatCalculator.gd:
static func calculate(
	attacker_action: Attack, 
	defender_action: Attack, 
	is_player_attacking: bool, 
	artifacts: Array[ArtifactBase],
	player_debuff: float = 0.0
) -> DamageContext:
	var ctx := DamageContext.new()
	ctx.is_player_attacking = is_player_attacking
	ctx.attack_element = attacker_action.element
	ctx.defense_element = defender_action.element
	
	var mult := GlobalTools.check_element_multiplier(ctx.attack_element, ctx.defense_element)
	ctx.is_critical = (mult > 1.0)
	
	if is_player_attacking:
		ctx.attack_value = max(0.0, (attacker_action.damage * mult) - player_debuff)
		ctx.defense_value = defender_action.damage
	else:
		ctx.attack_value = attacker_action.damage * mult
		var def_mult: float = BalanceConfig.NEUTRAL_DEFENSE_MULT if is_equal_approx(mult, 1.0) else 1.0
		# Дебафф Игры+: за каждый пройденный круг блок игрока снижается еще на 5%
		def_mult = max(0.4, def_mult - (0.05 * DataManager.ng_plus_cycle))
		ctx.defense_value = max(0.0, (defender_action.damage * def_mult) - player_debuff)


		
	for artifact in artifacts:
		artifact.modify_combat(ctx)
		
	ctx.final_damage = max(0, roundi(ctx.attack_value - ctx.defense_value))
	return ctx

## Рассчитывает итоговую силу карты для атаки и защиты с учетом уровня игрока и всех артефактов.
## Рассчитывает итоговую силу карты для атаки и защиты с учетом всех артефактов и дебаффов.
static func get_card_preview(
	card_power: int, 
	element: GlobalTools.ElementType, 
	artifacts: Array[ArtifactBase],
	player_debuff: float = 0.0
) -> Dictionary:
	if element == GlobalTools.ElementType.Life or element == GlobalTools.ElementType.Curse:
		return {"base": card_power, "attack": card_power, "defense": card_power}
		
	# 1. Симулируем фазу Атаки (с вычетом текущего дебаффа от проклятия)
	var atk_ctx := DamageContext.new()
	atk_ctx.is_player_attacking = true
	atk_ctx.attack_value = max(0.0, float(card_power) - player_debuff)
	atk_ctx.defense_value = 0.0
	atk_ctx.attack_element = element
	atk_ctx.defense_element = GlobalTools.ElementType.Life
	for art in artifacts:
		art.modify_combat(atk_ctx)
		
	# 2. Симулируем фазу Защиты (с вычетом текущего дебаффа от проклятия)
	var def_ctx := DamageContext.new()
	def_ctx.is_player_attacking = false
	def_ctx.attack_value = 0.0
	def_ctx.defense_value = max(0.0, float(card_power) - player_debuff)
	def_ctx.attack_element = GlobalTools.ElementType.Life
	def_ctx.defense_element = element
	for art in artifacts:
		art.modify_combat(def_ctx)
		
	return {
		"base": card_power,
		"attack": roundi(atk_ctx.attack_value),
		"defense": roundi(def_ctx.defense_value)
	}
