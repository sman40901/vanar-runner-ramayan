## The fight at the end of a boss level. The army throws stones while the boss slams the road.
class_name BossFight
extends RefCounted

const STOP_BEFORE_END := 2.0
const SINGLE_WARNING := 1.05
const DOUBLE_WARNING := 1.15

var data: BossData
var health := 1.0
## Middle of each red area. Empty while the boss rests.
var danger_xs: PackedFloat32Array = []
var danger_width := 0.0
var danger_time_left := 0.0
var _until_blow := 1.6
var _blows := 0


func _init(boss: BossData) -> void:
	data = boss


func is_striking() -> bool:
	return not danger_xs.is_empty()


## True while a hiding boss can't be seen.
func is_hidden() -> bool:
	return data.hides and not is_striking() and _blows > 0 and _until_blow < data.rest - 0.35


func step(dt: float, run: RunSimulation) -> void:
	health -= dt * (0.02 + run.army.size() / 95.0 / 13.0) / data.toughness
	_until_blow -= dt
	if not is_striking() and _until_blow <= 0.0:
		_aim(run.leader_x)
	if is_striking():
		danger_time_left -= dt
		if danger_time_left <= 0.0:
			_land(run)
	if health <= 0.0 and run.phase == RunSimulation.Phase.RUNNING:
		run.win()


func _aim(leader_x: float) -> void:
	_blows += 1
	if data.double_strike_every > 0 and _blows % data.double_strike_every == 0:
		danger_xs = [-2.45, 2.45]
		danger_width = 2.1
		danger_time_left = DOUBLE_WARNING
	else:
		danger_xs = [clampf(leader_x, -2.1, 2.1)]
		danger_width = 2.7
		danger_time_left = SINGLE_WARNING


func _land(run: RunSimulation) -> void:
	var hits := ceili(run.army.size() * 0.28) + 1
	for x in danger_xs:
		run.report(RunEvent.BOSS_BLOW, Vector3(x, 0.2, -run.distance))
	for i in range(run.army.size() - 1, -1, -1):
		if hits == 0:
			break
		for x in danger_xs:
			if absf(run.army.members[i].x - x) < danger_width / 2.0:
				run.lose_member(i)
				hits -= 1
				break
	danger_xs = []
	_until_blow = data.rest
	if run.army.size() == 0:
		run.fail("%s broke through" % data.display_name, "Move out of the red area before his fist lands.")
