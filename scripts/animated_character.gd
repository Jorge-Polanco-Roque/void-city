extends Sprite2D
# Spritesheet-based walk animation
# Expects a horizontal spritesheet with 4 frames (128x32 for 32px chars)
# Frame 0: idle, Frame 1: walk left step, Frame 2: idle2, Frame 3: walk right step

@export var frame_count: int = 4
@export var anim_speed: float = 8.0

var current_frame: int = 0
var anim_timer: float = 0.0
var is_walking: bool = false

func _ready() -> void:
	hframes = frame_count
	frame = 0

func _process(delta: float) -> void:
	if is_walking:
		anim_timer += delta * anim_speed
		# Cycle through frames 0-1-2-3
		current_frame = int(anim_timer) % frame_count
		frame = current_frame
	else:
		frame = 0
		anim_timer = 0.0

func set_walking(walking: bool) -> void:
	is_walking = walking
