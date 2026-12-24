## Checks a finished build, not the project: every saved value must have survived the export, and every level
## must be winnable. Run it after each export, from any folder outside the project:
##   godot --headless --main-pack <VanaraArmy.exe> -s <project>/tests/build_check.gd
## For Android, unpack the .apk and use:  godot --headless --path <unpacked>/assets -s <project>/tests/build_check.gd
extends SceneTree

const DATA_FOLDERS: Array[String] = ["levels", "themes", "enemies", "bosses"]

var _project: String = get_script().resource_path.get_base_dir().get_base_dir()
var _failures := 0


func _initialize() -> void:
	if _project.begins_with("res://"):
		_expect(false, "the check runs on a build and not on the project itself")
	else:
		for folder in DATA_FOLDERS:
			for file in DirAccess.get_files_at("%s/data/%s" % [_project, folder]):
				_compare_file("data/%s/%s" % [folder, file])
		_play_levels()
	print("BUILD IS GOOD" if _failures == 0 else "%d CHECKS FAILED" % _failures)
	quit(mini(_failures, 1))


func _compare_file(file: String) -> void:
	var before := _failures
	_compare(load(_project.path_join(file)), load("res://" + file), file)
	if _failures == before:
		_expect(true, "%s is complete" % file)


func _compare(source: Variant, built: Variant, where: String) -> void:
	if source is Array and built is Array and source.size() == built.size():
		for i in source.size():
			_compare(source[i], built[i], "%s[%d]" % [where, i])
	elif source is Resource and built is Resource and source != built:
		for property in source.get_property_list():
			if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
				_compare(source.get(property.name), built.get(property.name), "%s %s" % [where, property.name])
	elif source != built:
		_expect(false, "%s should be %s, but the build has %s" % [where, source, built])


func _play_levels() -> void:
	var bot_script: GDScript = load(_project + "/tests/bot_player.gd")
	var catalog: LevelCatalog = load("res://data/level_catalog.tres")
	for level in catalog.levels:
		var run := RunSimulation.new(level, 1)
		var bot: RefCounted = bot_script.new("careful", 1)
		while run.phase == RunSimulation.Phase.RUNNING and run.time < 120.0:
			bot.think(run, 1.0 / 30.0)
			run.step(1.0 / 30.0)
		_expect(run.phase == RunSimulation.Phase.WON, "%s can be won, with %d vanaras" % [level.resource_path.get_file(), run.army.size()])
		run.dispose()


func _expect(passed: bool, what: String) -> void:
	print("ok    " if passed else "FAIL  ", what)
	if not passed:
		_failures += 1
