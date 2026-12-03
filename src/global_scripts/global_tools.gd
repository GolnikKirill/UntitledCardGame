extends Node

enum ElementType {Water,Fire,Plant,Earth,Life,Death}

const ADVANTAGES := {
	ElementType.Water: ElementType.Fire,
	ElementType.Fire: ElementType.Plant,
	ElementType.Plant: ElementType.Earth,
	ElementType.Earth: ElementType.Water,
}

func check_element_multiplier(attacker_element: ElementType, defender_element: ElementType) -> int:
	if ADVANTAGES.get(attacker_element) == defender_element:
		return 1.5
	return 1
	
func is_critical_elemetal_damage(attacker_element: ElementType, defender_element: ElementType) -> int:
	if ADVANTAGES.get(attacker_element) == defender_element:
		return true
	return false	
