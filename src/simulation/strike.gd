## Arrows or lightning on their way to one spot. The player sees a red circle there first.
class_name Strike
extends RefCounted

const WARNING_TIME := 0.85
const REACH := 0.85

var x := 0.0
var time := 0.0
## The archers who shot. Lightning has none.
var archers: EnemyElement
## Arrows that fall from above, shot by nobody in sight.
var from_sky := false


func _init(target_x: float, source: EnemyElement = null) -> void:
	x = target_x
	archers = source


func is_lightning() -> bool:
	return archers == null and not from_sky


func progress() -> float:
	return minf(1.0, time / WARNING_TIME)


## Returns true once it has landed.
func step(dt: float, run: RunSimulation) -> bool:
	time += dt
	if time < WARNING_TIME:
		return false
	run.report(RunEvent.LIGHTNING if is_lightning() else RunEvent.ARROWS_LANDED, Vector3(x, 0.2, -run.distance))
	var hits := 2 + ceili(run.army.size() * 0.05)
	for i in range(run.army.size() - 1, 0, -1):   # the commander, member 0, is spared
		if hits == 0:
			break
		if absf(run.army.members[i].x - x) < REACH:
			run.lose_member(i)
			hits -= 1
	return true
