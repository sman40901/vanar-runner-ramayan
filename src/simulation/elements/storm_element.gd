class_name StormElement
extends LevelElement

const STRIKE_EVERY := 1.25

var _until_strike := 0.0


func _init(item: StormItem, simulation: RunSimulation) -> void:
	super(item, simulation)
	length = item.length


func step(dt: float, ahead: float) -> void:
	if ahead >= 0.0 or -ahead >= length or run.gap_at(run.distance, 3.0):
		return
	_until_strike -= dt
	if _until_strike <= 0.0:
		_until_strike = STRIKE_EVERY
		run.strikes.append(Strike.new(run.leader_x))
