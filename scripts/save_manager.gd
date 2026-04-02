extends Node

const SAVE_PATH = "user://savegame.json"

var save_data := {}
var play_timer: float = 0.0

func _ready() -> void:
	add_to_group("save_manager")
	_ensure_defaults()

func _ensure_defaults() -> void:
	var defaults := {
		"player_position_x": 600.0,
		"player_position_y": 500.0,
		"battles_won": 0,
		"battles_lost": 0,
		"npcs_talked_to": [],
		"clues_found": [],
		"erebus_defeated": false,
		"play_time_seconds": 0.0,
		"theme": "cyberpunk",
	}
	for key in defaults:
		if not save_data.has(key):
			save_data[key] = defaults[key]

func _process(delta: float) -> void:
	play_timer += delta

func save_game(player_pos: Vector2) -> void:
	save_data["player_position_x"] = player_pos.x
	save_data["player_position_y"] = player_pos.y
	save_data["play_time_seconds"] = save_data.get("play_time_seconds", 0.0) + play_timer
	play_timer = 0.0

	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data, "\t"))
		file.close()

func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return {}
	var json_text = file.get_as_text()
	file.close()
	var json = JSON.new()
	if json.parse(json_text) == OK:
		save_data = json.data
		_ensure_defaults()
		return save_data
	return {}

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	save_data = {}
	_ensure_defaults()

func add_battle_result(won: bool) -> void:
	if won:
		save_data["battles_won"] = save_data.get("battles_won", 0) + 1
	else:
		save_data["battles_lost"] = save_data.get("battles_lost", 0) + 1

func add_npc_talked(npc_name: String) -> void:
	var talked: Array = save_data.get("npcs_talked_to", [])
	if not talked.has(npc_name):
		talked.append(npc_name)
		save_data["npcs_talked_to"] = talked

func get_clue_count() -> int:
	return save_data.get("clues_found", []).size()

func get_play_time_string() -> String:
	var total = save_data.get("play_time_seconds", 0.0) + play_timer
	var mins = int(total) / 60
	var secs = int(total) % 60
	return "%02d:%02d" % [mins, secs]
