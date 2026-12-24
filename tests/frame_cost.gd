## Measures how long the game logic and the views take for one frame with a full army, without drawing.
## Run:  godot --headless --path . tests/frame_cost.tscn
extends Node


func _ready() -> void:
	var catalog: LevelCatalog = load("res://data/level_catalog.tres")
	for index in catalog.levels.size():
		var began := Time.get_ticks_usec()
		var scene: RunScene = load("res://scenes/run.tscn").instantiate()
		add_child(scene)
		scene.set_process(false)
		scene.start(catalog.levels[index], 3)
		var load_time := (Time.get_ticks_usec() - began) / 1000.0
		scene.run.army.add(Army.MAX_SIZE, 0.0)
		var worst := 0.0
		began = Time.get_ticks_usec()
		for i in 240:
			var frame := Time.get_ticks_usec()
			scene.advance(1.0 / 60.0)
			worst = maxf(worst, (Time.get_ticks_usec() - frame) / 1000.0)
		print("level %2d  loads in %4.0f ms  frame %.2f ms  slowest %.2f ms" % [index + 1, load_time, (Time.get_ticks_usec() - began) / 240000.0, worst])
		scene.free()
	get_tree().quit()
