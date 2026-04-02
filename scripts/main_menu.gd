extends Control

enum MenuState { MAIN, AESTHETICS }

var state: MenuState = MenuState.MAIN
var selected: int = 0
var menu_items: Array[String] = []
var has_save: bool = false
var theme_idx: int = 0

@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var subtitle_label: Label = $VBoxContainer/SubtitleLabel
@onready var menu_container: VBoxContainer = $VBoxContainer/MenuContainer
@onready var info_label: Label = $VBoxContainer/InfoLabel
@onready var bg: TextureRect = $BG
@onready var border_top: ColorRect = $BorderTop
@onready var border_bot: ColorRect = $BorderBot

func _ready() -> void:
	has_save = SaveManager.has_save()
	theme_idx = ThemeManager.theme_order.find(ThemeManager.current_theme)
	_setup_main_menu()
	_apply_theme()
	ThemeManager.theme_changed.connect(_on_theme_changed)

func _setup_main_menu() -> void:
	state = MenuState.MAIN
	menu_items = []
	if has_save:
		menu_items.append("CONTINUE")
	menu_items.append("NEW GAME")
	menu_items.append("AESTHETICS")
	menu_items.append("QUIT")
	selected = 0
	_build_menu()
	_update_selection()

func _setup_aesthetics_menu() -> void:
	state = MenuState.AESTHETICS
	theme_idx = ThemeManager.theme_order.find(ThemeManager.current_theme)
	_build_aesthetics()

func _build_menu() -> void:
	for child in menu_container.get_children():
		menu_container.remove_child(child)
		child.free()

	for i in range(menu_items.size()):
		var label = Label.new()
		label.text = "  " + menu_items[i]
		label.add_theme_font_size_override("font_size", 16)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		menu_container.add_child(label)

func _build_aesthetics() -> void:
	for child in menu_container.get_children():
		menu_container.remove_child(child)
		child.free()

	var td = ThemeManager.themes[ThemeManager.theme_order[theme_idx]]

	var header = Label.new()
	header.text = "< AESTHETICS >"
	header.add_theme_font_size_override("font_size", 14)
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_theme_color_override("font_color", _get_td().accent2)
	menu_container.add_child(header)

	var spacer = Control.new()
	spacer.custom_minimum_size = Vector2(0, 10)
	menu_container.add_child(spacer)

	var theme_name = Label.new()
	theme_name.text = "<<  " + td.label + "  >>"
	theme_name.add_theme_font_size_override("font_size", 20)
	theme_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	theme_name.add_theme_color_override("font_color", td.accent1)
	menu_container.add_child(theme_name)

	var desc = Label.new()
	desc.text = td.desc
	desc.add_theme_font_size_override("font_size", 11)
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.add_theme_color_override("font_color", td.text_dim)
	menu_container.add_child(desc)

	var spacer2 = Control.new()
	spacer2.custom_minimum_size = Vector2(0, 12)
	menu_container.add_child(spacer2)

	# Preview colors
	var preview_row = HBoxContainer.new()
	preview_row.alignment = BoxContainer.ALIGNMENT_CENTER
	for key in ["accent1", "accent2", "text", "ui_bg"]:
		var swatch = ColorRect.new()
		swatch.custom_minimum_size = Vector2(24, 12)
		swatch.color = td[key]
		preview_row.add_child(swatch)
		var gap = Control.new()
		gap.custom_minimum_size = Vector2(6, 0)
		preview_row.add_child(gap)
	menu_container.add_child(preview_row)

	var spacer3 = Control.new()
	spacer3.custom_minimum_size = Vector2(0, 14)
	menu_container.add_child(spacer3)

	var hint = Label.new()
	hint.text = "arrows to browse  |  E to select  |  ESC back"
	hint.add_theme_font_size_override("font_size", 10)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", td.text_dim)
	menu_container.add_child(hint)

func _update_selection() -> void:
	var td = _get_td()
	for i in range(menu_container.get_child_count()):
		var label = menu_container.get_child(i)
		if not label is Label:
			continue
		if i < menu_items.size():
			if i == selected:
				label.text = "> " + menu_items[i]
				label.add_theme_color_override("font_color", td.accent1)
			else:
				label.text = "  " + menu_items[i]
				label.add_theme_color_override("font_color", td.text_dim)

func _unhandled_input(event: InputEvent) -> void:
	match state:
		MenuState.MAIN:
			if event.is_action_pressed("ui_up"):
				selected = max(0, selected - 1)
				_update_selection()
				SFX.play("beep")
			elif event.is_action_pressed("ui_down"):
				selected = min(menu_items.size() - 1, selected + 1)
				_update_selection()
				SFX.play("beep")
			elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
				SFX.play("confirm")
				_select_item()

		MenuState.AESTHETICS:
			if event.is_action_pressed("ui_left"):
				theme_idx = (theme_idx - 1 + ThemeManager.theme_order.size()) % ThemeManager.theme_order.size()
				ThemeManager.set_theme(ThemeManager.theme_order[theme_idx])
				_build_aesthetics()
				_apply_theme()
			elif event.is_action_pressed("ui_right"):
				theme_idx = (theme_idx + 1) % ThemeManager.theme_order.size()
				ThemeManager.set_theme(ThemeManager.theme_order[theme_idx])
				_build_aesthetics()
				_apply_theme()
			elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or event.is_action_pressed("pause"):
				_setup_main_menu()
				_apply_theme()

func _select_item() -> void:
	var item = menu_items[selected]
	match item:
		"CONTINUE":
			SaveManager.load_game()
			var level_scene = LevelManager.get_level_scene(LevelManager.get_current_level())
			Transition.transition_to(level_scene)
		"NEW GAME":
			SaveManager.delete_save()
			Transition.transition_to("res://scenes/intro_story.tscn")
		"AESTHETICS":
			_setup_aesthetics_menu()
		"QUIT":
			get_tree().quit()

func _get_td() -> Dictionary:
	return ThemeManager.get_theme_data()

func _apply_theme() -> void:
	var td = _get_td()
	title_label.add_theme_color_override("font_color", td.accent2)
	subtitle_label.add_theme_color_override("font_color", td.accent1)
	info_label.add_theme_color_override("font_color", td.text_dim)
	border_top.color = td.accent1
	border_bot.color = td.accent2
	# BG tint
	bg.modulate = Color(td.bg.r * 3 + 0.15, td.bg.g * 3 + 0.15, td.bg.b * 3 + 0.15)
	_update_selection()

func _on_theme_changed(_name: String) -> void:
	_apply_theme()

func _process(_delta: float) -> void:
	# Minimal pulse on title
	var t = Time.get_ticks_msec() * 0.001
	var td = _get_td()
	title_label.self_modulate.a = 0.85 + 0.15 * sin(t * 1.2)
