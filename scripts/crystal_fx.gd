extends Sprite2D
# Glowing crystal with color shift

@export var glow_speed: float = 1.5

func _process(_delta: float) -> void:
	var t = Time.get_ticks_msec() * 0.001
	var r = 0.7 + 0.3 * sin(t * glow_speed)
	var b = 0.8 + 0.2 * cos(t * glow_speed * 0.7)
	modulate = Color(r, 0.4, b, 0.8 + 0.2 * sin(t * 2.0))
