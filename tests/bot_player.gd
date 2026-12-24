## Plays a run the way a person would: it looks ahead, reacts late, aims a little wrong and sometimes misjudges.
class_name BotPlayer
extends RefCounted

const SKILLS := {
	"beginner": {"delay": 0.45, "mistakes": 0.35, "wobble": 0.8, "sight": 16.0},
	"average": {"delay": 0.28, "mistakes": 0.15, "wobble": 0.45, "sight": 20.0},
	"careful": {"delay": 0.16, "mistakes": 0.03, "wobble": 0.2, "sight": 24.0},
}
const THINK_EVERY := 0.12

var _skill: Dictionary
var _rng := RandomNumberGenerator.new()
var _until_thought := 0.0
var _queue: Array[Vector2] = []   # x = when to act, y = where to steer
var _plans := {}


func _init(skill: String, random_seed: int) -> void:
	_skill = SKILLS[skill]
	_rng.seed = random_seed


## Plays a whole level and returns the finished run.
static func play(level: LevelData, skill: String, random_seed: int, dt := 1.0 / 60.0) -> RunSimulation:
	var run := RunSimulation.new(level, random_seed)
	var bot := BotPlayer.new(skill, random_seed)
	while run.phase == RunSimulation.Phase.RUNNING and run.time < 120.0:
		bot.think(run, dt)
		run.step(dt)
	return run


func think(run: RunSimulation, dt: float) -> void:
	_until_thought -= dt
	if _until_thought <= 0.0:
		_until_thought = THINK_EVERY
		var goal := _choose(run)
		if is_finite(goal):
			_queue.append(Vector2(run.time + _skill.delay, goal))
	while _queue and _queue[0].x <= run.time:
		run.steer_to(_queue.pop_front().y)


## Every situation is judged once, so a mistake is kept to the end.
func _plan(key: Variant) -> Dictionary:
	if key not in _plans:
		_plans[key] = {"wrong": _rng.randf() < _skill.mistakes, "wobble": _rng.randf_range(-1.0, 1.0) * _skill.wobble}
	return _plans[key]


func _choose(run: RunSimulation) -> float:
	if run.boss:
		if not run.boss.is_striking():
			return NAN
		var plan := _plan(run.boss.danger_xs)
		var at := run.boss.danger_xs[0]
		if run.boss.danger_xs.size() > 1:
			return plan.wobble
		return run.leader_x if plan.wrong else (at - 3.2 if at > 0.0 else at + 3.2) + plan.wobble
	if run.strikes and _rng.randf() > _skill.mistakes:
		return run.leader_x + (-1.6 if run.strikes[0].x > 0.0 else 1.6)
	var gap := run.gap_at(run.distance, 0.0)
	if not gap:
		gap = run.gap_at(run.distance + 5.0, 0.0)
	if gap:
		var plan := _plan(gap)
		var along := run.distance - gap.distance
		for island in gap.islands:
			if along + 6.0 >= island.start and along + 2.6 < island.start + island.length:
				return plan.wobble if plan.wrong else island.x + plan.wobble
		return plan.wobble
	var next := _next_element(run)
	return _steer_for(next, run) if next else NAN


func _next_element(run: RunSimulation) -> LevelElement:
	var best: LevelElement = null
	for element in run.elements:
		if not element.active or element is TipElement or element is GapElement or element is StormElement:
			continue
		if element.distance > run.distance - 1.0 and element.distance < run.distance + _skill.sight and (not best or element.distance < best.distance):
			best = element
	return best


func _steer_for(element: LevelElement, run: RunSimulation) -> float:
	var plan := _plan(element)
	if element is GateElement:
		var order := range(element.lanes.size())
		order.sort_custom(func(a: int, b: int) -> bool: return GateRule.apply(element.lanes[a], run.army.size()) > GateRule.apply(element.lanes[b], run.army.size()))
		return element.lane_center(order[1 if plan.wrong else 0]) + plan.wobble
	if element is CageElement or element is LotusElement:
		return (0.0 if plan.wrong else element.x) + plan.wobble
	if element is EnemyElement:
		var dodge := -2.8 if element.x > 1.0 else (2.8 if element.x < -1.0 else 0.0)
		return (element.x if plan.wrong else dodge) + plan.wobble
	if plan.wrong:
		return run.leader_x
	var away := -2.6 if element.x > 0.2 else (2.6 if element.x < -0.2 else (2.7 if run.leader_x > 0.0 else -2.7))
	return away + plan.wobble
