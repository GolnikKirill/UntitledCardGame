## Статический калькулятор боевого столкновения.
## Рассчитывает итоговый урон с учетом стихийных множителей и активных артефактов.
class_name CombatCalculator

## Выполняет полный цикл расчета столкновения между атакующим и защищающимся.
## [param attacker_action]: действие того, кто наносит удар.
## [param defender_action]: действие того, кто защищается (или лечится).
## [param is_player_attacking]: true, если в этом ходу атакует игрок.
## [param artifacts]: массив активных артефактов игрока.
static func calculate(attacker_action: Attack, defender_action: Attack, is_player_attacking: bool, artifacts: Array[ArtifactBase]) -> DamageContext:
	var ctx = DamageContext.new()
	ctx.is_player_attacking = is_player_attacking
	ctx.attack_value = attacker_action.damage
	ctx.defense_value = defender_action.damage
	ctx.attack_element = attacker_action.element
	ctx.defense_element = defender_action.element
	
# Считаем множитель только один раз — для столкновения стихий \
	var mult = GlobalTools.check_element_multiplier(ctx.attack_element, ctx.defense_element)
	ctx.attack_value *= mult
	
	# 2. Пропускаем через артефакты
	for artifact in artifacts:
		artifact.modify_combat(ctx)
		
	# 3. Считаем итог (если защищающийся сыграл Хил, его защита = 0)
	if defender_action.is_heal:
		ctx.defense_value = 0
		
	ctx.final_damage = max(0, roundi(ctx.attack_value - ctx.defense_value))
	return ctx
