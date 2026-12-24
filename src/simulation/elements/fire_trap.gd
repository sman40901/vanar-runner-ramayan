## A pit whose fire burns for half of every cycle.
class_name FireTrap
extends TrapElement

const CYCLE := 2.4

var _offset: float


func _init(item: TrapItem, simulation: RunSimulation, depth: float) -> void:
	super(item, simulation, depth)
	_offset = item.fire_offset


## 1 while it burns, a small warning flame just before, otherwise 0.
func flame_height() -> float:
	var moment := fmod(run.time / CYCLE + _offset, 1.0)
	return 1.0 if moment < 0.5 else (0.15 if moment > 0.9 else 0.0)


func step(_dt: float, _ahead: float) -> void:
	if flame_height() == 1.0:
		touch_army()
