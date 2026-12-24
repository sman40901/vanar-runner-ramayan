## Winged rakshasas who swoop over the road and snatch vanaras.
class_name FlyerTrap
extends SwingingTrap

var count: int


func _init(item: TrapItem, simulation: RunSimulation) -> void:
	super(item, simulation, 0.8)
	count = item.flyer_count
	width = count * 1.1
	share = RunRules.FLYER_SHARE
