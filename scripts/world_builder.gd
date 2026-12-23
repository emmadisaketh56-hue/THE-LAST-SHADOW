extends Node3D
class_name WorldBuilder

@export var world_size: float = 180.0
@export var obstacle_count: int = 42
var rng := RandomNumberGenerator.new()

func _ready() -> void:
    rng.randomize()
    build_world()

func build_world() -> void:
    _build_ground()
    _build_boundary()
    _build_cover_and_landmarks()

func _material(color: Color, roughness: float = 0.9) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    return material

func _build_ground() -> void:
    var ground := StaticBody3D.new()
    ground.name = "WorldGround"
    var shape := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = Vector3(world_size, 1.0, world_size)
    shape.shape = box
    shape.position.y = -0.5
    ground.add_child(shape)
    var visual := MeshInstance3D.new()
    var mesh := PlaneMesh.new()
    mesh.size = Vector2(world_size, world_size)
    visual.mesh = mesh
    visual.material_override = _material(Color(0.16, 0.21, 0.17))
    ground.add_child(visual)
    add_child(ground)

func _build_boundary() -> void:
    for i in range(4):
        var wall := StaticBody3D.new()
        var collision := CollisionShape3D.new()
        var box := BoxShape3D.new()
        box.size = Vector3(world_size, 8.0, 2.0) if i < 2 else Vector3(2.0, 8.0, world_size)
        collision.shape = box
        var visual := MeshInstance3D.new()
        var mesh := BoxMesh.new()
        mesh.size = box.size
        visual.mesh = mesh
        visual.material_override = _material(Color(0.12, 0.15, 0.17))
        if i == 0:
            wall.position = Vector3(0, 4, -world_size * 0.5)
        elif i == 1:
            wall.position = Vector3(0, 4, world_size * 0.5)
        elif i == 2:
            wall.position = Vector3(-world_size * 0.5, 4, 0)
        else:
            wall.position = Vector3(world_size * 0.5, 4, 0)
        wall.add_child(collision)
        wall.add_child(visual)
        add_child(wall)

func _build_cover_and_landmarks() -> void:
    _make_building(Vector3(-24, 0, -20), Vector3(18, 8, 14))
    _make_building(Vector3(26, 0, 24), Vector3(20, 10, 16))
    _make_building(Vector3(0, 0, -48), Vector3(28, 6, 10))
    for i in range(obstacle_count):
        var x := rng.randf_range(-world_size * 0.43, world_size * 0.43)
        var z := rng.randf_range(-world_size * 0.43, world_size * 0.43)
        if Vector2(x, z).length() < 15.0:
            continue
        if rng.randf() < 0.58:
            _make_tree(Vector3(x, 0, z), rng.randf_range(0.8, 1.6))
        else:
            _make_rock(Vector3(x, 0, z), rng.randf_range(1.0, 2.4))

func _make_building(pos: Vector3, dimensions: Vector3) -> void:
    var body := StaticBody3D.new()
    body.position = pos + Vector3(0, dimensions.y * 0.5, 0)
    var collision := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = dimensions
    collision.shape = box
    body.add_child(collision)
    var visual := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = dimensions
    visual.mesh = mesh
    visual.material_override = _material(Color(0.22, 0.25, 0.27))
    body.add_child(visual)
    add_child(body)

func _make_tree(pos: Vector3, scale_factor: float) -> void:
    var trunk := StaticBody3D.new()
    trunk.position = pos
    var collision := CollisionShape3D.new()
    var cylinder := CylinderShape3D.new()
    cylinder.radius = 0.38 * scale_factor
    cylinder.height = 3.2 * scale_factor
    collision.shape = cylinder
    collision.position.y = cylinder.height * 0.5
    trunk.add_child(collision)
    var trunk_mesh := MeshInstance3D.new()
    var trunk_shape := CylinderMesh.new()
    trunk_shape.top_radius = 0.25 * scale_factor
    trunk_shape.bottom_radius = 0.42 * scale_factor
    trunk_shape.height = cylinder.height
    trunk_mesh.mesh = trunk_shape
    trunk_mesh.position.y = cylinder.height * 0.5
    trunk_mesh.material_override = _material(Color(0.23, 0.15, 0.09))
    trunk.add_child(trunk_mesh)
    var crown := MeshInstance3D.new()
    var crown_shape := SphereMesh.new()
    crown_shape.radius = 1.35 * scale_factor
    crown_shape.height = 2.5 * scale_factor
    crown.mesh = crown_shape
    crown.position.y = cylinder.height + 0.65 * scale_factor
    crown.material_override = _material(Color(0.10, 0.23, 0.13))
    trunk.add_child(crown)
    add_child(trunk)

func _make_rock(pos: Vector3, size: float) -> void:
    var rock := StaticBody3D.new()
    rock.position = pos + Vector3(0, size * 0.35, 0)
    var collision := CollisionShape3D.new()
    var shape := SphereShape3D.new()
    shape.radius = size * 0.65
    collision.shape = shape
    rock.add_child(collision)
    var visual := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = size * 0.65
    mesh.height = size
    visual.mesh = mesh
    visual.material_override = _material(Color(0.27, 0.29, 0.28))
    rock.add_child(visual)
    add_child(rock)
