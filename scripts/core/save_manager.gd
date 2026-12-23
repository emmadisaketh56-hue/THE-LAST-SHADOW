extends Node
## Versioned local save service. Add as the SaveManager autoload.
## All paths remain inside Godot's per-user application data directory.

signal save_completed(path: String)
signal load_completed(data: Dictionary)
signal save_failed(reason: String)
signal load_failed(reason: String)

const SAVE_PATH := "user://the_last_shadow_save.json"
const TEMP_PATH := "user://the_last_shadow_save.tmp"
const BACKUP_PATH := "user://the_last_shadow_save.bak"
const CURRENT_SCHEMA_VERSION := 1

func save_game(data: Dictionary) -> bool:
	var payload := {
		"schema_version": CURRENT_SCHEMA_VERSION,
		"saved_at_unix": int(Time.get_unix_time_from_system()),
		"data": data
	}
	var file := FileAccess.open(TEMP_PATH, FileAccess.WRITE)
	if file == null:
		var reason := "Could not open temporary save file (error %d)." % FileAccess.get_open_error()
		save_failed.emit(reason)
		return false

	file.store_string(JSON.stringify(payload, "\t"))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		var reason := "Writing the temporary save failed (error %d)." % write_error
		save_failed.emit(reason)
		return false

	var target_absolute := ProjectSettings.globalize_path(SAVE_PATH)
	var temp_absolute := ProjectSettings.globalize_path(TEMP_PATH)
	var backup_absolute := ProjectSettings.globalize_path(BACKUP_PATH)
	var had_previous_save := FileAccess.file_exists(SAVE_PATH)

	if had_previous_save:
		if FileAccess.file_exists(BACKUP_PATH):
			DirAccess.remove_absolute(backup_absolute)
		var backup_error := DirAccess.rename_absolute(target_absolute, backup_absolute)
		if backup_error != OK:
			var reason := "Could not preserve the previous save (error %d)." % backup_error
			save_failed.emit(reason)
			return false

	var rename_error := DirAccess.rename_absolute(temp_absolute, target_absolute)
	if rename_error != OK:
		if had_previous_save:
			DirAccess.rename_absolute(backup_absolute, target_absolute)
		var reason := "Could not finalize the save file (error %d)." % rename_error
		save_failed.emit(reason)
		return false

	if FileAccess.file_exists(BACKUP_PATH):
		DirAccess.remove_absolute(backup_absolute)
	save_completed.emit(SAVE_PATH)
	return true

func load_game() -> Dictionary:
	var parsed := _read_save_file(SAVE_PATH)
	if parsed.is_empty() and FileAccess.file_exists(BACKUP_PATH):
		parsed = _read_save_file(BACKUP_PATH)
	if parsed.is_empty():
		var reason := "No valid save file was found."
		load_failed.emit(reason)
		return {}

	var version := int(parsed.get("schema_version", -1))
	if version != CURRENT_SCHEMA_VERSION:
		var reason := "Unsupported save schema version: %d." % version
		load_failed.emit(reason)
		return {}

	var data: Variant = parsed.get("data", {})
	if typeof(data) != TYPE_DICTIONARY:
		var reason := "Save data is not a Dictionary."
		load_failed.emit(reason)
		return {}

	load_completed.emit(data)
	return data

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(BACKUP_PATH)

func delete_save() -> bool:
	var success := true
	for path in [SAVE_PATH, TEMP_PATH, BACKUP_PATH]:
		if FileAccess.file_exists(path):
			var error := DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
			if error != OK:
				success = false
	if not success:
		save_failed.emit("One or more save files could not be deleted.")
	return success

func _read_save_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return {}
	return json.data
