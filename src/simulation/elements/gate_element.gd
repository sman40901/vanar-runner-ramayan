## Number gates. The commander's position decides which lane counts.
class_name GateElement
extends LevelElement

const SWAP_EVERY := 0.95
## The lanes stop changing here, so the player always has time to react.
const LAST_SWAP_AHEAD := 10.0

var lanes: PackedStringArray
var swaps_sides: bool
## Lane that was taken, or -1.
var taken := -1
var _swap_timer := 0.0


func _init(item: GateItem, simulation: RunSimulation) -> void:
	super(item, simulation)
	lanes = item.lanes.duplicate()
	swaps_sides = item.swaps_sides


func lane_width() -> float:
	return RunRules.ROAD_HALF_WIDTH * 2.0 / lanes.size()


func lane_center(index: int) -> float:
	return -RunRules.ROAD_HALF_WIDTH + lane_width() * (index + 0.5)


func step(dt: float, ahead: float) -> void:
	if swaps_sides and ahead > LAST_SWAP_AHEAD:
		_swap_timer += dt
		if _swap_timer > SWAP_EVERY:
			_swap()
	if ahead <= 0.0:
		_take()


func _swap() -> void:
	_swap_timer = 0.0
	var last := lanes.size() - 1
	var first_rule := lanes[0]
	lanes[0] = lanes[last]
	lanes[last] = first_rule
	run.report(RunEvent.GATE_SWAPPED, position(2.9))


func _take() -> void:
	active = false
	taken = clampi(floori((run.leader_x + RunRules.ROAD_HALF_WIDTH) / lane_width()), 0, lanes.size() - 1)
	var before := run.army.size()
	var change := maxi(1, GateRule.apply(lanes[taken], before)) - before   # the commander never leaves
	if change > 0:
		run.army.add(change, run.leader_x)
		run.report(RunEvent.GATE_GOOD, Vector3(run.leader_x, 1.0, -distance))
	else:
		for i in -change:
			run.lose_member(run.army.size() - 1)
		run.report(RunEvent.GATE_BAD, Vector3(run.leader_x, 1.0, -distance))
