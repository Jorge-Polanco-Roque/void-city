extends Sprite2D
# Pulsing/rotating portal effect

@export var pulse_speed: float = 2.0
@export var pulse_amount: float = 0.15
@export var rotate_speed: float = 0.5
@export var base_scale: float = 5.0

func _process(delta: float) -> void:
	var t = Time.get_ticks_msec() * 0.001
	var s = base_scale + sin(t * pulse_speed) * pulse_amount * base_scale
	scale = Vector2(s, s)
	rotation += rotate_speed * delta
	modulate.a = 0.7 + 0.3 * sin(t * 1.5)
