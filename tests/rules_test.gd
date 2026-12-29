## Checks the rules of the game and the level files, without opening a window.
## Run:  godot --headless --path . -s tests/rules_test.gd
extends SceneTree

var _failures := 0


func _init() -> void:
	_test_gates()
	_test_army()
	_test_levels()
	_test_level_files()
	print("ALL RULES HOLD" if _failures == 0 else "%d RULES BROKEN" % _failures)
	quit(_failures)


func _test_gates() -> void:
	_expect(GateRule.apply("+5", 3) == 8, "+5 adds")
	_expect(GateRule.apply("-8", 20) == 12, "-8 takes away")
	_expect(GateRule.apply("x2", 7) == 14, "x2 doubles")
	_expect(not GateRule.is_good("-1") and GateRule.is_good("x2"), "only minus gates are bad")


func _test_army() -> void:
	var run := _run_with(_gate(["-50", "-50"]))
	_play(run)
	_expect(run.army.size() == 1, "a minus gate never takes the commander")
	run = _run_with(_gate(["+500", "+500"]))
	_play(run)
	_expect(run.army.size() == Army.MAX_SIZE, "the army stops growing at its limit")
	var enemy := EnemyItem.new()
	enemy.distance = 30.0
	enemy.enemy = load("res://data/enemies/giant.tres")
	enemy.count = 2
	run = _run_with(enemy, 20)
	_play(run)
	_expect(run.army.size() == 8, "two giants cost twelve vanaras")
	var gap := GapItem.new()
	gap.distance = 30.0
	gap.rows = 10
	run = _run_with(gap, 15)
	_play(run)
	_expect(run.phase == RunSimulation.Phase.WON and run.army.size() == 5, "a bridge costs one vanara for each row")
	run = _run_with(gap, 6)
	_play(run)
	_expect(run.phase == RunSimulation.Phase.LOST, "a bridge that is too long ends the run")
	var trap := TrapItem.new()
	trap.distance = 30.0
	trap.width = 7.0
	run = _run_with(trap, 60)
	_play(run)
	_expect(run.army.size() >= 60 - ceili(60 * RunRules.TRAP_SHARE) - 3, "one trap takes about a third at most")


func _test_levels() -> void:
	var catalog: LevelCatalog = load("res://data/level_catalog.tres")
	_expect(catalog.levels.size() == 20, "there are twenty levels")
	_expect(catalog.levels[-1].title == "Ravan", "Ravan is the last level")
	for level in catalog.levels:
		var run := BotPlayer.play(level, "careful", 11)
		_expect(run.phase == RunSimulation.Phase.WON, "careful play wins %s with %d vanaras" % [level.title, run.army.size()])
		run.dispose()


func _test_level_files() -> void:
	var catalog: LevelCatalog = load("res://data/level_catalog.tres")
	for level in catalog.levels:
		var fine := level.starting_vanaras == 1 and level.theme != null and level.two_star_count < level.three_star_count
		var last := 0.0
		for item in level.items:
			fine = fine and item.distance >= last and item.distance < level.length
			last = item.distance
		_expect(fine, "%s starts with the commander alone and its items are in order" % level.title)


func _gate(lanes: PackedStringArray) -> GateItem:
	var gate := GateItem.new()
	gate.distance = 30.0
	gate.lanes = lanes
	return gate


func _run_with(item: LevelItem, vanaras := 1) -> RunSimulation:
	var level := LevelData.new()
	level.length = 70.0
	level.starting_vanaras = vanaras
	level.items = [item]
	return RunSimulation.new(level, 1)


func _play(run: RunSimulation) -> void:
	while run.phase == RunSimulation.Phase.RUNNING and run.time < 60.0:
		run.step(1.0 / 60.0)


func _expect(passed: bool, what: String) -> void:
	print("ok    " if passed else "FAIL  ", what)
	_failures += 0 if passed else 1
