extends CharacterBody2D
# Level 2 NPC — same logic as NPC but boss is Erebus Prime (harder)

@export var npc_name: String = "Unknown"
@export var npc_id: String = ""
@export var dialogue_lines: PackedStringArray = []
@export var clue_text: String = ""
@export var wander_speed: float = 15.0
@export var wander_range: float = 30.0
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
		sprite.position.y = sin(Time.get_ticks_msec() * 0.004) * 4.0
		move_and_slide()
		return

	wander_timer -= delta
	if wander_timer <= 0:
		wander_timer = randf_range(2.0, 5.0)
		var angle = randf() * TAU
		wander_target = start_position + Vector2(cos(angle), sin(angle)) * randf_range(0, wander_range)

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

	if is_battle_npc:
		var clues = SaveManager.save_data.get("clues_found", [])
		if clues.size() < 3:
			var missing = 3 - clues.size()
			dialogue_ui.show_dialogue(npc_name, _get_boss_waiting(missing))
			return
		SaveManager.add_npc_talked(npc_name)
		dialogue_ui.show_dialogue_with_callback(npc_name,
			"FOOLISH RUNNER. You think naming me will stop me?\nI am EREBUS PRIME now. Stronger. Evolved.\nVery well — let us end this. PERMANENTLY.",
			_start_battle)
		return

	SaveManager.add_npc_talked(npc_name)
	var line = dialogue_lines[current_line % dialogue_lines.size()]
	dialogue_ui.show_dialogue(npc_name, line)
	current_line += 1

	if clue_text != "" and npc_id != "":
		var clues: Array = SaveManager.save_data.get("clues_found", [])
		if not clues.has(npc_id):
			clues.append(npc_id)
			SaveManager.save_data["clues_found"] = clues

func _get_boss_waiting(missing: int) -> String:
	match missing:
		3: return "HA HA HA. You came to the Core unprepared.\nThree echoes remain. Find them... if you can survive."
		2: return "Getting warmer, Runner. But two fragments still elude you.\nThe Core does not forgive hesitation."
		1: return "ONE MORE. I can feel your resolve. But is it enough?\nFind the last echo. Then we dance."
		_: return "..."

func _start_battle() -> void:
	is_talking = false
	var battle_mgr = get_tree().get_first_node_in_group("battle_manager")
	if battle_mgr:
		# Erebus Prime — harder stats
		battle_mgr.enemy_max_hp = 150
		battle_mgr.enemy_moves = [
			{"name": "VOID CRUSH", "power": 25},
			{"name": "SIGNAL OVERLOAD", "power": 30},
			{"name": "DIMENSION TEAR", "power": 35},
			{"name": "EREBUS WRATH", "power": 45},
		]
		battle_mgr.start_battle("Erebus Prime")

func end_dialogue() -> void:
	is_talking = false
	_update_indicator()
