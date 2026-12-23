extends Node
class_name CharacterProgression

signal progression_changed(level: int, xp: int, next_xp: int)
signal reward_received(amount: int)

var level: int = 1
var experience: int = 0
var next_level_xp: int = 100
var bonus_health: int = 0
var bonus_damage: int = 0

func add_experience(amount: int) -> void:
    if amount <= 0:
        return
    experience += amount
    reward_received.emit(amount)
    while experience >= next_level_xp:
        experience -= next_level_xp
        level += 1
        next_level_xp = int(round(next_level_xp * 1.35))
        bonus_health += 10
        bonus_damage += 2
    progression_changed.emit(level, experience, next_level_xp)

func get_max_health(base_health: int) -> int:
    return base_health + bonus_health

func get_bonus_damage() -> int:
    return bonus_damage
