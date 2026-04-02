extends Control

var pages := [
	"[CLASSIFIED TRANSMISSION — VOID CITY ARCHIVES]\n[DATE: 2089.11.03]\n[STATUS: EMERGENCY]",
	"Three months ago, the sky above Void City\ntore open like wet paper.\n\nPortals — violet, pulsing, wrong —\nappeared at every intersection.",
	"The signal came first. A low hum\nthat crept into every device,\nevery neural implant, every dream.\n\nPeople started hearing whispers.",
	"MegaCorp denied everything.\nBut their satellites had already\ndetected the source:\n\na frequency from OUTSIDE our dimension.",
	"They sent a team through the largest portal.\nNone came back.\n\nExcept one. A runner named Satoshi.\nHe walked out three days later,\neyes glowing, speaking in static.",
	"The entity that followed him back\nhas no body. It IS the signal.\nIt feeds on forgotten names\nand corrupted data.\n\nThe locals call it many things.",
	"But it has a true name —\nbroken into five fragments,\nscattered across the minds\nof those who survived.\n\nFind the fragments. Speak the name.\nFree Satoshi. Close the rift.",
	"You are the last runner\nVoid City has left.\n\n\n[TRANSMISSION ENDS]",
]

var current_page: int = 0
var char_index: int = 0
var text_timer: float = 0.0
var text_speed: float = 0.02
var page_complete: bool = false

@onready var text_label: Label = $CenterContainer/VBoxContainer/TextLabel
@onready var hint_label: Label = $CenterContainer/VBoxContainer/HintLabel
@onready var progress_label: Label = $ProgressLabel

func _ready() -> void:
	_show_page()

func _process(delta: float) -> void:
	if page_complete:
		return
	text_timer -= delta
	if text_timer <= 0 and char_index < pages[current_page].length():
		char_index += 1
		text_label.text = pages[current_page].substr(0, char_index)
		text_timer = text_speed
	elif char_index >= pages[current_page].length():
		page_complete = true
		if current_page < pages.size() - 1:
			hint_label.text = "[E] continue"
		else:
			hint_label.text = "[E] begin"

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		if not page_complete:
			# Skip typewriter
			char_index = pages[current_page].length()
			text_label.text = pages[current_page]
			page_complete = true
			if current_page < pages.size() - 1:
				hint_label.text = "[E] continue"
			else:
				hint_label.text = "[E] begin"
		else:
			current_page += 1
			if current_page >= pages.size():
				Transition.transition_to("res://scenes/village.tscn")
			else:
				_show_page()

func _show_page() -> void:
	char_index = 0
	text_timer = 0.0
	page_complete = false
	text_label.text = ""
	hint_label.text = ""
	progress_label.text = "%d / %d" % [current_page + 1, pages.size()]
