## Slides from side to side across the road.
class_name SwingingTrap
extends TrapElement

var _reach: float
var _speed: float


func _init(item: TrapItem, simulation: RunSimulation, depth: float) -> void:
	super(item, simulation, depth)
	_reach = item.reach
	_speed = item.swing_speed


func step(dt: float, ahead: float) -> void:
	x = sin(run.time * _speed) * _reach
	super(dt, ahead)
