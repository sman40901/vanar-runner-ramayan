class_name CageElement
extends LevelElement

var count: int


func _init(item: CageItem, simulation: RunSimulation) -> void:
	super(item, simulation)
	x = item.x
	count = item.count


func step(_dt: float, ahead: float) -> void:
	var reach := 1.1 + minf(1.5, 0.3 * sqrt(run.army.size())) * 0.7
	if ahead <= 0.6 and ahead > -1.5 and absf(run.leader_x - x) < reach:
		active = false
		run.army.add(count, run.leader_x)
		run.report(RunEvent.CAGE_OPENED, position(0.8))
