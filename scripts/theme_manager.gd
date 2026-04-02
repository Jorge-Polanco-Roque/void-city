extends Node

signal theme_changed(theme_name: String)

var current_theme: String = "cyberpunk"

# Each theme defines colors used across the game
var themes := {
	"cyberpunk": {
		"label": "CYBERPUNK",
		"desc": "Neon lights, dark streets",
		"bg": Color(0.07, 0.07, 0.12),
		"ground": Color(0.1, 0.1, 0.15),
		"accent1": Color(0.0, 0.9, 1.0),      # cyan
		"accent2": Color(0.7, 0.0, 1.0),       # purple
		"text": Color(0.85, 0.88, 0.92),
		"text_dim": Color(0.4, 0.4, 0.5),
		"npc_name": Color(0.7, 0.0, 1.0),
		"ui_bg": Color(0.04, 0.02, 0.08, 0.94),
		"ui_border": Color(0.7, 0.0, 1.0, 0.6),
		"canvas_mod": Color(1.0, 1.0, 1.0),
	},
	"gameboy": {
		"label": "GAME BOY",
		"desc": "Classic 4-shade green",
		"bg": Color(0.06, 0.22, 0.06),
		"ground": Color(0.53, 0.67, 0.13),
		"accent1": Color(0.19, 0.38, 0.19),
		"accent2": Color(0.06, 0.22, 0.06),
		"text": Color(0.06, 0.22, 0.06),
		"text_dim": Color(0.19, 0.38, 0.19),
		"npc_name": Color(0.06, 0.22, 0.06),
		"ui_bg": Color(0.53, 0.67, 0.13, 0.95),
		"ui_border": Color(0.06, 0.22, 0.06, 0.8),
		"canvas_mod": Color(0.61, 0.74, 0.06),
	},
	"noir": {
		"label": "NOIR",
		"desc": "Black & white detective film",
		"bg": Color(0.05, 0.05, 0.05),
		"ground": Color(0.15, 0.15, 0.15),
		"accent1": Color(0.9, 0.9, 0.9),
		"accent2": Color(0.6, 0.6, 0.6),
		"text": Color(0.9, 0.9, 0.9),
		"text_dim": Color(0.5, 0.5, 0.5),
		"npc_name": Color(0.95, 0.95, 0.95),
		"ui_bg": Color(0.08, 0.08, 0.08, 0.95),
		"ui_border": Color(0.7, 0.7, 0.7, 0.5),
		"canvas_mod": Color(0.7, 0.7, 0.75),
	},
	"vapor": {
		"label": "VAPORWAVE",
		"desc": "A E S T H E T I C",
		"bg": Color(0.15, 0.05, 0.2),
		"ground": Color(0.2, 0.08, 0.25),
		"accent1": Color(1.0, 0.4, 0.7),      # hot pink
		"accent2": Color(0.3, 0.8, 1.0),       # sky blue
		"text": Color(1.0, 0.85, 0.95),
		"text_dim": Color(0.6, 0.4, 0.6),
		"npc_name": Color(1.0, 0.4, 0.7),
		"ui_bg": Color(0.12, 0.02, 0.18, 0.93),
		"ui_border": Color(1.0, 0.4, 0.7, 0.6),
		"canvas_mod": Color(0.9, 0.7, 1.0),
	},
	"amber": {
		"label": "AMBER TERMINAL",
		"desc": "Old CRT monitor",
		"bg": Color(0.04, 0.02, 0.0),
		"ground": Color(0.08, 0.04, 0.0),
		"accent1": Color(1.0, 0.6, 0.0),
		"accent2": Color(0.7, 0.4, 0.0),
		"text": Color(1.0, 0.6, 0.0),
		"text_dim": Color(0.5, 0.3, 0.0),
		"npc_name": Color(1.0, 0.7, 0.1),
		"ui_bg": Color(0.04, 0.02, 0.0, 0.95),
		"ui_border": Color(1.0, 0.6, 0.0, 0.5),
		"canvas_mod": Color(1.0, 0.75, 0.4),
	},
	"blood": {
		"label": "BLOOD MOON",
		"desc": "Crimson cosmic horror",
		"bg": Color(0.1, 0.02, 0.02),
		"ground": Color(0.12, 0.04, 0.04),
		"accent1": Color(1.0, 0.15, 0.15),
		"accent2": Color(0.6, 0.0, 0.0),
		"text": Color(0.95, 0.85, 0.85),
		"text_dim": Color(0.5, 0.3, 0.3),
		"npc_name": Color(1.0, 0.2, 0.2),
		"ui_bg": Color(0.08, 0.01, 0.01, 0.95),
		"ui_border": Color(0.8, 0.1, 0.1, 0.6),
		"canvas_mod": Color(1.0, 0.6, 0.6),
	},
}

var theme_order: Array[String] = ["cyberpunk", "gameboy", "noir", "vapor", "amber", "blood"]

func _ready() -> void:
	add_to_group("theme_manager")
	# Load saved theme
	var data = SaveManager.save_data
	if data.has("theme"):
		current_theme = data["theme"]

func get_theme_data() -> Dictionary:
	return themes.get(current_theme, themes["cyberpunk"])

func set_theme(theme_name: String) -> void:
	if themes.has(theme_name):
		current_theme = theme_name
		SaveManager.save_data["theme"] = theme_name
		theme_changed.emit(theme_name)

func get_next_theme() -> String:
	var idx = theme_order.find(current_theme)
	return theme_order[(idx + 1) % theme_order.size()]

func get_prev_theme() -> String:
	var idx = theme_order.find(current_theme)
	return theme_order[(idx - 1 + theme_order.size()) % theme_order.size()]
