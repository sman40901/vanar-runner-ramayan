## Knocks out vanaras who touch it. Standing rocks use this as it is; other traps add how they move.
class_name TrapElement
extends LevelElement

var kind: TrapItem.Kind
var width: float
var half_depth: float
## The share of the army it may take. One trap never takes more than about a third.
var share := RunRules.TRAP_SHARE
var _may_take := -1


func _init(item: TrapItem, simulation: RunSimulation, depth: float) -> void:
	super(item, simulation)
	kind = item.kind
	x = item.x
	width = item.width
	half_depth = depth


func step(_dt: float, _ahead: float) -> void:
	touch_army()


func can_be_cleared() -> bool:
	return true


func touch_army() -> void:
	var army := run.army
	if _may_take < 0:
		_may_take = ceili(army.size() * share) + 3
	var hit := false
	for i in range(army.size() - 1, -1, -1):
		var member := army.members[i]
		var touching := absf(run.distance - member.z - distance) < half_depth and absf(member.x - x) < width / 2.0 + 0.12
		if not touching or _may_take == 0 or army.size() <= run.level.protected_vanaras:
			continue
		if i == 0 and army.size() > 1:   # the commander is the last to fall
			continue
		run.lose_member(i)
		_may_take -= 1
		hit = true
	if hit:
		run.report(RunEvent.TRAP_HIT, position(0.5))
		if army.size() == 0:
			run.fail("The army scattered", "Steer around traps and winged rakshasas.")
