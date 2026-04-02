extends CanvasLayer

@onready var panel: PanelContainer = $Panel
@onready var name_label: Label = $Panel/MarginContainer/VBoxContainer/NameLabel
@onready var text_label: Label = $Panel/MarginContainer/VBoxContainer/TextLabel
@onready var hint_label: Label = $Panel/MarginContainer/VBoxContainer/HintLabel

var is_visible: bool = false
var char_index: int = 0
var full_text: String = ""
var text_speed: float = 0.025
var text_timer: float = 0.0
var on_close_callback: Callable

func _ready() -> void:
	add_to_group("dialogue_ui")
	panel.visible = false
	_apply_theme()
	ThemeManager.theme_changed.connect(func(_n): _apply_theme())

func _apply_theme() -> void:
	var td = ThemeManager.get_theme_data()
	var style = StyleBoxFlat.new()
	style.bg_color = td.ui_bg
	style.border_color = td.ui_border
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", style)
	name_label.add_theme_color_override("font_color", td.npc_name)
	text_label.add_theme_color_override("font_color", td.text)
	hint_label.add_theme_color_override("font_color", td.text_dim)

func _process(delta: float) -> void:
	if not is_visible:
		return
	if char_index < full_text.length():
		text_timer -= delta
		if text_timer <= 0:
			char_index += 1
			text_label.text = full_text.substr(0, char_index)
			text_timer = text_speed
			if char_index % 3 == 0:
				SFX.play("type")
		hint_label.text = ""
	else:
		hint_label.text = "[ E ] dismiss"

func _unhandled_input(event: InputEvent) -> void:
	if not is_visible:
		return
	if event.is_action_pressed("interact"):
		if char_index < full_text.length():
			char_index = full_text.length()
			text_label.text = full_text
		else:
			hide_dialogue()

func show_dialogue(speaker: String, text: String) -> void:
	on_close_callback = Callable()
	_show(speaker, text)

func show_dialogue_with_callback(speaker: String, text: String, callback: Callable) -> void:
	on_close_callback = callback
	_show(speaker, text)

func _show(speaker: String, text: String) -> void:
	full_text = text
	char_index = 0
	text_timer = 0.0
	name_label.text = speaker
	text_label.text = ""
	hint_label.text = ""
	panel.visible = true
	is_visible = true

func hide_dialogue() -> void:
	panel.visible = false
	is_visible = false
	var had_callback = on_close_callback.is_valid()
	var cb = on_close_callback
	on_close_callback = Callable()
	if had_callback:
		cb.call()
	else:
		for npc in get_tree().get_nodes_in_group("npcs"):
			if npc.has_method("end_dialogue"):
				npc.end_dialogue()
