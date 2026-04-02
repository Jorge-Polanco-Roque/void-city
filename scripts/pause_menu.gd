extends CanvasLayer

enum State { CLOSED, MAIN, BAG, BAG_USE }

var state: State = State.CLOSED
var selected: int = 0
var bag_selected: int = 0
var main_items: Array[String] = ["BAG", "JOURNAL", "RUNNER", "SAVE", "AESTHETICS", "EXIT"]

@onready var panel: PanelContainer = $Panel
@onready var menu_list: VBoxContainer = $Panel/MenuList
@onready var bag_panel: PanelContainer = $BagPanel
@onready var bag_list: VBoxContainer = $BagPanel/VBox/ItemList
@onready var bag_desc: Label = $BagPanel/VBox/DescLabel
@onready var info_panel: PanelContainer = $InfoPanel
@onready var info_label: Label = $InfoPanel/InfoLabel
@onready var aes_panel: PanelContainer = $AestheticsPanel
@onready var aes_name: Label = $AestheticsPanel/VBox/AesName
@onready var aes_desc: Label = $AestheticsPanel/VBox/AesDesc

var aes_idx: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	panel.visible = false
	bag_panel.visible = false
	info_panel.visible = false
	aes_panel.visible = false
	_apply_theme()
	ThemeManager.theme_changed.connect(func(_n): _apply_theme())

func _apply_theme() -> void:
	var td = ThemeManager.get_theme_data()
	for p_node in [panel, bag_panel, info_panel, aes_panel]:
		var style = StyleBoxFlat.new()
		style.bg_color = td.ui_bg
		style.border_color = td.ui_border
		style.set_border_width_all(2)
		style.set_corner_radius_all(0)  # retro sharp corners
		style.set_content_margin_all(10)
		p_node.add_theme_stylebox_override("panel", style)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		match state:
			State.CLOSED:
				_open_main()
			State.MAIN:
				_close_all()
			State.BAG:
				_back_to_main()
			State.BAG_USE:
				state = State.BAG
				_build_bag()
			_:
				_close_all()
		get_viewport().set_input_as_handled()
		return

	if state == State.CLOSED:
		return

	match state:
		State.MAIN:
			_handle_main_input(event)
		State.BAG:
			_handle_bag_input(event)
		State.BAG_USE:
			if event.is_action_pressed("interact"):
				_use_bag_item()

func _handle_main_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_up"):
		selected = max(0, selected - 1)
		_update_main_selection()
		SFX.play("beep")
	elif event.is_action_pressed("ui_down"):
		selected = min(main_items.size() - 1, selected + 1)
		_update_main_selection()
		SFX.play("beep")
	elif event.is_action_pressed("interact"):
		SFX.play("confirm")
		_select_main_item()

func _handle_bag_input(event: InputEvent) -> void:
	var items = Inventory.get_item_list()
	if items.is_empty():
		if event.is_action_pressed("interact"):
			_back_to_main()
		return
	if event.is_action_pressed("ui_up"):
		bag_selected = max(0, bag_selected - 1)
		_update_bag_selection()
	elif event.is_action_pressed("ui_down"):
		bag_selected = min(items.size() - 1, bag_selected + 1)
		_update_bag_selection()
	elif event.is_action_pressed("interact"):
		state = State.BAG_USE
		var item = items[bag_selected]
		bag_desc.text = "Use " + item.data.name + "? [E] yes / [P] back"

func _open_main() -> void:
	var battle = get_tree().get_first_node_in_group("battle_manager")
	if battle and battle.is_active:
		return
	state = State.MAIN
	selected = 0
	get_tree().paused = true
	panel.visible = true
	bag_panel.visible = false
	info_panel.visible = false
	aes_panel.visible = false
	_build_main()
	_update_main_selection()

func _close_all() -> void:
	state = State.CLOSED
	panel.visible = false
	bag_panel.visible = false
	info_panel.visible = false
	aes_panel.visible = false
	get_tree().paused = false

func _back_to_main() -> void:
	state = State.MAIN
	bag_panel.visible = false
	info_panel.visible = false
	aes_panel.visible = false
	panel.visible = true
	_update_main_selection()

