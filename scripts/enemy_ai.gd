extends CharacterBody3D
class_name EnemyAI

signal health_changed(current: int, maximum: int)
signal defeated

enum State { IDLE, CHASE, ATTACK, DEAD }
@export var max_health: int = 100
@export var move_speed: float = 2.4
@export var detection_range: float = 32.0
@export var attack_range: float = 1.8
@export var attack_damage: int = 10
@export var attack_interval: float = 1.35
@export var experience_reward: int = 25

var health: int
var target: Node3D
var attack_timer: float = 0.0
var attack_windup: float = 0.0
var state: State = State.IDLE
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var mesh_instance: MeshInstance3D

func _ready() -> void:
    health = max_health
    _build_enemy()
    health_changed.emit(health, max_health)

func _physics_process(delta: float) -> void:
    attack_timer = maxf(0.0, attack_timer - delta)
    if state == State.DEAD:
        return
    if not is_instance_valid(target):
        state = State.IDLE
        _stop_horizontal()
        _apply_gravity(delta)
        move_and_slide()
        return

    var offset := target.global_position - global_position
    offset.y = 0.0
    var distance := offset.length()
    if distance > detection_range:
        state = State.IDLE
        _stop_horizontal()
    elif distance > attack_range:
        state = State.CHASE
        var direction := offset.normalized()
        velocity.x = direction.x * move_speed
        velocity.z = direction.z * move_speed
        look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z), Vector3.UP)
    else:
        state = State.ATTACK
        _stop_horizontal()
        look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z), Vector3.UP)
        if attack_timer <= 0.0 and attack_windup <= 0.0:
            attack_windup = 0.28
        if attack_windup > 0.0:
            attack_windup -= delta
            if attack_windup <= 0.0 and is_instance_valid(target) and target.has_method("take_damage"):
                target.take_damage(attack_damage)
                attack_timer = attack_interval

    _apply_gravity(delta)
    move_and_slide()

func _stop_horizontal() -> void:
    velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0)
    velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0)

func _apply_gravity(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta

func _build_enemy() -> void:
    var collider := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.48
    capsule.height = 1.9
    collider.shape = capsule
    collider.position.y = 0.95
    add_child(collider)
    mesh_instance = MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.48
    mesh.height = 1.9
    mesh_instance.mesh = mesh
    mesh_instance.position.y = 0.95
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.72, 0.12, 0.16)
    mesh_instance.material_override = material
    add_child(mesh_instance)

func take_damage(amount: int) -> void:
    if state == State.DEAD:
        return
    health = maxi(0, health - maxi(0, amount))
    health_changed.emit(health, max_health)
    if health <= 0:
        state = State.DEAD
        defeated.emit()
        queue_free()
