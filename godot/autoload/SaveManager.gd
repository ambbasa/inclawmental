extends Node

## Atomic JSON SaveManager for Inclawmental.
## Preserves settings (reduce_flashing, audio) and full incremental progression state.

const SAVE_PATH := "user://inclawmental_save.json"
const SCHEMA_VERSION := 1

var meta: Dictionary = {
	"schema_version": SCHEMA_VERSION,
	"reduce_flashing": false,
	"sfx_volume": 0.85,
	"bgm_volume": 0.55,
	"total_grabs": 0,
	"total_captures": 0,
	"lifetime_coins": 0.0,
}


func _ready() -> void:
	load_settings_only()


func get_reduce_flashing() -> bool:
	return bool(meta.get("reduce_flashing", false))


func get_screen_shake_scale() -> float:
	return 0.45 if get_reduce_flashing() else 1.0


func set_reduce_flashing(val: bool) -> void:
	meta["reduce_flashing"] = val
	EventBus.settings_changed.emit()
	save_meta()


func set_bgm_volume(val: float) -> void:
	var v: float = clampf(val, 0.0, 1.0)
	meta["bgm_volume_scale"] = v
	meta["bgm_volume"] = v
	if AudioManager != null:
		AudioManager.apply_volume_settings()
	EventBus.settings_changed.emit()
	save_meta()


func set_sfx_volume(val: float) -> void:
	var v: float = clampf(val, 0.0, 1.0)
	meta["sfx_volume_scale"] = v
	meta["sfx_volume"] = v
	if AudioManager != null:
		AudioManager.apply_volume_settings()
	EventBus.settings_changed.emit()
	save_meta()


func save_meta() -> bool:
	if IncrementalState != null:
		return save_game(IncrementalState.to_dict())
	return save_game({})


func save_game(state_dict: Dictionary) -> bool:
	var payload: Dictionary = {
		"schema_version": SCHEMA_VERSION,
		"meta": meta.duplicate(true),
		"state": state_dict.duplicate(true),
	}
	var json_str: String = JSON.stringify(payload, "\t")
	var tmp_path: String = SAVE_PATH + ".tmp"
	var f: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(json_str)
	f.flush()
	f.close()
	var abs_tmp: String = ProjectSettings.globalize_path(tmp_path)
	var abs_dst: String = ProjectSettings.globalize_path(SAVE_PATH)
	var err: Error = DirAccess.rename_absolute(abs_tmp, abs_dst)
	if err != OK:
		var f2: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		if f2 == null:
			return false
		f2.store_string(json_str)
		f2.close()
	return true


func load_game_dict() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return {}
	var txt: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(txt)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	var d: Dictionary = parsed
	if d.has("meta") and typeof(d["meta"]) == TYPE_DICTIONARY:
		var loaded_meta: Dictionary = d["meta"]
		for k in loaded_meta.keys():
			meta[k] = loaded_meta[k]
	if d.has("state") and typeof(d["state"]) == TYPE_DICTIONARY:
		return d["state"]
	return {}


func load_settings_only() -> void:
	load_game_dict()


func _compute_code_checksum(s: String) -> String:
	return "%08x" % (s.hash() & 0xffffffff)


func export_save_code(state_dict: Dictionary) -> String:
	var payload: Dictionary = {
		"schema_version": SCHEMA_VERSION,
		"meta": meta.duplicate(true),
		"state": state_dict.duplicate(true),
	}
	var json_str: String = JSON.stringify(payload)
	var chk: String = _compute_code_checksum(json_str)
	var b64: String = Marshalls.utf8_to_base64(json_str)
	return "INCLAW1:%s:%s" % [chk, b64]


func import_save_code(raw_code: String) -> Dictionary:
	var code: String = raw_code.strip_edges()
	if code.is_empty():
		return {"ok": false, "error": "세이브 코드가 비어 있습니다."}
	var parts: PackedStringArray = code.split(":", false, 2)
	if parts.size() != 3 or parts[0] != "INCLAW1":
		return {"ok": false, "error": "올바른 INCLAW1 세이브 코드 형식이 아닙니다."}
	var expected_chk: String = parts[1].to_lower()
	var b64: String = parts[2]
	var json_str: String = Marshalls.base64_to_utf8(b64)
	if json_str.is_empty():
		return {"ok": false, "error": "세이브 코드 디코딩에 실패했습니다."}
	if _compute_code_checksum(json_str) != expected_chk:
		return {"ok": false, "error": "세이브 코드가 손상되었거나 일부가 누락되었습니다."}
	var parsed: Variant = JSON.parse_string(json_str)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "error": "세이브 데이터 형식이 올바르지 않습니다."}
	var d: Dictionary = parsed
	if not d.has("state") or typeof(d["state"]) != TYPE_DICTIONARY:
		return {"ok": false, "error": "세이브 상태 정보가 누락되었습니다."}
	if d.has("meta") and typeof(d["meta"]) == TYPE_DICTIONARY:
		var loaded_meta: Dictionary = d["meta"]
		for k in loaded_meta.keys():
			meta[k] = loaded_meta[k]
	var state_dict: Dictionary = (d["state"] as Dictionary).duplicate(true)
	save_game(state_dict)
	return {"ok": true, "state": state_dict}


func clear_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
