extends StaticBody2D
# Readable terminal/sign in the world

@export var terminal_text: String = "..."
@export var terminal_title: String = "TERMINAL"

func _ready() -> void:
	add_to_group("terminals")

func interact() -> void:
	var dlg = get_tree().get_first_node_in_group("dialogue_ui")
	if dlg:
		dlg.show_dialogue(terminal_title, terminal_text)
