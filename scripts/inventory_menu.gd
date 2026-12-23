extends CanvasLayer
class_name InventoryMenu

var inventory: WeaponInventory
var panel: PanelContainer
var list: VBoxContainer
var title_label: Label
var ammo_label: Label
var open: bool = false

func _ready() -> void:
    _build_ui()
    visible = true
    panel.visible = false
    if is_instance_valid(inventory):
        inventory.inventory_changed.connect(_refresh)
        inventory.ammo_changed.connect(_on_ammo_changed)
        _refresh(inventory.weapons)

func _build_ui() -> void:
    panel = PanelContainer.new()
    panel.anchor_left = 0.5
    panel.anchor_right = 0.5
    panel.anchor_top = 0.5
    panel.anchor_bottom = 0.5
    panel.offset_left = -190
    panel.offset_right = 190
    panel.offset_top = -190
    panel.offset_bottom = 190
    add_child(panel)
    var layout := VBoxContainer.new()
    panel.add_child(layout)
    title_label = Label.new()
    title_label.text = "FIELD ARMORY"
    title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    layout.add_child(title_label)
    var hint := Label.new()
    hint.text = "SELECT YOUR LOADOUT  |  TAB / BACK TO CLOSE"
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    layout.add_child(hint)
    list = VBoxContainer.new()
    layout.add_child(list)
    ammo_label = Label.new()
    layout.add_child(ammo_label)
    var close_button := Button.new()
    close_button.text = "CLOSE"
    close_button.pressed.connect(toggle)
    layout.add_child(close_button)

func toggle() -> void:
    open = not open
    panel.visible = open
    if open:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _refresh(items: Array) -> void:
    if not is_instance_valid(list):
        return
    for child in list.get_children():
        child.queue_free()
    for index in range(items.size()):
        var item: Dictionary = items[index]
        var button := Button.new()
        button.text = "%d  %s     %d / %d" % [index + 1, str(item["name"]), int(item["ammo"]), int(item["reserve"])]
        button.pressed.connect(_select.bind(index))
        list.add_child(button)

func _select(index: int) -> void:
    if is_instance_valid(inventory):
        inventory.select_weapon(index)
        toggle()

func _on_ammo_changed(current: int, reserve: int) -> void:
    ammo_label.text = "CURRENT AMMO: %d  |  RESERVE: %d" % [current, reserve]
