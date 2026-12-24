## The vanaras: how many there are and where each one runs. Member 0 is the commander.
class_name Army
extends RefCounted

class Member:
	var x := 0.0
	## Metres behind (+) or ahead of (-) the army's centre.
	var z := 0.0
	var phase := 0.0
	var tint := 1.0

const MAX_SIZE := 240
const SPACING := 0.41
const GOLDEN_ANGLE := 2.4
const EDGE := RunRules.ROAD_HALF_WIDTH - 0.2

var members: Array[Member] = []
var _rng: RandomNumberGenerator


func _init(rng: RandomNumberGenerator) -> void:
	_rng = rng


func size() -> int:
	return members.size()


func radius() -> float:
	return SPACING * sqrt(members.size())


func add(count: int, around_x: float) -> void:
	for i in mini(count, MAX_SIZE - members.size()):
		var member := Member.new()
		member.x = around_x + _rng.randf_range(-0.8, 0.8)
		member.z = _rng.randf_range(-0.6, 1.2)
		member.phase = _rng.randf_range(0.0, TAU)
		member.tint = _rng.randf_range(0.75, 1.3)
		members.append(member)


func remove_at(index: int) -> Member:
	return members.pop_at(index)


## Moves everyone towards their place in a round formation that squeezes on narrow ground.
func step(dt: float, center_x: float, narrow: bool, clash: Clash) -> void:
	var spread := radius()
	var squeeze := minf(1.0, (1.55 if narrow else 2.5) / maxf(spread, 0.01))
	var stretch := minf(1.7, 1.0 / squeeze)
	var ease_in := 1.0 - exp(-dt * 9.0)
	for i in members.size():
		var member := members[i]
		var r := SPACING * sqrt(i)
		var angle := i * GOLDEN_ANGLE
		var goal_x := center_x + cos(angle) * r * squeeze
		var goal_z := sin(angle) * r * stretch + (spread * stretch * 0.55 if i > 0 else -0.35)
		if clash and i > 0:   # rush at the enemy
			goal_z -= 1.8 + spread * stretch * 0.6
			goal_x = goal_x * 0.6 + clash.enemy.x * 0.4
		member.x += (clampf(goal_x, -EDGE, EDGE) - member.x) * ease_in
		member.z += (goal_z - member.z) * ease_in
		member.phase += dt * 13.0
