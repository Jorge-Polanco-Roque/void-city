extends CanvasLayer

signal battle_ended(player_won: bool)

enum BattleState { INTRO, PLAYER_TURN, ENEMY_TURN, PLAYER_ATTACK, ENEMY_ATTACK, WIN, LOSE, ITEM_SELECT }

var state: BattleState = BattleState.INTRO
var player_hp: int = 100
var player_max_hp: int = 100
var enemy_hp: int = 80
var enemy_max_hp: int = 80
var enemy_name: String = "Satoshi"

var player_moves := [
	{"name": "CYBER SLASH", "power": 18, "type": "attack", "desc": "A neon-charged blade strike"},
	{"name": "VOID PULSE", "power": 25, "type": "attack", "desc": "Channel cosmic energy"},
	{"name": "NANO HEAL", "power": 30, "type": "heal", "desc": "Repair with nanobots"},
	{"name": "GLITCH BOMB", "power": 35, "type": "attack", "desc": "Destabilize reality itself"},
]

var enemy_moves := [
	{"name": "THUNDER SHOCK", "power": 15},
	{"name": "QUICK ATTACK", "power": 12},
	{"name": "IRON TAIL", "power": 22},
	{"name": "VOLT TACKLE", "power": 30},
]

var selected_move: int = 0
var item_selected: int = 0
var intro_timer: float = 0.0
var action_timer: float = 0.0
var is_active: bool = false
var shake_timer: float = 0.0
var shake_intensity: float = 0.0
var atk_buff: int = 0
var def_buff_turns: int = 0
var enemy_sleep_turns: int = 0

@onready var battle_panel: Control = $BattlePanel
@onready var player_hp_bar: ProgressBar = $BattlePanel/PlayerSide/PlayerHPBar
@onready var player_hp_label: Label = $BattlePanel/PlayerSide/PlayerHPLabel
@onready var player_name_label: Label = $BattlePanel/PlayerSide/PlayerNameLabel
@onready var enemy_hp_bar: ProgressBar = $BattlePanel/EnemySide/EnemyHPBar
@onready var enemy_hp_label: Label = $BattlePanel/EnemySide/EnemyHPLabel
@onready var enemy_name_label: Label = $BattlePanel/EnemySide/EnemyNameLabel
@onready var player_sprite: TextureRect = $BattlePanel/PlayerSide/PlayerSprite
@onready var enemy_sprite: TextureRect = $BattlePanel/EnemySide/EnemySprite
@onready var message_label: Label = $BattlePanel/MessageBox/MessageLabel
@onready var moves_container: VBoxContainer = $BattlePanel/MovesBox/MovesContainer
@onready var moves_box: PanelContainer = $BattlePanel/MovesBox

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	battle_panel.visible = false
	add_to_group("battle_manager")

func _process(delta: float) -> void:
	if not is_active:
		return

	if shake_timer > 0:
		shake_timer -= delta
		battle_panel.position = Vector2(randf_range(-shake_intensity, shake_intensity), randf_range(-shake_intensity, shake_intensity))
	else:
		battle_panel.position = Vector2.ZERO

	match state:
		BattleState.INTRO:
			intro_timer -= delta
			if intro_timer <= 0:
				state = BattleState.PLAYER_TURN
				_show_action_menu()
		BattleState.PLAYER_ATTACK:
			action_timer -= delta
			if action_timer <= 0:
				_do_enemy_turn()
		BattleState.ENEMY_ATTACK:
			action_timer -= delta
			if action_timer <= 0:
				_after_enemy_attack()

func _unhandled_input(event: InputEvent) -> void:
	if not is_active:
		return

	if state == BattleState.WIN or state == BattleState.LOSE:
		if event.is_action_pressed("interact"):
			_end_battle(state == BattleState.WIN)
		return

	if state == BattleState.ITEM_SELECT:
		_handle_item_input(event)
		return

	if state != BattleState.PLAYER_TURN:
		return

	if event.is_action_pressed("ui_up"):
		selected_move = max(0, selected_move - 1)
		_update_move_selection()
		SFX.play("beep")
	elif event.is_action_pressed("ui_down"):
		selected_move = min(player_moves.size(), selected_move + 1)  # +1 for BAG option
		_update_move_selection()
		SFX.play("beep")
	elif event.is_action_pressed("interact"):
		if selected_move < player_moves.size():
			_execute_player_move()
		else:
			_open_item_menu()

