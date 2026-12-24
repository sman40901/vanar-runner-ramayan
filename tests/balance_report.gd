## Plays every level many times and prints how often each kind of player wins.
## Run:  godot --headless --path . -s tests/balance_report.gd -- [skill] [runs] [first level] [last level]
extends SceneTree


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var skill: String = args[0] if args.size() > 0 else "average"
	var runs := args[1].to_int() if args.size() > 1 else 30
	var first := args[2].to_int() if args.size() > 2 else 1
	var last := args[3].to_int() if args.size() > 3 else 10
	var catalog: LevelCatalog = load("res://data/level_catalog.tres")
	for index in range(first - 1, last):
		_report(catalog.levels[index], index + 1, skill, runs)
	quit()


func _report(level: LevelData, number: int, skill: String, runs: int) -> void:
	var wins := 0
	var armies: Array[int] = []
	var stars := [0, 0, 0]
	var reasons := {}
	var seconds := 0.0
	for i in runs:
		var result := {}
		var run := RunSimulation.new(level, 1000 + i)
		run.finished.connect(func(won: bool, title: String, _text: String) -> void: result.merge({"won": won, "title": title}))
		var bot := BotPlayer.new(skill, 1000 + i)
		while run.phase == RunSimulation.Phase.RUNNING and run.time < 120.0:
			bot.think(run, 1.0 / 60.0)
			run.step(1.0 / 60.0)
		seconds += run.time
		if result.get("won", false):
			wins += 1
			armies.append(run.army.size())
			stars[level.stars_for(run.army.size()) - 1] += 1
		else:
			var reason := "%s @%d" % [result.get("title", "no end"), snappedi(int(run.distance), 10)]
			reasons[reason] = reasons.get(reason, 0) + 1
		run.dispose()
	armies.sort()
	print("%-8s L%02d %-24s wins %3d%%  army %s  stars %s  %.0f s  %s" % [skill, number, level.title, roundi(100.0 * wins / runs), "%d (%d to %d)" % [armies[armies.size() / 2], armies[0], armies[-1]] if armies else "-", stars, seconds / runs, reasons if reasons else ""])