func _build_main() -> void:
	var td = ThemeManager.get_theme_data()
	for child in menu_list.get_children():
		menu_list.remove_child(child)
		child.free()
	for i in range(main_items.size()):
		var label = Label.new()
		label.text = "  " + main_items[i]
		label.add_theme_font_size_override("font_size", 16)
		label.add_theme_color_override("font_color", td.text_dim)
		menu_list.add_child(label)

func _update_main_selection() -> void:
	var td = ThemeManager.get_theme_data()
	var count = min(menu_list.get_child_count(), main_items.size())
	for i in range(count):
		var label: Label = menu_list.get_child(i)
		if i == selected:
			label.text = "▶ " + main_items[i]
			label.add_theme_color_override("font_color", td.accent1)
		else:
			label.text = "  " + main_items[i]
			label.add_theme_color_override("font_color", td.text)

func _select_main_item() -> void:
	match main_items[selected]:
		"BAG":
			_open_bag()
		"JOURNAL":
			_show_journal()
		"RUNNER":
			_show_runner_info()
		"SAVE":
			_do_save()
		"AESTHETICS":
			_open_aesthetics()
		"EXIT":
			_close_all()
			Transition.transition_to("res://scenes/main_menu.tscn")

func _open_bag() -> void:
	state = State.BAG
	bag_selected = 0
	bag_panel.visible = true
	_build_bag()

func _build_bag() -> void:
	var td = ThemeManager.get_theme_data()
	for child in bag_list.get_children():
		bag_list.remove_child(child)
		child.free()
	var items = Inventory.get_item_list()
	if items.is_empty():
		var empty = Label.new()
		empty.text = "  (empty)"
		empty.add_theme_font_size_override("font_size", 14)
		empty.add_theme_color_override("font_color", td.text_dim)
		bag_list.add_child(empty)
		bag_desc.text = "No items"
		return
	for i in range(items.size()):
		var item = items[i]
		var label = Label.new()
		label.text = "  %s  x%d" % [item.data.name, item.count]
		label.add_theme_font_size_override("font_size", 14)
		label.add_theme_color_override("font_color", td.text)
		bag_list.add_child(label)
	_update_bag_selection()

func _update_bag_selection() -> void:
	var td = ThemeManager.get_theme_data()
	var items = Inventory.get_item_list()
	var count = min(bag_list.get_child_count(), items.size())
	for i in range(count):
		var label: Label = bag_list.get_child(i)
		if i == bag_selected:
			label.text = "▶ %s  x%d" % [items[i].data.name, items[i].count]
			label.add_theme_color_override("font_color", td.accent1)
			bag_desc.text = items[i].data.desc
			bag_desc.add_theme_color_override("font_color", td.text_dim)
		else:
			label.text = "  %s  x%d" % [items[i].data.name, items[i].count]
			label.add_theme_color_override("font_color", td.text)

func _use_bag_item() -> void:
	var items = Inventory.get_item_list()
	if bag_selected >= items.size():
		state = State.BAG
		return
	var item = items[bag_selected]
	if item.data.type == "key":
		bag_desc.text = "Can't use key items here."
		state = State.BAG
		return
	if item.data.type == "heal":
		# Heal the player (store HP in save)
		var heal = item.data.value
		var current_hp = SaveManager.save_data.get("player_hp", 100)
		var new_hp = min(100, current_hp + heal)
		SaveManager.save_data["player_hp"] = new_hp
		Inventory.remove_item(item.id)
		bag_desc.text = "Used %s! HP: %d" % [item.data.name, new_hp]
	else:
		Inventory.remove_item(item.id)
		bag_desc.text = "Used %s!" % item.data.name
	state = State.BAG
	bag_selected = 0
	_build_bag()