func start_battle(ename: String = "Satoshi") -> void:
	enemy_name = ename
	player_hp = player_max_hp
	enemy_hp = enemy_max_hp
	selected_move = 0
	item_selected = 0
	atk_buff = 0
	def_buff_turns = 0
	enemy_sleep_turns = 0
	is_active = true
	state = BattleState.INTRO
	intro_timer = 1.5

	battle_panel.visible = true
	moves_box.visible = false
	enemy_name_label.text = enemy_name
	player_name_label.text = "RUNNER"
	message_label.text = "EREBUS seizes control of %s!\n%s wants to battle!" % [enemy_name, enemy_name]
	_update_hp_display()
	get_tree().paused = true
	SFX.play("battle_start")

func _show_action_menu() -> void:
	moves_box.visible = true
	for child in moves_container.get_children():
		moves_container.remove_child(child)
		child.free()
	for i in range(player_moves.size()):
		var label = Label.new()
		label.text = "  " + player_moves[i]["name"]
		label.add_theme_font_size_override("font_size", 13)
		label.add_theme_color_override("font_color", Color(0.7, 0.75, 0.8))
		moves_container.add_child(label)
	# BAG option
	var bag_label = Label.new()
	bag_label.text = "  BAG"
	bag_label.add_theme_font_size_override("font_size", 13)
	bag_label.add_theme_color_override("font_color", Color(0.7, 0.75, 0.8))
	moves_container.add_child(bag_label)
	message_label.text = "What will you do?"
	_update_move_selection()

func _update_move_selection() -> void:
	var total = moves_container.get_child_count()
	for i in range(total):
		var label: Label = moves_container.get_child(i)
		var name_text = player_moves[i]["name"] if i < player_moves.size() else "BAG"
		if i == selected_move:
			label.text = "▶ " + name_text
			label.add_theme_color_override("font_color", Color(0.0, 1.0, 1.0))
		else:
			label.text = "  " + name_text
			label.add_theme_color_override("font_color", Color(0.7, 0.75, 0.8))
	if selected_move < player_moves.size():
		message_label.text = player_moves[selected_move]["desc"]
	else:
		message_label.text = "Use an item from your bag"

func _open_item_menu() -> void:
	var items = Inventory.get_item_list()
	var usable = items.filter(func(it): return it.data.type != "key")
	if usable.is_empty():
		message_label.text = "No usable items!"
		SFX.play("error")
		return
	state = BattleState.ITEM_SELECT
	item_selected = 0
	_build_item_list()

func _build_item_list() -> void:
	for child in moves_container.get_children():
		moves_container.remove_child(child)
		child.free()
	var items = Inventory.get_item_list().filter(func(it): return it.data.type != "key")
	for i in range(items.size()):
		var label = Label.new()
		label.text = "  %s x%d" % [items[i].data.name, items[i].count]
		label.add_theme_font_size_override("font_size", 13)
		label.add_theme_color_override("font_color", Color(0.7, 0.75, 0.8))
		moves_container.add_child(label)
	# Back option
	var back = Label.new()
	back.text = "  BACK"
	back.add_theme_font_size_override("font_size", 13)
	back.add_theme_color_override("font_color", Color(0.7, 0.75, 0.8))
	moves_container.add_child(back)
	_update_item_selection()

func _update_item_selection() -> void:
	var items = Inventory.get_item_list().filter(func(it): return it.data.type != "key")
	var total = moves_container.get_child_count()
	for i in range(total):
		var label: Label = moves_container.get_child(i)
		if i == item_selected:
			label.text = "▶ " + label.text.strip_edges().trim_prefix("▶ ")
			label.add_theme_color_override("font_color", Color(0.0, 1.0, 1.0))
		else:
			label.text = "  " + label.text.strip_edges().trim_prefix("▶ ")
			label.add_theme_color_override("font_color", Color(0.7, 0.75, 0.8))
	if item_selected < items.size():
		message_label.text = items[item_selected].data.desc
	else:
		message_label.text = "Go back to moves"

