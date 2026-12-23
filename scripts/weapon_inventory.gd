extends Node
class_name WeaponInventory

signal weapon_changed(weapon_name: String)
signal ammo_changed(current: int, reserve: int)
signal inventory_changed(items: Array)

var weapons: Array[Dictionary] = [
    {"id":"pistol","name":"SERVICE PISTOL","damage":28,"range":55.0,"fire_delay":0.28,"mag_size":12,"ammo":12,"reserve":72},
    {"id":"rifle","name":"ASSAULT RIFLE","damage":18,"range":85.0,"fire_delay":0.095,"mag_size":30,"ammo":30,"reserve":150},
    {"id":"shotgun","name":"COMBAT SHOTGUN","damage":12,"range":24.0,"fire_delay":0.8,"mag_size":6,"ammo":6,"reserve":36}
]
var selected_index: int = 0
var reloading: bool = false

func _ready() -> void:
    _emit_state()

func current_weapon() -> Dictionary:
    return weapons[selected_index]

func current_name() -> String:
    return str(current_weapon()["name"])

func current_ammo() -> int:
    return int(current_weapon()["ammo"])

func reserve_ammo() -> int:
    return int(current_weapon()["reserve"])

func can_fire() -> bool:
    return not reloading and current_ammo() > 0

func consume_round() -> bool:
    if not can_fire():
        return false
    weapons[selected_index]["ammo"] = current_ammo() - 1
    _emit_state()
    return true

func reload_weapon() -> void:
    if reloading:
        return
    var weapon: Dictionary = current_weapon()
    var needed := int(weapon["mag_size"]) - int(weapon["ammo"])
    var available := int(weapon["reserve"])
    if needed <= 0 or available <= 0:
        return
    reloading = true
    var moved := mini(needed, available)
    weapons[selected_index]["ammo"] = int(weapon["ammo"]) + moved
    weapons[selected_index]["reserve"] = available - moved
    reloading = false
    _emit_state()

func switch_weapon(direction: int) -> void:
    if weapons.is_empty():
        return
    selected_index = posmod(selected_index + direction, weapons.size())
    reloading = false
    _emit_state()

func _emit_state() -> void:
    var weapon: Dictionary = current_weapon()
    weapon_changed.emit(str(weapon["name"]))
    ammo_changed.emit(int(weapon["ammo"]), int(weapon["reserve"]))
    inventory_changed.emit(weapons.duplicate(true))

func select_weapon(index: int) -> void:
    if index < 0 or index >= weapons.size():
        return
    selected_index = index
    reloading = false
    _emit_state()
