extends CanvasLayer
# Chat UI for the Philosopher NPC conversation

@onready var panel: PanelContainer = $Panel
@onready var messages_container: VBoxContainer = $Panel/VBox/ScrollContainer/Messages
@onready var input_field: LineEdit = $Panel/VBox/InputRow/InputField
@onready var send_button: Button = $Panel/VBox/InputRow/SendButton
@onready var status_label: Label = $Panel/VBox/StatusLabel
@onready var scroll: ScrollContainer = $Panel/VBox/ScrollContainer

var is_open: bool = false
var current_npc: Node = null
var npc_name: String = ""
var messages_left: int = 5

func _ready() -> void:
	add_to_group("chat_ui")
	process_mode = Node.PROCESS_MODE_ALWAYS
	panel.visible = false
	send_button.pressed.connect(_on_send)
	input_field.text_submitted.connect(_on_text_submitted)

func open_chat(speaker: String, remaining: int, npc: Node) -> void:
	npc_name = speaker
	messages_left = remaining
	current_npc = npc
	is_open = true
	panel.visible = true
	get_tree().paused = true
	process_mode = Node.PROCESS_MODE_ALWAYS

	# Clear old messages
	for child in messages_container.get_children():
		messages_container.remove_child(child)
		child.free()

	_add_message(npc_name, "Ah, a visitor. I am %s, seeker of truth.\nWhat wisdom — or folly — do you bring?" % npc_name, false)
	_update_status()
	input_field.text = ""
	input_field.editable = true
	send_button.disabled = false
	input_field.grab_focus()

func _update_status() -> void:
	if messages_left > 0:
		status_label.text = "Messages remaining: %d / 5" % messages_left
		var td = ThemeManager.get_theme_data()
		status_label.add_theme_color_override("font_color", td.text_dim)
	else:
		status_label.text = "No messages left"

func _on_send() -> void:
	_submit_message()

func _on_text_submitted(_text: String) -> void:
	_submit_message()

func _submit_message() -> void:
	if messages_left <= 0 or not current_npc:
		return
	var text = input_field.text.strip_edges()
	if text == "":
		return
	input_field.text = ""
	_add_message("YOU", text, true)
	messages_left -= 1
	_update_status()
	input_field.editable = false
	send_button.disabled = true
	SFX.play("confirm")
	current_npc.receive_player_message(text)

func show_thinking() -> void:
	_add_message(npc_name, "...", false)

func show_npc_message(text: String) -> void:
	# Remove the "..." thinking message
	var children = messages_container.get_children()
	if children.size() > 0:
		var last = children[children.size() - 1]
		if last is Label and "..." in last.text:
			messages_container.remove_child(last)
			last.free()
	_add_message(npc_name, text, false)
	input_field.editable = true
	send_button.disabled = false
	if messages_left > 0:
		input_field.grab_focus()
	# Scroll to bottom
	await get_tree().process_frame
	scroll.scroll_vertical = scroll.get_v_scroll_bar().max_value

func show_convinced() -> void:
	status_label.text = "The Philosopher has been CONVINCED!"
	var td = ThemeManager.get_theme_data()
	status_label.add_theme_color_override("font_color", td.accent1)
	input_field.editable = false
	send_button.disabled = true
	SFX.play("victory")
	# Auto close after delay
	await get_tree().create_timer(4.0).timeout
	_close()

func show_failed() -> void:
	status_label.text = "The Philosopher remains unconvinced..."
	var td = ThemeManager.get_theme_data()
	status_label.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
	input_field.editable = false
	send_button.disabled = true
	SFX.play("error")
	await get_tree().create_timer(3.0).timeout
	_close()

func _add_message(speaker: String, text: String, is_player: bool) -> void:
	var td = ThemeManager.get_theme_data()
	var label = Label.new()
	label.text = speaker + ": " + text
	label.add_theme_font_size_override("font_size", 12)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if is_player:
		label.add_theme_color_override("font_color", td.accent1)
	else:
		label.add_theme_color_override("font_color", td.text)
	messages_container.add_child(label)

func _close() -> void:
	is_open = false
	panel.visible = false
	input_field.editable = true
	send_button.disabled = false
	input_field.text = ""
	get_tree().paused = false
	if current_npc and current_npc.has_method("close_chat"):
		current_npc.close_chat()
	current_npc = null

func _unhandled_input(event: InputEvent) -> void:
	if not is_open:
		return
	if event.is_action_pressed("pause"):
		_close()
		get_viewport().set_input_as_handled()
