extends Node3D
var player: PlayerController
var enemy: EnemyAI
var player_health_label: Label
var enemy_health_label: Label
var status_label: Label
var ammo_label: Label
var weapon_label: Label
var mobile_controls: MobileControls
var inventory_menu: InventoryMenu
var world_builder: WorldBuilder
var wave_manager: WaveManager
var level_label: Label
var wave_label: Label

func _ready() -> void:
    _create_environment()
    _create_world()
    _create_player()
    _create_enemy()
    _create_hud()
    _create_inventory_menu()
    _create_mobile_controls()
    _create_wave_manager()

func _process(_delta: float) -> void:
    if is_instance_valid(player) and is_instance_valid(enemy):
        var distance := player.global_position.distance_to(enemy.global_position)
        status_label.text = "ENEMY DISTANCE: %.1f m   |   LMB: FIRE" % distance

func _create_environment() -> void:
    var world_env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.42, 0.48, 0.62)
    environment.ambient_light_energy = 0.65
    world_env.environment = environment
    add_child(world_env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-52, -28, 0)
    sun.light_energy = 1.25
    add_child(sun)

func _create_arena() -> void:
    var floor_body := StaticBody3D.new()
    floor_body.name = "ArenaFloor"
    var floor_shape := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = Vector3(36, 1, 36)
    floor_shape.shape = box
    floor_shape.position.y = -0.5
    floor_body.add_child(floor_shape)
    var floor_mesh := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = box.size
    floor_mesh.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.12, 0.16, 0.19)
    floor_mesh.material_override = material
    floor_mesh.position.y = -0.5
    floor_body.add_child(floor_mesh)
    add_child(floor_body)

func _create_player() -> void:
    player = PlayerController.new()
    player.name = "Player"
    player.position = Vector3(0, 0.1, 5)
    player.health_changed.connect(_on_player_health_changed)
    player.progression.progression_changed.connect(_on_progression_changed)
    player.ammo_changed.connect(_on_ammo_changed)
    player.weapon_changed.connect(_on_weapon_changed)
    player.died.connect(_on_player_died)
    add_child(player)

func _create_enemy() -> void:
    enemy = EnemyAI.new()
    enemy.name = "Enemy"
    enemy.position = Vector3(0, 0.1, -4)
    enemy.target = player
    enemy.health_changed.connect(_on_enemy_health_changed)
    enemy.defeated.connect(_on_enemy_defeated)
    add_child(enemy)

func _create_hud() -> void:
    var canvas := CanvasLayer.new()
    add_child(canvas)
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 18)
    panel.custom_minimum_size = Vector2(300, 150)
    canvas.add_child(panel)
    var layout := VBoxContainer.new()
    panel.add_child(layout)
    player_health_label = Label.new()
    player_health_label.text = "PLAYER HP: 100 / 100"
    layout.add_child(player_health_label)
    enemy_health_label = Label.new()
    enemy_health_label.text = "ENEMY HP: 100 / 100"
    layout.add_child(enemy_health_label)
    weapon_label = Label.new()
    weapon_label.text = "WEAPON: SERVICE PISTOL"
    layout.add_child(weapon_label)
    ammo_label = Label.new()
    ammo_label.text = "AMMO: 12 / 72"
    layout.add_child(ammo_label)
    status_label = Label.new()
    status_label.text = "WASD: MOVE | SHIFT: SPRINT | SPACE: JUMP"
    layout.add_child(status_label)
    level_label = Label.new()
    level_label.text = "LEVEL: 1  |  XP: 0 / 100"
    layout.add_child(level_label)
    wave_label = Label.new()
    wave_label.text = "WAVE: 0"
    layout.add_child(wave_label)
    var help := Label.new()
    help.text = "LMB: FIRE | R: RELOAD | Q / E: SWITCH WEAPON | ESC: RELEASE MOUSE"
    help.position = Vector2(18, 178)
    canvas.add_child(help)

func _on_player_health_changed(current: int, maximum: int) -> void:
    player_health_label.text = "PLAYER HP: %d / %d" % [current, maximum]
func _on_enemy_health_changed(current: int, maximum: int) -> void:
    enemy_health_label.text = "ENEMY HP: %d / %d" % [current, maximum]
func _on_ammo_changed(current: int, reserve: int) -> void:
    ammo_label.text = "AMMO: %d / %d" % [current, reserve]
func _on_weapon_changed(weapon_name: String) -> void:
    weapon_label.text = "WEAPON: " + weapon_name
func _on_player_died() -> void:
    status_label.text = "YOU WERE DEFEATED — RESTART THE GAME"
func _on_enemy_defeated() -> void:
    enemy_health_label.text = "ENEMY DEFEATED!"
    player.add_experience(25)
    status_label.text = "TARGET ELIMINATED! +25 XP"

func _create_mobile_controls() -> void:
    mobile_controls = MobileControls.new()
    mobile_controls.name = "MobileControls"
    mobile_controls.player = player
    add_child(mobile_controls)

func _create_inventory_menu() -> void:
    inventory_menu = InventoryMenu.new()
    inventory_menu.name = "InventoryMenu"
    inventory_menu.inventory = player.inventory
    player.inventory_toggle_requested.connect(inventory_menu.toggle)
    add_child(inventory_menu)

func _create_world() -> void:
    world_builder = WorldBuilder.new()
    world_builder.name = "ProceduralWorld"
    add_child(world_builder)

func _create_wave_manager() -> void:
    wave_manager = WaveManager.new()
    wave_manager.name = "WaveManager"
    wave_manager.target = player
    wave_manager.world_parent = self
    wave_manager.wave_started.connect(_on_wave_started)
    wave_manager.wave_cleared.connect(_on_wave_cleared)
    add_child(wave_manager)
    wave_manager.start_next_wave()

func _on_progression_changed(level: int, xp: int, next_xp: int) -> void:
    level_label.text = "LEVEL: %d  |  XP: %d / %d" % [level, xp, next_xp]

func _on_wave_started(wave_number: int, enemy_count: int) -> void:
    wave_label.text = "WAVE: %d  |  ENEMIES: %d" % [wave_number, enemy_count]

func _on_wave_cleared(wave_number: int) -> void:
    wave_label.text = "WAVE %d CLEARED — NEXT IN 5s" % wave_number