func _show_journal() -> void:
	info_panel.visible = true
	var td = ThemeManager.get_theme_data()
	var clues: Array = SaveManager.save_data.get("clues_found", [])
	var level = LevelManager.get_current_level()
	var text = "═══ CLUE JOURNAL ═══\n\n"
	if clues.is_empty():
		text += "No clues found yet.\nTalk to the inhabitants\nof Void City."
	else:
		# Level 1 clues
		var clue_map := {
			"oracle": "The Oracle: \"The beginning\nof ETERNITY...\" → E",
			"kira": "Kira-7: \"The river that flows\nbackward...\" → R",
			"prophet": "Prophet Null: \"The middle of\nECLIPSE...\" → E",
			"ghost": "The Remnant: \"Like a pirate's\ntreasure map...\" → B",
			"unit88": "Unit-88: \"21st letter,\nhorseshoe shape...\" → U",
			# Level 2
			"echo_oracle": "Echo: \"What is Eternal?\"\n→ E",
			"warden": "Warden: \"Sounds like 'are'\"\n→ R",
			"fragment": "Fragment: \"Eye, Bee, Unlocked\"\n→ E-B-U",
		}
		for clue_id in clues:
			if clue_map.has(clue_id):
				text += clue_map[clue_id] + "\n\n"
		if clues.size() >= (5 if level == 1 else 3):
			text += "══════════════\nThe name is: E-R-E-B-U-S"
	info_label.text = text
	info_label.add_theme_color_override("font_color", td.text)

func _show_runner_info() -> void:
	info_panel.visible = true
	var td = ThemeManager.get_theme_data()
	var sd = SaveManager.save_data
	var hp = sd.get("player_hp", 100)
	var clues = sd.get("clues_found", []).size()
	var level = LevelManager.get_current_level()
	var level_name = "VOID CITY" if level == 1 else "THE CORE"
	var max_clues = 5 if level == 1 else 3
	var defeated = sd.get("erebus_defeated", false)
	var status = "SIGNAL ACTIVE" if not defeated else "SIGNAL TERMINATED"
	info_label.text = "═══ RUNNER ═══\n\nLevel: %s\nHP: %d / 100\nClues: %d / %d\nStatus: %s\nBattles: %dW / %dL\nTime: %s" % [
		level_name, hp, clues, max_clues, status,
		sd.get("battles_won", 0),
		sd.get("battles_lost", 0),
		SaveManager.get_play_time_string(),
	]
	info_label.add_theme_color_override("font_color", td.text)

func _do_save() -> void:
	var player = get_tree().get_first_node_in_group("player")
	Inventory.save_inventory()
	if player:
		SaveManager.save_game(player.global_position)
	else:
		SaveManager.save_game(Vector2(600, 500))
	info_panel.visible = true
	var td = ThemeManager.get_theme_data()
	info_label.text = "  ✓ GAME SAVED"
	info_label.add_theme_color_override("font_color", td.accent1)
	await get_tree().create_timer(1.0).timeout
	if state == State.MAIN:
		info_panel.visible = false

func _open_aesthetics() -> void:
	aes_panel.visible = true
	aes_idx = ThemeManager.theme_order.find(ThemeManager.current_theme)
	_update_aes()

func _update_aes() -> void:
	var td = ThemeManager.themes[ThemeManager.theme_order[aes_idx]]
	aes_name.text = "◀ " + td.label + " ▶"
	aes_name.add_theme_color_override("font_color", td.accent1)
	aes_desc.text = td.desc
	aes_desc.add_theme_color_override("font_color", Color(td.text_dim))

func _process(_delta: float) -> void:
	if state != State.MAIN:
		return
	if not aes_panel.visible:
		return
	# Handle aesthetics navigation in process since main handles arrows
	if Input.is_action_just_pressed("ui_left"):
		aes_idx = (aes_idx - 1 + ThemeManager.theme_order.size()) % ThemeManager.theme_order.size()
		ThemeManager.set_theme(ThemeManager.theme_order[aes_idx])
		_update_aes()
		_apply_theme()
		_build_main()
		_update_main_selection()
	elif Input.is_action_just_pressed("ui_right"):
		aes_idx = (aes_idx + 1) % ThemeManager.theme_order.size()
		ThemeManager.set_theme(ThemeManager.theme_order[aes_idx])
		_update_aes()
		_apply_theme()
		_build_main()
		_update_main_selection()
