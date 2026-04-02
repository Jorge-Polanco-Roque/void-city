extends CharacterBody2D

@export var npc_name: String = "Unknown"
@export var npc_id: String = ""
@export var dialogue_lines: PackedStringArray = []
@export var clue_text: String = ""
@export var wander_speed: float = 20.0
@export var wander_range: float = 40.0
@export var is_battle_npc: bool = false

var start_position: Vector2
var wander_target: Vector2
var wander_timer: float = 0.0
var current_line: int = 0
var is_talking: bool = false

@onready var sprite: Sprite2D = $Sprite
@onready var name_label: Label = $NameLabel

func _ready() -> void:
	add_to_group("npcs")
	start_position = position
	wander_target = position
	if name_label:
		name_label.text = npc_name
	_update_indicator()

func _update_indicator() -> void:
	if not name_label:
		return
	var talked: Array = SaveManager.save_data.get("npcs_talked_to", [])
	if talked.has(npc_name):
		name_label.text = "✓ " + npc_name
	elif is_battle_npc:
		name_label.text = "⚔ " + npc_name
	else:
		name_label.text = "! " + npc_name

func _physics_process(delta: float) -> void:
	if is_talking:
		velocity = Vector2.ZERO
		sprite.position.y = sin(Time.get_ticks_msec() * 0.003) * 3.0
		move_and_slide()
		return

	wander_timer -= delta
	if wander_timer <= 0:
		wander_timer = randf_range(3.0, 7.0)
		var angle = randf() * TAU
		var dist = randf_range(0, wander_range)
		wander_target = start_position + Vector2(cos(angle), sin(angle)) * dist

	var direction = wander_target - position
	if direction.length() > 5.0:
		velocity = direction.normalized() * wander_speed
		sprite.flip_h = velocity.x < 0
		if sprite.has_method("set_walking"):
			sprite.set_walking(true)
	else:
		velocity = Vector2.ZERO
		if sprite.has_method("set_walking"):
			sprite.set_walking(false)

	move_and_slide()

func interact() -> void:
	is_talking = true
	var dialogue_ui = get_tree().get_first_node_in_group("dialogue_ui")
	if not dialogue_ui:
		is_talking = false
		return

	# Battle NPC: Satoshi — behavior depends on clue progress
	if is_battle_npc:
		var clues = SaveManager.save_data.get("clues_found", [])
		if clues.size() < 5:
			# Not ready yet — Satoshi gives a hint about needing more info
			var missing = 5 - clues.size()
			var line = _get_satoshi_waiting_line(missing)
			dialogue_ui.show_dialogue(npc_name, line)
			return

		# All clues found — trigger the battle
		SaveManager.add_npc_talked(npc_name)
		dialogue_ui.show_dialogue_with_callback(
			npc_name,
			"You... you know the name, don't you?\nEREBUS. The signal IS the entity.\nThen face me — free me from its grip!",
			_start_battle
		)
		return

	# Normal NPCs: cycle through riddle dialogue, register clue
	SaveManager.add_npc_talked(npc_name)
	var line = dialogue_lines[current_line % dialogue_lines.size()]
	dialogue_ui.show_dialogue(npc_name, line)
	current_line += 1

	# Register clue after hearing all lines
	if clue_text != "" and npc_id != "":
		var clues: Array = SaveManager.save_data.get("clues_found", [])
		if not clues.has(npc_id):
			clues.append(npc_id)
			SaveManager.save_data["clues_found"] = clues

func _get_satoshi_waiting_line(missing: int) -> String:
	match missing:
		5: return "...Who are you? My head... the signal... it's so loud.\nYou need to understand what's happening first.\nTalk to the others. They know fragments of the truth."
		4: return "You've started asking questions. Good.\nBut you're still missing too much.\nKeep searching. The answer has five pieces."
		3: return "I can feel you getting closer to the truth.\nThe signal weakens when someone understands it.\nThree more fragments. Find them."
		2: return "Almost... the static in my mind is clearing.\nTwo more. You're close.\nThe Oracle... the ghost... someone still holds a piece."
		1: return "ONE more. One more fragment and you'll know its name.\nHurry. I can't hold on much longer."
		_: return "..."

func _start_battle() -> void:
	is_talking = false
	var battle_mgr = get_tree().get_first_node_in_group("battle_manager")
	if battle_mgr:
		battle_mgr.start_battle(npc_name)

func end_dialogue() -> void:
	is_talking = false
	_update_indicator()
