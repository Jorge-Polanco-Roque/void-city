extends CanvasLayer

@onready var hp_bar: ProgressBar = $HUD/TopBar/HPBar
@onready var hp_label: Label = $HUD/TopBar/HPLabel
@onready var level_label: Label = $HUD/TopBar/LevelLabel
@onready var clue_label: Label = $HUD/TopBar/ClueLabel
@onready var interact_prompt: Label = $HUD/InteractPrompt
@onready var quest_label: Label = $HUD/QuestLabel

var player: CharacterBody2D = null
var prompt_visible: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	interact_prompt.visible = false
	_update_display()

func _process(_delta: float) -> void:
	if not player:
		player = get_tree().get_first_node_in_group("player")
		return

	_update_display()
	_check_nearby_npcs()

func _update_display() -> void:
	var hp = SaveManager.save_data.get("player_hp", 100)
	hp_bar.value = hp
	hp_label.text = "HP %d/100" % hp

	var level = LevelManager.get_current_level()
	level_label.text = "VOID CITY" if level == 1 else "THE CORE"

	var clues = SaveManager.save_data.get("clues_found", []).size()
	var max_clues = 5 if level == 1 else 3
	clue_label.text = "CLUES %d/%d" % [clues, max_clues]

	# Quest tracker
	var defeated = SaveManager.save_data.get("erebus_defeated", false)
	var complete = SaveManager.save_data.get("game_complete", false)
	if complete:
		quest_label.text = "MISSION COMPLETE"
	elif defeated:
		quest_label.text = "Enter the portal..."
	elif clues >= max_clues:
		quest_label.text = "▶ Confront " + ("Satoshi" if level == 1 else "Erebus Prime")
	else:
		var remaining = max_clues - clues
		quest_label.text = "▶ Find %d more clue%s" % [remaining, "s" if remaining > 1 else ""]

	# Theme colors
	var td = ThemeManager.get_theme_data()
	level_label.add_theme_color_override("font_color", td.accent1)
	clue_label.add_theme_color_override("font_color", td.accent2)
	hp_label.add_theme_color_override("font_color", td.text)
	quest_label.add_theme_color_override("font_color", td.text_dim)

func _check_nearby_npcs() -> void:
	if not player:
		return
	var interaction_area = player.get_node_or_null("InteractionArea")
	if not interaction_area:
		interact_prompt.visible = false
		return

	var bodies = interaction_area.get_overlapping_bodies()
	var found_npc = false
	for body in bodies:
		if body.has_method("interact") and body != player:
			found_npc = true
			# Position prompt above the NPC in screen space
			var cam = get_viewport().get_camera_2d()
			if cam:
				var screen_pos = body.global_position - cam.global_position
				screen_pos *= cam.zoom
				screen_pos += get_viewport().get_visible_rect().size / 2.0
				interact_prompt.position = Vector2(screen_pos.x - 20, screen_pos.y - 60 * cam.zoom.y)
			break

	if found_npc and not prompt_visible:
		prompt_visible = true
		interact_prompt.visible = true
	elif not found_npc and prompt_visible:
		prompt_visible = false
		interact_prompt.visible = false
