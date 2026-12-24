## Turns touch, mouse, keys and gamepad into a steering position. It knows nothing about the army.
class_name SteeringInput
extends Node

signal steered_to(x: float)

const KEY_SPEED := 9.0
## Dragging across this share of the screen crosses the whole road.
const DRAG_METRES := 9.5
const WIDEST_DRAG_AREA := 720.0

var enabled := false
var x := 0.0
var _dragging := false


func reset() -> void:
	x = 0.0
	_dragging = false


func _unhandled_input(event: InputEvent) -> void:
	if not enabled:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:   # touches arrive as mouse events too
		_dragging = event.pressed
	elif event is InputEventMouseMotion and _dragging:
		var width := minf(get_viewport().get_visible_rect().size.x, WIDEST_DRAG_AREA)
		_move(event.relative.x / width * DRAG_METRES)


func _process(delta: float) -> void:
	if enabled:
		var direction := Input.get_axis(&"steer_left", &"steer_right")
		if direction:
			_move(direction * KEY_SPEED * delta)


func _move(amount: float) -> void:
	x = clampf(x + amount, -RunRules.STEER_LIMIT, RunRules.STEER_LIMIT)
	steered_to.emit(x)
