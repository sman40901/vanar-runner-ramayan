## Hanuman's flight along the road. He sweeps away the traps and enemies he passes.
class_name HanumanHelp
extends RefCounted

const FLIGHT_TIME := 2.4
const FLIGHT_LENGTH := 46.0
const MAX_ENEMY_DAMAGE := 30

var time_left := 0.0


func start() -> void:
	time_left = FLIGHT_TIME


func is_flying() -> bool:
	return time_left > 0.0


func progress() -> float:
	return 1.0 - maxf(0.0, time_left) / FLIGHT_TIME


func step(dt: float, run: RunSimulation) -> void:
	if not is_flying():
		return
	time_left -= dt
	var at := run.distance - 6.0 + progress() * FLIGHT_LENGTH
	for element in run.elements:
		if element.active and element.can_be_cleared() and absf(element.distance - at) < 3.0:
			element.clear()
