extends CanvasLayer
class_name MobileControls

var player: PlayerController
var joystick: Control
var look_pad: Control
var active_look_finger: int = -1
var last_look_position: Vector2
var joystick_finger: int = -1
var joystick_vector: Vector2 = Vector2.ZERO

func _ready() -> void:
    if not OS.has_feature("mobile") and not DisplayServer.is_touchscreen_available():
        queue_free()
        return
    _build_controls()

func _build_controls() -> void:
    # Right-half touch area handles camera look; buttons are drawn above it.
    look_pad = Control.new()
    look_pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    look_pad.mouse_filter = Control.MOUSE_FILTER_STOP
    look_pad.gui_input.connect(_on_look_input)
    add_child(look_pad)

    joystick = Control.new()
    joystick.anchor_left = 0.0
    joystick.anchor_right = 0.0
    joystick.anchor_top = 1.0
    joystick.anchor_bottom = 1.0
    joystick.offset_left = 42.0
    joystick.offset_right = 212.0
    joystick.offset_top = -205.0
    joystick.offset_bottom = -35.0
    joystick.custom_minimum_size = Vector2(170, 170)
    joystick.mouse_filter = Control.MOUSE_FILTER_STOP
    joystick.draw.connect(_draw_joystick)
    joystick.gui_input.connect(_on_joystick_input)
    add_child(joystick)

    _add_action_button("JUMP", "jump", Vector2(-205, -190), false)
    _add_action_button("SPRINT", "sprint", Vector2(-105, -95), true)
    _add_action_button("FIRE", "fire", Vector2(-95, -205), false)
    _add_action_button("RELOAD", "reload", Vector2(-205, -285), false)
    _add_action_button("SWAP", "next_weapon", Vector2(-105, -375), false)
    _add_action_button("INV", "inventory_toggle", Vector2(-205, -375), false)

func _add_action_button(caption: String, action_name: String, offset: Vector2, hold: bool) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(92, 72)
    button.anchor_left = 1.0
    button.anchor_right = 1.0
    button.anchor_top = 1.0
    button.anchor_bottom = 1.0
    button.offset_left = offset.x
    button.offset_right = offset.x + 92
    button.offset_top = offset.y
    button.offset_bottom = offset.y + 72
    button.add_theme_font_size_override("font_size", 16)
    button.modulate = Color(0.85, 0.92, 1.0, 0.88)
    button.button_down.connect(func(): _press_action(action_name))
    button.button_up.connect(func(): _release_action(action_name))
    add_child(button)

func _press_action(action_name: String) -> void:
    if action_name == "fire":
        if is_instance_valid(player):
            player.fire_weapon()
    elif action_name == "reload":
        if is_instance_valid(player):
            player.reload_weapon()
    elif action_name == "next_weapon":
        if is_instance_valid(player) and is_instance_valid(player.inventory):
            player.inventory.switch_weapon(1)
    else:
        Input.action_press(action_name)

func _release_action(action_name: String) -> void:
    if action_name not in ["fire", "reload", "next_weapon"]:
        Input.action_release(action_name)

func _on_joystick_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and joystick_finger == -1:
            joystick_finger = event.index
            _update_joystick(event.position)
        elif not event.pressed and event.index == joystick_finger:
            joystick_finger = -1
            joystick_vector = Vector2.ZERO
            _apply_joystick()
    elif event is InputEventScreenDrag and event.index == joystick_finger:
        _update_joystick(event.position)
    elif event is InputEventMouseButton:
        if event.pressed:
            joystick_finger = 0
            _update_joystick(event.position)
        else:
            joystick_finger = -1
            joystick_vector = Vector2.ZERO
            _apply_joystick()
    elif event is InputEventMouseMotion and joystick_finger == 0:
        _update_joystick(event.position)

func _update_joystick(screen_position: Vector2) -> void:
    var local := screen_position - joystick.global_position
    var center := joystick.size * 0.5
    joystick_vector = (local - center).limit_length(65.0) / 65.0
    _apply_joystick()
    joystick.queue_redraw()

func _apply_joystick() -> void:
    _set_axis("move_left", "move_right", joystick_vector.x)
    _set_axis("move_forward", "move_backward", joystick_vector.y)

func _set_axis(negative_action: String, positive_action: String, value: float) -> void:
    if value < -0.15:
        Input.action_press(negative_action, -value)
    else:
        Input.action_release(negative_action)
    if value > 0.15:
        Input.action_press(positive_action, value)
    else:
        Input.action_release(positive_action)

func _draw_joystick() -> void:
    var center := joystick.size * 0.5
    joystick.draw_circle(center, 78.0, Color(0.08, 0.12, 0.18, 0.48))
    joystick.draw_arc(center, 78.0, 0.0, TAU, 48, Color(0.65, 0.78, 0.95, 0.8), 3.0)
    joystick.draw_circle(center + joystick_vector * 55.0, 29.0, Color(0.55, 0.72, 0.95, 0.8))

func _on_look_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.position.x >= get_viewport().get_visible_rect().size.x * 0.48:
            if event.pressed:
                active_look_finger = event.index
                last_look_position = event.position
            elif event.index == active_look_finger:
                active_look_finger = -1
    elif event is InputEventScreenDrag and event.index == active_look_finger:
        _rotate_camera(event.position - last_look_position)
        last_look_position = event.position

func _rotate_camera(delta: Vector2) -> void:
    if not is_instance_valid(player):
        return
    player.rotate_y(-delta.x * 0.006)
    player.camera_pivot.rotate_x(-delta.y * 0.006)
    player.camera_pivot.rotation.x = clamp(player.camera_pivot.rotation.x, -0.8, 0.45)

func _exit_tree() -> void:
    for action_name in ["move_left", "move_right", "move_forward", "move_backward", "jump", "sprint"]:
        Input.action_release(action_name)
