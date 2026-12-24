## One run through one level, as pure rules: no nodes, no pictures, no sound.
## The presentation layer reads this state every frame and listens to its signals, so a whole level can also be
## played by a test without opening a window.
class_name RunSimulation
extends RefCounted

signal happened(event: StringName, position: Vector3)
signal tip_requested(text: String, seconds: float)
signal finished(won: bool, title: String, text: String)

enum Phase { RUNNING, WON, LOST }

var level: LevelData
var phase := Phase.RUNNING
var army: Army
var elements: Array[LevelElement] = []
var strikes: Array[Strike] = []
var hanuman := HanumanHelp.new()
var clash: Clash
var boss: BossFight
var rng := RandomNumberGenerator.new()

## Metres run so far. The world lies along -Z, so the army is at z = -distance.
var distance := 0.0
var leader_x := 0.0
## Where the player wants the army to be.
var target_x := 0.0
var time := 0.0
var time_since_end := 0.0


func _init(level_data: LevelData, random_seed := 0) -> void:
	level = level_data
	if random_seed:
		rng.seed = random_seed
	else:
		rng.randomize()
	army = Army.new(rng)
	army.add(level.starting_vanaras, 0.0)
	for item in level.items:
		elements.append(ElementFactory.create(item, self))


func steer_to(x: float) -> void:
	target_x = clampf(x, -RunRules.STEER_LIMIT, RunRules.STEER_LIMIT)


func step(dt: float) -> void:
	time += dt
	if phase == Phase.RUNNING:
		_step_running(dt)
	else:
		time_since_end += dt
		if phase == Phase.WON and not level.boss and time_since_end < 1.0:
			distance += level.speed * 0.5 * dt * (1.0 - time_since_end)
	army.step(dt, leader_x, gap_at(distance, 1.0) != null, clash)


## Breaks the links between the run and its elements, so the memory is freed.
func dispose() -> void:
	elements.clear()
	strikes.clear()
	clash = null
	boss = null


func progress() -> float:
	return clampf(distance / level.length, 0.0, 1.0)


## The gap the army is on, or null.
func gap_at(at: float, margin: float) -> GapElement:
	for element in elements:
		var gap := element as GapElement
		if gap and at > gap.distance - margin and at < gap.distance + gap.rows + margin:
			return gap
	return null


func lose_member(index: int) -> void:
	var member := army.remove_at(index)
	report(RunEvent.VANARA_LOST, Vector3(member.x, 0.4, member.z - distance))


func report(event: StringName, position: Vector3) -> void:
	happened.emit(event, position)


func start_clash(enemy: EnemyElement) -> void:
	clash = Clash.new(enemy, army.size())


func win() -> void:
	_finish(Phase.WON, level.win_text, "")


func fail(title: String, text: String) -> void:
	_finish(Phase.LOST, title, text)


func _finish(result: Phase, title: String, text: String) -> void:
	if phase != Phase.RUNNING:
		return
	phase = result
	time_since_end = 0.0
	finished.emit(result == Phase.WON, title, text)


func _step_running(dt: float) -> void:
	_steer(dt)
	if clash:
		_step_clash(dt)
	elif not boss:
		distance += level.speed * dt
	for element in elements:
		var ahead := element.distance - distance
		if element.active and ahead <= RunRules.WAKE_AHEAD and ahead >= -element.length - RunRules.SLEEP_BEHIND:
			element.step(dt, ahead)
		if phase != Phase.RUNNING:
			return
	for i in range(strikes.size() - 1, -1, -1):
		if strikes[i].step(dt, self):
			strikes.remove_at(i)
	hanuman.step(dt, self)
	_check_end(dt)


func _steer(dt: float) -> void:
	var limit := (RunRules.STEER_SPEED_ON_BRIDGE if gap_at(distance, 0.0) else RunRules.STEER_SPEED) * dt
	leader_x += clampf((target_x - leader_x) * minf(1.0, dt * 14.0), -limit, limit)


func _step_clash(dt: float) -> void:
	var enemy := clash.enemy
	var beaten := clash.step(dt, self)
	if army.size() == 0:
		fail("The door held" if enemy.data.is_door else "The rakshasas held the road", "The number above shows how many vanaras it takes to win.")
	elif beaten or not enemy.active:
		clash = null
		report(RunEvent.CLASH_WON, Vector3(enemy.x, 0.6, -enemy.distance))


func _check_end(dt: float) -> void:
	if level.boss:
		if not boss and distance >= level.length - BossFight.STOP_BEFORE_END:
			distance = level.length - BossFight.STOP_BEFORE_END
			boss = BossFight.new(level.boss)
			tip_requested.emit("Stay out of the red until Ram arrives!", 2.4)
		if boss:
			boss.step(dt, self)
	elif distance >= level.length - RunRules.FINISH_MARGIN:
		win()
