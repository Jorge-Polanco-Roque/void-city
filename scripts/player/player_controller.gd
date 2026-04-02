extends CharacterBody2D

@export var speed: float = 150.0
@export var sprint_speed: float = 250.0

var facing := Vector2.DOWN
var is_moving := false

@onready var sprite: Sprite2D = $Sprite
@onready var interaction_area: Area2D = $InteractionArea

func _ready() -> void:
	add_to_group("player")
	var data = SaveManager.load_game()
	if data.size() > 0:
		position = Vector2(data.get("player_position_x", 600.0), data.get("player_position_y", 500.0))
	# Fade in on level start
	if Transition:
		Transition.fade_in(0.5)

func _physics_process(_delta: float) -> void:
	var input_velocity = Vector2.ZERO
	var current_speed = speed

	if Input.is_action_pressed("sprint"):
		current_speed = sprint_speed

	if Input.is_action_pressed("ui_right"):
		input_velocity.x += 1
		facing = Vector2.RIGHT
	elif Input.is_action_pressed("ui_left"):
		input_velocity.x -= 1
		facing = Vector2.LEFT

	if Input.is_action_pressed("ui_down"):
		input_velocity.y += 1
		facing = Vector2.DOWN
	elif Input.is_action_pressed("ui_up"):
		input_velocity.y -= 1
		facing = Vector2.UP

	is_moving = input_velocity != Vector2.ZERO
	velocity = input_velocity.normalized() * current_speed

	if input_velocity.x < 0:
		sprite.flip_h = true
	elif input_velocity.x > 0:
		sprite.flip_h = false

	# Drive walk animation
	if sprite.has_method("set_walking"):
		sprite.set_walking(is_moving)

	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		try_interact()

func try_interact() -> void:
	var bodies = interaction_area.get_overlapping_bodies()
	# Prioritize NPCs (CharacterBody2D) over static objects (StaticBody2D)
	var npcs := []
	var statics := []
	for body in bodies:
		if body == self:
			continue
		if body.has_method("interact"):
			if body is CharacterBody2D:
				npcs.append(body)
			else:
				statics.append(body)
	# Interact with closest NPC first, then closest static
	var target: Node = null
	var best_dist := 9999.0
	for npc in npcs:
		var d = global_position.distance_to(npc.global_position)
		if d < best_dist:
			best_dist = d
			target = npc
	if not target:
		for s in statics:
			var d = global_position.distance_to(s.global_position)
			if d < best_dist:
				best_dist = d
				target = s
	if target:
		target.interact()
