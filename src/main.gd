## Switches between the menu and a run. It is the only script that knows about both.
extends Node

const RUN_SCENE := preload("res://scenes/run.tscn")
const BACKDROP_SCENE := preload("res://scenes/menu_backdrop.tscn")
const RESULT_DELAY_WIN := 1.8
const RESULT_DELAY_LOSS := 0.9

@export var catalog: LevelCatalog

@onready var _stage: Node = %Stage
@onready var _menu: MainMenu = %MainMenu
@onready var _hud: Hud = %Hud
@onready var _result: ResultPanel = %ResultPanel

var _run_scene: RunScene
var _level_index := 0


func _ready() -> void:
	get_tree().quit_on_go_back = false
	_menu.level_chosen.connect(play_level)
	_hud.home_pressed.connect(open_menu)
	_result.replay_pressed.connect(func() -> void: play_level(_level_index))
	_result.next_pressed.connect(func() -> void: play_level(_level_index + 1))
	_result.levels_pressed.connect(open_menu)
	open_menu()


func _process(delta: float) -> void:
	if _run_scene:
		_hud.refresh(_run_scene.run, _run_scene.camera, delta)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:   # the back gesture on Android
		if _run_scene:
			open_menu()
		else:
			get_tree().quit()


func open_menu() -> void:
	_clear_stage()
	_show_only(_menu)
	_menu.show_levels(catalog)
	var backdrop: MenuBackdrop = BACKDROP_SCENE.instantiate()
	_stage.add_child(backdrop)
	backdrop.show_place(catalog.levels[0])
	Sound.play_music(catalog.levels[0].theme.music)


func play_level(index: int) -> void:
	_level_index = index
	_clear_stage()
	_show_only(_hud)
	var level := catalog.levels[index]
	_run_scene = RUN_SCENE.instantiate()
	_stage.add_child(_run_scene)
	_run_scene.tip_requested.connect(_hud.show_tip)
	_run_scene.finished.connect(_on_run_finished)
	_hud.reset(level)
	_run_scene.start(level)


func _clear_stage() -> void:
	_run_scene = null
	for child in _stage.get_children():
		_stage.remove_child(child)
		child.queue_free()


func _show_only(screen: Control) -> void:
	for each: Control in [_menu, _hud, _result]:
		each.visible = each == screen


func _on_run_finished(won: bool, title: String, text: String) -> void:
	var finished_run := _run_scene
	var army_size := finished_run.run.army.size()
	if won:
		SaveGame.record_win(_level_index, army_size)
	await get_tree().create_timer(RESULT_DELAY_WIN if won else RESULT_DELAY_LOSS).timeout
	if _run_scene != finished_run:   # the player has already left
		return
	_hud.hide()
	if won:
		_result.show_win(catalog.levels[_level_index], army_size, _level_index + 1 < catalog.levels.size())
	else:
		_result.show_loss(title, text)
