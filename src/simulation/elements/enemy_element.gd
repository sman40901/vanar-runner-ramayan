## A group of enemies, or a city door.
class_name EnemyElement
extends LevelElement

const SHOOT_EVERY := 1.05
const SHOOT_FROM := 36.0
const SHOOT_UNTIL := 7.0
const DOOR_REACH := 9.0

var data: EnemyData
## Vanaras it still takes to win.
var strength_left: int
## One entry for each enemy standing: x, offset along the road, animation phase.
var members: PackedVector3Array = []
var radius: float
var _until_shot := 0.3


func _init(item: EnemyItem, simulation: RunSimulation) -> void:
	super(item, simulation)
	data = item.enemy
	x = item.x
	strength_left = item.count * data.strength
	radius = 0.5 if data.is_door else data.spacing * sqrt(item.count)
	for i in 1 if data.is_door else item.count:
		var r := data.spacing * sqrt(i)
		var angle := i * Army.GOLDEN_ANGLE
		members.append(Vector3(clampf(x + cos(angle) * r, -3.3, 3.3), sin(angle) * r * 0.9, run.rng.randf_range(0.0, TAU)))


func is_charging() -> bool:
	return data.charge_speed > 0.0 and distance < run.distance + RunRules.WAKE_AHEAD


func step(dt: float, ahead: float) -> void:
	if run.clash:
		return
	if ahead < -6.0:
		active = false
		return
	distance -= data.charge_speed * dt
	if data.shoots_arrows and ahead > SHOOT_UNTIL and ahead < SHOOT_FROM:
		_until_shot -= dt
		if _until_shot <= 0.0:
			_until_shot = SHOOT_EVERY
			run.strikes.append(Strike.new(run.leader_x, self))
			run.report(RunEvent.ARROWS_FIRED, position(1.4))
	var side_reach := (DOOR_REACH if data.is_door else radius) + minf(2.4, 0.4 * sqrt(run.army.size())) * 0.7
	if ahead > -2.0 and ahead < 1.2 + radius and absf(run.leader_x - x) < side_reach:
		run.start_clash(self)


func take_damage(amount: int) -> void:
	strength_left = maxi(0, strength_left - amount)
	while members.size() > ceili(float(strength_left) / data.strength):
		var fallen := members[-1]
		members.remove_at(members.size() - 1)
		if not data.is_door:
			run.report(RunEvent.ENEMY_DOWN, Vector3(fallen.x, 0.5 * data.size, fallen.y - distance))
	if strength_left == 0:
		active = false
		if data.is_door:
			run.report(RunEvent.DOOR_FELL, position(2.0))


func can_be_cleared() -> bool:
	return true


func clear() -> void:
	take_damage(mini(strength_left, HanumanHelp.MAX_ENEMY_DAMAGE))
	run.report(RunEvent.TRAP_CLEARED, position(1.0))