func _handle_item_input(event: InputEvent) -> void:
	var items = Inventory.get_item_list().filter(func(it): return it.data.type != "key")
	if event.is_action_pressed("ui_up"):
		item_selected = max(0, item_selected - 1)
		_update_item_selection()
		SFX.play("beep")
	elif event.is_action_pressed("ui_down"):
		item_selected = min(items.size(), item_selected + 1)
		_update_item_selection()
		SFX.play("beep")
	elif event.is_action_pressed("interact"):
		if item_selected >= items.size():
			# Back
			state = BattleState.PLAYER_TURN
			selected_move = 0
			_show_action_menu()
			return
		_use_battle_item(items[item_selected])

func _use_battle_item(item: Dictionary) -> void:
	state = BattleState.PLAYER_ATTACK
	moves_box.visible = false
	var data = item.data
	match data.type:
		"heal":
			var heal = data.value
			player_hp = min(player_max_hp, player_hp + heal)
			message_label.text = "Used %s!\nRecovered %d HP!" % [data.name, heal]
			SFX.play("heal")
		"buff_atk":
			atk_buff += data.value
			message_label.text = "Used %s!\nAttack boosted by %d!" % [data.name, data.value]
			SFX.play("confirm")
		"buff_def":
			def_buff_turns = data.value
			message_label.text = "Used %s!\nDamage reduced for %d turns!" % [data.name, data.value]
			SFX.play("confirm")
		"sleep":
			enemy_sleep_turns = data.value
			message_label.text = "Used %s!\n%s fell asleep for %d turns!" % [data.name, enemy_name, data.value]
			SFX.play("confirm")
		_:
			message_label.text = "Used %s!" % data.name
	Inventory.remove_item(item.id)
	_update_hp_display()
	action_timer = 2.0

func _execute_player_move() -> void:
	state = BattleState.PLAYER_ATTACK
	moves_box.visible = false
	var move = player_moves[selected_move]

	if move["type"] == "heal":
		var heal_amount: int = move["power"] + randi_range(-5, 5)
		player_hp = min(player_max_hp, player_hp + heal_amount)
		message_label.text = "RUNNER used %s!\nRecovered %d HP!" % [move["name"], heal_amount]
		SFX.play("heal")
	else:
		var damage: int = move["power"] + randi_range(-5, 8) + atk_buff
		var crit = randf() < 0.15
		if crit:
			damage = int(damage * 1.8)
		enemy_hp = max(0, enemy_hp - damage)
		var msg = "RUNNER used %s!\nDealt %d damage!" % [move["name"], damage]
		if crit:
			msg += " CRITICAL HIT!"
		message_label.text = msg
		shake_timer = 0.3
		shake_intensity = 4.0
		SFX.play("hit")

	_update_hp_display()
	action_timer = 2.0

	if enemy_hp <= 0:
		state = BattleState.WIN
		message_label.text = "%s breaks free from EREBUS!\nThe signal fades... You won!" % enemy_name
		action_timer = 0.0
		SFX.play("victory")

func _do_enemy_turn() -> void:
	state = BattleState.ENEMY_ATTACK
	# Check sleep
	if enemy_sleep_turns > 0:
		enemy_sleep_turns -= 1
		message_label.text = "%s is fast asleep... zzZ" % enemy_name
		if enemy_sleep_turns == 0:
			message_label.text += "\n%s woke up!" % enemy_name
		action_timer = 2.0
		return
	var move = enemy_moves[randi() % enemy_moves.size()]
	var damage: int = move["power"] + randi_range(-4, 6)
	var crit = randf() < 0.1
	if crit:
		damage = int(damage * 1.7)
	if def_buff_turns > 0:
		damage = int(damage * 0.5)
		def_buff_turns -= 1
	player_hp = max(0, player_hp - damage)
	var msg = "%s used %s!\nYou took %d damage!" % [enemy_name, move["name"], damage]
	if crit:
		msg += " CRITICAL HIT!"
	message_label.text = msg
	shake_timer = 0.25
	shake_intensity = 3.0
	SFX.play("hit")
	_update_hp_display()
	action_timer = 2.0

	if player_hp <= 0:
		state = BattleState.LOSE
		message_label.text = "You blacked out...\n%s wins!" % enemy_name
		action_timer = 0.0
		SFX.play("defeat")

