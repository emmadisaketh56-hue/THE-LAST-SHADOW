extends CharacterBody3D
class_name PlayerController

signal health_changed(current: int, maximum: int)
signal died

@export var walk_speed: float = 5.0
@export var sprint_speed: float = 8.5
@export var jump_velocity: float = 5.5
@export var max_health: int = 100
@export var weapon_damage: int = 25
@export var attack_range: float = 3.0
@export var attack_cooldown: float = 0.45

var health: int
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var attack_timer: float = 0.0
var camera_pivot: Node3D
var camera: Camera3D
var body_mesh: MeshInstance3D

func _ready() -> void:
    health = max_health
    _build_character()
    health_changed.emit(health, max_health)
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * 0.003)
        camera_pivot.rotate_x(-event.relative.y * 0.003)
        camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, -0.8, 0.45)
    if event.is_action_pressed("ui_cancel"):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    if event.is_action_pressed("attack"):
        perform_attack()

func _physics_process(delta: float) -> void:
    attack_timer = maxf(0.0, attack_timer - delta)
    if not is_on_floor():
        velocity.y -= gravity * delta
    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = jump_velocity

    var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
    var direction := (global_transform.basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
    var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
    if direction:
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
    else:
        velocity.x = move_toward(velocity.x, 0.0, speed)
        velocity.z = move_toward(velocity.z, 0.0, speed)
    move_and_slide()

func _build_character() -> void:
    var collider := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    collider.shape = capsule
    collider.position.y = 0.9
    add_child(collider)

    body_mesh = MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.42
    mesh.height = 1.8
    body_mesh.mesh = mesh
    body_mesh.position.y = 0.9
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.12, 0.42, 0.82)
    body_mesh.material_override = material
    add_child(body_mesh)

    camera_pivot = Node3D.new()
    camera_pivot.position.y = 1.55
    add_child(camera_pivot)
    camera = Camera3D.new()
    camera.position = Vector3(0.0, 1.0, 4.5)
    camera.rotation.x = deg_to_rad(-12.0)
    camera.current = true
    camera_pivot.add_child(camera)

func perform_attack() -> void:
    if attack_timer > 0.0:
        return
    attack_timer = attack_cooldown
    var origin := camera.global_position
    var end := origin + (-camera.global_transform.basis.z * attack_range)
    var query := PhysicsRayQueryParameters3D.create(origin, end)
    query.exclude = [get_rid()]
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if not hit.is_empty():
        var target = hit.collider
        if target.has_method("take_damage"):
            target.take_damage(weapon_damage)

func take_damage(amount: int) -> void:
    health = maxi(0, health - maxi(0, amount))
    health_changed.emit(health, max_health)
    if health <= 0:
        died.emit()
        queue_free()
