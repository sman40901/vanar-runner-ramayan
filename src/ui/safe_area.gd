## Keeps its children clear of the camera cut-out and rounded corners of a phone.
class_name SafeArea
extends MarginContainer

const EDGE := 16


func _ready() -> void:
	get_viewport().size_changed.connect(_fit)
	_fit()


func _fit() -> void:
	var margins := {"left": EDGE, "top": EDGE, "right": EDGE, "bottom": EDGE}
	if OS.has_feature("mobile"):
		var window := Vector2(DisplayServer.window_get_size())
		var safe := DisplayServer.get_display_safe_area()
		var scale_down := get_viewport_rect().size.x / maxf(window.x, 1.0)
		margins.left += roundi(safe.position.x * scale_down)
		margins.top += roundi(safe.position.y * scale_down)
		margins.right += roundi(maxf(0.0, window.x - safe.end.x) * scale_down)
	for side: String in margins:
		add_theme_constant_override("margin_" + side, margins[side])
