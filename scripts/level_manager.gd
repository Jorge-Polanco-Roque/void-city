extends Node

# Level progression
# Level 1: Void City — find 5 clues, defeat Satoshi/Erebus
# Level 2: The Core — Erebus resurges, harder puzzles, harder boss

func get_current_level() -> int:
	return SaveManager.save_data.get("current_level", 1)

func set_level(level: int) -> void:
	SaveManager.save_data["current_level"] = level

func get_level_scene(level: int) -> String:
	match level:
		1: return "res://scenes/village.tscn"
		2: return "res://scenes/level2.tscn"
		_: return "res://scenes/village.tscn"

func advance_to_next_level() -> void:
	var current = get_current_level()
	set_level(current + 1)
	# Reset level-specific progress but keep stats
	SaveManager.save_data["clues_found"] = []
	SaveManager.save_data["erebus_defeated"] = false
	SaveManager.save_data["npcs_talked_to"] = []
