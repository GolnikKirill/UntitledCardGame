class_name Attack
extends RefCounted

var damage: int
var element: String
var is_heal: bool = false
var is_debuff: bool = false

func _init(_damage: int, _element: String):
	damage = _damage
	element = _element
	
	# Проверяем стихию
	if element == "Life":
		is_heal = true
		# Лечение: обычно оно слабее урона, умножим на 2, чтобы было эффективно
		damage = _damage * 2 
	elif element == "Death":
		is_debuff = true
		# Дебафф: урон будет 0, но враг получит эффект (пока просто флаг)
		damage = 0 
