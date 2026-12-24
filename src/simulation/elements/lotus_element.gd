class_name LotusElement
extends LevelElement


func _init(item: LotusItem, simulation: RunSimulation) -> void:
	super(item, simulation)
	x = item.x


func step(_dt: float, ahead: float) -> void:
	if absf(ahead) < 1.0 and absf(run.leader_x - x) < 1.7:
		active = false
		run.hanuman.start()
		run.report(RunEvent.LOTUS_TAKEN, position(0.8))
		run.tip_requested.emit("Jai Bajrangbali!", 2.0)
