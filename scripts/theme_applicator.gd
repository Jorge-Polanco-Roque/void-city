extends CanvasModulate

func _ready() -> void:
	_apply()
	ThemeManager.theme_changed.connect(_on_theme_changed)

func _on_theme_changed(_name: String) -> void:
	_apply()

func _apply() -> void:
	var td = ThemeManager.get_theme_data()
	color = td.canvas_mod
