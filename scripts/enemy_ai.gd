extends CharacterBody3D
class_name EnemyAI

signal health_changed(current: int, maximum: int)
signal defeated

@export var max_health: int = 100
@export var move_speed: float = 2.4
@export var detection_range: float = 14.0
@export var attack_range: float = 1.6
@export var attack_damage: int = 10
@export var attack_interval: float = 1.2

var health: int
var target: Node3D
var attack_timer: float = 0.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
    health = max_health
    _build_enemy()
    health_changed.emit(health, max_health)

func _physics_process(delta: float) -> void:
    attack_timer = maxf(0.0, attack_timer - delta)
    if not is_instance_valid(target):
        velocity.x = move_toward(velocity.x, 0.0, move_speed)
        velocity.z = move_toward(velocity.z, 0.0, move_speed)
        _apply_gravity(delta)
        move_and_slide()
        return

    var offset := target.global_position - global_position
    offset.y = 0.0
    var distance := offset.length()
    if distance <= detection_range and distance > attack_range:
        var direction := offset.normalized()
        velocity.x = direction.x * move_speed
        velocity.z = direction.z * move_speed
        look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z), Vector3.UP)
    elif distance <= attack_range:
        velocity.x = 0.0
        velocity.z = 0.0
        if attack_timer <= 0.0 and target.has_method("take_damage"):
            target.take_damage(attack_damage)
            attack_timer = attack_interval
    else:
        velocity.x = move_toward(velocity.x, 0.0, move_speed)
        velocity.z = move_toward(velocity.z, 0.0, move_speed)

    _apply_gravity(delta)
    move_and_slide()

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

    var mesh_instance := MeshInstance3D.new()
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
    health = maxi(0, health - maxi(0, amount))
    health_changed.emit(health, max_health)
    if health <= 0:
        defeated.emit()
        queue_free()