func _after_enemy_attack() -> void:
	if player_hp > 0:
		state = BattleState.PLAYER_TURN
		_show_action_menu()

func _update_hp_display() -> void:
	player_hp_bar.value = float(player_hp) / float(player_max_hp) * 100.0
	player_hp_label.text = "HP: %d / %d" % [player_hp, player_max_hp]
	enemy_hp_bar.value = float(enemy_hp) / float(enemy_max_hp) * 100.0
	enemy_hp_label.text = "HP: %d / %d" % [enemy_hp, enemy_max_hp]
	# HP bar color
	for bar in [player_hp_bar, enemy_hp_bar]:
		if bar.value > 50:
			bar.modulate = Color(0.2, 1.0, 0.3)
		elif bar.value > 25:
			bar.modulate = Color(1.0, 0.8, 0.0)
		else:
			bar.modulate = Color(1.0, 0.2, 0.2)

func _end_battle(player_won: bool) -> void:
	is_active = false
	battle_panel.visible = false
	get_tree().paused = false
	SaveManager.add_battle_result(player_won)

	if player_won:
		SaveManager.save_data["erebus_defeated"] = true
		Inventory.add_item("void_shard")
		Inventory.add_item("nano_kit")
		SaveManager.save_data["player_hp"] = player_hp
		var level = LevelManager.get_current_level()
		var dlg = get_tree().get_first_node_in_group("dialogue_ui")
		if level == 1 and dlg:
			dlg.show_dialogue_with_callback("SYSTEM",
				"EREBUS signal terminated. The portals are closing.\n[Obtained VOID SHARD and NANO KIT]\n\nBut wait... a deeper signal emerges from THE CORE.\nThe fight is not over.",
				_advance_level)
		elif level == 2 and dlg:
			dlg.show_dialogue("SYSTEM",
				"EREBUS PRIME destroyed. The signal is gone forever.\nVoid City is free.\n\n[Obtained VOID SHARD and NANO KIT]\n\nCongratulations, Runner. You saved us all.")
			SaveManager.save_data["game_complete"] = true
		battle_ended.emit(true)
	else:
		# DEFEAT CONSEQUENCE: lose a random item, respawn at level start
		var items = Inventory.get_item_list()
		var lost_msg = "You were defeated..."
		if not items.is_empty():
			var random_item = items[randi() % items.size()]
			Inventory.remove_item(random_item.id)
			lost_msg += "\nYou lost a %s in the chaos." % random_item.data.name
		lost_msg += "\nYou wake up back where you started."
		SaveManager.save_data["player_hp"] = 50  # Respawn at half HP
		# Reset position to level start
		var level = LevelManager.get_current_level()
		if level == 1:
			SaveManager.save_data["player_position_x"] = 600.0
			SaveManager.save_data["player_position_y"] = 500.0
		else:
			SaveManager.save_data["player_position_x"] = 400.0
			SaveManager.save_data["player_position_y"] = 500.0
		var dlg = get_tree().get_first_node_in_group("dialogue_ui")
		if dlg:
			dlg.show_dialogue("SYSTEM", lost_msg)
		# Reload level
		var scene = LevelManager.get_level_scene(level)
		await get_tree().create_timer(0.5).timeout
		Transition.transition_to(scene)
		battle_ended.emit(false)

func _advance_level() -> void:
	LevelManager.advance_to_next_level()
	SaveManager.save_data["player_position_x"] = 400.0
	SaveManager.save_data["player_position_y"] = 500.0
	Inventory.save_inventory()
	SaveManager.save_game(Vector2(400, 500))
	Transition.transition_to("res://scenes/level2.tscn")
