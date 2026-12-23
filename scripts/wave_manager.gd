extends Node
class_name WaveManager

signal wave_started(wave_number: int, enemy_count: int)
signal wave_cleared(wave_number: int)
signal enemies_remaining_changed(remaining: int)

var enemy_scene_script = preload("res://scripts/enemy_ai.gd")
var target: Node3D
var world_parent: Node3D
var current_wave: int = 0
var remaining: int = 0
var waiting_for_next_wave: bool = false
var spawn_timer: float = 0.0
var spawn_queue: int = 0

func _process(delta: float) -> void:
    if waiting_for_next_wave:
        spawn_timer -= delta
        if spawn_timer <= 0.0:
            start_next_wave()
    elif spawn_queue > 0:
        spawn_timer -= delta
        if spawn_timer <= 0.0:
            _spawn_enemy()
            spawn_queue -= 1
            spawn_timer = 0.65

func start_next_wave() -> void:
    waiting_for_next_wave = false
    current_wave += 1
    spawn_queue = mini(3 + current_wave * 2, 18)
    remaining = spawn_queue
    wave_started.emit(current_wave, spawn_queue)
    enemies_remaining_changed.emit(remaining)
    spawn_timer = 0.1

func _spawn_enemy() -> void:
    if not is_instance_valid(target) or not is_instance_valid(world_parent):
        return
    var enemy = enemy_scene_script.new()
    enemy.name = "WaveEnemy_%d_%d" % [current_wave, remaining]
    var angle := randf() * TAU
    var radius := randf_range(22.0, 38.0)
    enemy.position = target.global_position + Vector3(cos(angle) * radius, 0.2, sin(angle) * radius)
    enemy.target = target
    enemy.max_health = 80 + current_wave * 12
    enemy.move_speed = minf(2.4 + current_wave * 0.08, 4.5)
    enemy.attack_damage = 8 + current_wave
    enemy.defeated.connect(_on_enemy_defeated.bind(enemy))
    world_parent.add_child(enemy)

func _on_enemy_defeated(defeated_enemy: Node) -> void:
    if is_instance_valid(target) and target.has_method("add_experience"):
        target.add_experience(defeated_enemy.experience_reward)
    remaining = maxi(0, remaining - 1)
    enemies_remaining_changed.emit(remaining)
    if remaining == 0 and spawn_queue == 0:
        wave_cleared.emit(current_wave)
        waiting_for_next_wave = true
        spawn_timer = 5.0
