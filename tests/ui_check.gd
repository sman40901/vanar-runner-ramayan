## Opens the real game and uses it like a player: menu, settings, a run, losing, winning, next level, back.
## Run:  godot --path . tests/ui_check.tscn -- [folder for pictures]
extends Node

const MAIN := preload("res://scenes/main.tscn")

var _failures := 0
var _folder := ""


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	_folder = args[0] if args else ""
	var main := MAIN.instantiate()
	add_child(main)
	await _frames(3)
	await _check_menu(main)
	await _check_run(main)
	await _check_results(main)
	print("ALL CHECKS PASSED" if _failures == 0 else "%d CHECKS FAILED" % _failures)
	get_tree().quit(_failures)


func _check_menu(main: Node) -> void:
	var menu: MainMenu = main.get_node("%MainMenu")
	var buttons := menu.get_node("%Levels").get_children()
	_expect(menu.visible and buttons.size() == 20, "the menu lists 20 levels")
	var screen := menu.get_viewport_rect()
	_expect(screen.encloses(buttons[0].get_global_rect()), "the first level is on screen")
	await _picture("menu")
	menu.get_node("%Scroll").ensure_control_visible(buttons[-1])
	await _frames(2)
	_expect(screen.encloses(buttons[-1].get_global_rect()), "the last level can be scrolled to")
	await _picture("menu_end")
	var before := Settings.quality
	menu.get_node("%Quality").pressed.emit()
	_expect(Settings.quality != before, "the graphics button changes the quality")
	Settings.quality = before
	menu.get_node("%Sound").pressed.emit()
	_expect(not Settings.sound_on, "the sound button turns sound off")
	menu.get_node("%Sound").pressed.emit()


func _check_run(main: Node) -> void:
	main.get_node("%MainMenu/%Levels").get_child(0).pressed.emit()
	await _frames(2)
	var scene: RunScene = main._run_scene
	_expect(scene != null and scene.run.army.size() == 1, "a level starts with the commander alone")
	_expect(main.get_node("%Hud").visible and not main.get_node("%MainMenu").visible, "the run hides the menu")
	_drag(260.0)
	await _frames(4)
	_expect(scene.run.leader_x > 0.4, "dragging right steers right")
	await _picture("run")
	main.get_node("%Hud/%Home").pressed.emit()
	await _frames(2)
	_expect(main.get_node("%MainMenu").visible and main._run_scene == null, "the back button returns to the menu")


func _check_results(main: Node) -> void:
	main.play_level(3)
	await _frames(2)
	main._run_scene.run.fail("The army scattered", "Steer around traps and winged rakshasas.")
	await get_tree().create_timer(1.3).timeout
	var panel: ResultPanel = main.get_node("%ResultPanel")
	_expect(panel.visible and not panel.get_node("%Next").visible, "a loss offers another try, not the next level")
	await _picture("loss")
	main.play_level(4)
	await _frames(2)
	main._run_scene.run.army.add(150, 0.0)
	main._run_scene.run.win()
	await get_tree().create_timer(2.2).timeout
	_expect(panel.visible and panel.get_node("%Next").visible, "a win offers the next level")
	_expect(SaveGame.best_army(main.catalog.levels[4]) >= 100, "the best army is saved")
	await _picture("win")
	panel.get_node("%Next").pressed.emit()
	await _frames(2)
	_expect(main._level_index == 5 and not panel.visible, "next level starts level 6")


func _drag(pixels: float) -> void:
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = Vector2(200, 700)
	get_viewport().push_input(press)
	var move := InputEventMouseMotion.new()
	move.position = Vector2(200 + pixels, 700)
	move.relative = Vector2(pixels, 0)
	get_viewport().push_input(move)


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _expect(passed: bool, what: String) -> void:
	print("ok    " if passed else "FAIL  ", what)
	_failures += 0 if passed else 1


func _picture(picture_name: String) -> void:
	if _folder:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/ui_%s.jpg" % [_folder, picture_name], 0.92)
