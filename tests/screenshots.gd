## Plays to chosen moments and saves pictures of them.
## Run:  godot --path . tests/screenshots.tscn -- <output folder> <level>:<metres> [<level>:<metres> ...]
## Boss levels also know <level>:fight<seconds> and <level>:end<seconds>, for example 20:end1.2
## Set QUALITY to 0, 1 or 2 in the environment to choose the graphics setting.
extends Node

## Frames drawn before the picture is taken, so that sky light has settled.
const FRAMES := 12


func _ready() -> void:
	_shoot()


func _shoot() -> void:
	var args := OS.get_cmdline_user_args()
	var catalog: LevelCatalog = load("res://data/level_catalog.tres")
	if OS.has_environment("QUALITY"):
		Settings.quality = OS.get_environment("QUALITY").to_int() as Settings.Quality
	for shot in args.slice(1):
		var began := Time.get_ticks_msec()
		var number := shot.get_slice(":", 0).to_int()
		var scene: RunScene = load("res://scenes/run.tscn").instantiate()
		add_child(scene)
		scene.set_process(false)
		scene.start(catalog.levels[number - 1], 5)
		var built := Time.get_ticks_msec()
		var bot := BotPlayer.new("careful", 5)
		while not _is_reached(scene.run, shot.get_slice(":", 1)) and scene.run.time < 100.0 and scene.run.phase != RunSimulation.Phase.LOST:
			bot.think(scene.run, 1.0 / 30.0)
			scene.run.step(1.0 / 30.0)
			if scene.run.phase == RunSimulation.Phase.WON and scene.run.time_since_end > 5.0:
				break
		var played := Time.get_ticks_msec()
		for i in FRAMES:
			bot.think(scene.run, 1.0 / 30.0)
			scene.advance(1.0 / 30.0)
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/L%02d_%s.jpg" % [args[0], number, shot.get_slice(":", 1)], 0.92)
		print(shot, " army ", scene.run.army.size(), " triangles ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " ms to build/play/draw ", built - began, " ", played - built, " ", Time.get_ticks_msec() - played)
		scene.free()
	get_tree().quit()


func _is_reached(run: RunSimulation, moment: String) -> bool:
	if moment.begins_with("fight"):
		return run.boss != null and run.time > moment.trim_prefix("fight").to_float() + run.level.length / run.level.speed
	if moment.begins_with("end"):
		return run.phase == RunSimulation.Phase.WON and run.time_since_end >= moment.trim_prefix("end").to_float() - FRAMES / 30.0
	return run.distance >= moment.to_float()
