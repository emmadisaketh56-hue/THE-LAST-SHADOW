extends Node3D
class_name WeaponVisual

var weapon_id: String = "pistol"
var weapon_root: Node3D
var muzzle_flash: MeshInstance3D
var muzzle_light: OmniLight3D
var base_position: Vector3 = Vector3(0.42, -0.34, -0.78)

func _ready() -> void:
    position = base_position
    _build_weapon()

func set_weapon(id: String) -> void:
    weapon_id = id
    _build_weapon()

func _part(parent: Node3D, part_name: String, size: Vector3, local_position: Vector3, color: Color) -> MeshInstance3D:
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.name = part_name
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    mesh_instance.position = local_position
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.metallic = 0.55
    material.roughness = 0.38
    mesh_instance.material_override = material
    parent.add_child(mesh_instance)
    return mesh_instance

func _build_weapon() -> void:
    if is_instance_valid(weapon_root):
        weapon_root.queue_free()
    weapon_root = Node3D.new()
    weapon_root.name = "WeaponModel"
    add_child(weapon_root)
    var dark := Color(0.055, 0.07, 0.085)
    var metal := Color(0.22, 0.27, 0.3)
    var accent := Color(0.12, 0.32, 0.28)

    if weapon_id == "rifle":
        _part(weapon_root, "Receiver", Vector3(0.16, 0.16, 0.62), Vector3(0, 0, 0), dark)
        _part(weapon_root, "Barrel", Vector3(0.055, 0.055, 0.48), Vector3(0, 0.025, -0.48), metal)
        _part(weapon_root, "Handguard", Vector3(0.13, 0.12, 0.34), Vector3(0, 0.015, -0.34), accent)
        _part(weapon_root, "Stock", Vector3(0.12, 0.14, 0.3), Vector3(0, 0.02, 0.42), dark)
        _part(weapon_root, "Grip", Vector3(0.09, 0.22, 0.12), Vector3(0, -0.17, 0.13), dark)
        _part(weapon_root, "Sight", Vector3(0.06, 0.08, 0.12), Vector3(0, 0.12, -0.04), metal)
    elif weapon_id == "shotgun":
        _part(weapon_root, "Receiver", Vector3(0.18, 0.17, 0.38), Vector3(0, 0, 0.08), dark)
        _part(weapon_root, "BarrelLeft", Vector3(0.045, 0.045, 0.72), Vector3(-0.045, 0.025, -0.48), metal)
        _part(weapon_root, "BarrelRight", Vector3(0.045, 0.045, 0.72), Vector3(0.045, 0.025, -0.48), metal)
        _part(weapon_root, "Pump", Vector3(0.17, 0.12, 0.26), Vector3(0, -0.015, -0.32), accent)
        _part(weapon_root, "Stock", Vector3(0.13, 0.14, 0.36), Vector3(0, 0.015, 0.4), dark)
        _part(weapon_root, "Grip", Vector3(0.1, 0.22, 0.13), Vector3(0, -0.17, 0.18), dark)
    else:
        _part(weapon_root, "Slide", Vector3(0.14, 0.14, 0.42), Vector3(0, 0.04, -0.05), metal)
        _part(weapon_root, "Frame", Vector3(0.13, 0.11, 0.32), Vector3(0, -0.035, 0.06), dark)
        _part(weapon_root, "Barrel", Vector3(0.055, 0.055, 0.25), Vector3(0, 0.04, -0.34), dark)
        _part(weapon_root, "Grip", Vector3(0.11, 0.25, 0.15), Vector3(0, -0.19, 0.19), accent)

    muzzle_flash = MeshInstance3D.new()
    var flash_mesh := SphereMesh.new()
    flash_mesh.radius = 0.075
    flash_mesh.height = 0.15
    muzzle_flash.mesh = flash_mesh
    muzzle_flash.position = Vector3(0, 0.03, -0.88 if weapon_id != "pistol" else -0.48)
    var flash_material := StandardMaterial3D.new()
    flash_material.albedo_color = Color(1.0, 0.65, 0.16)
    flash_material.emission_enabled = true
    flash_material.emission = Color(1.0, 0.35, 0.06)
    flash_material.emission_energy_multiplier = 4.0
    muzzle_flash.material_override = flash_material
    muzzle_flash.visible = false
    weapon_root.add_child(muzzle_flash)

    muzzle_light = OmniLight3D.new()
    muzzle_light.light_color = Color(1.0, 0.55, 0.18)
    muzzle_light.omni_range = 3.5
    muzzle_light.light_energy = 0.0
    muzzle_light.position = muzzle_flash.position
    weapon_root.add_child(muzzle_light)

func play_fire_animation() -> void:
    if not is_instance_valid(weapon_root):
        return
    var tween := create_tween()
    tween.tween_property(self, "position", base_position + Vector3(0, 0.015, 0.13), 0.045)
    tween.tween_property(self, "position", base_position, 0.11)
    muzzle_flash.visible = true
    muzzle_light.light_energy = 2.5
    var flash_tween := create_tween()
    flash_tween.tween_property(muzzle_light, "light_energy", 0.0, 0.09)
    flash_tween.tween_callback(func(): muzzle_flash.visible = false)

func play_reload_animation() -> void:
    var tween := create_tween()
    tween.tween_property(self, "rotation_degrees:x", -18.0, 0.18)
    tween.tween_property(self, "rotation_degrees:x", 0.0, 0.24)
