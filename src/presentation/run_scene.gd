## Plays one level: it steps the simulation, then lets every view show the new state.
class_name RunScene
extends Node3D

signal tip_requested(text: String, seconds: float)
signal finished(won: bool, title: String, text: String)

const LONGEST_STEP := 0.05
const WIN_SECONDS := 1.8
const LOSS_SECONDS := 0.9

@export var world: LevelWorld
@export var camera: ChaseCamera
@export var steering: SteeringInput
@export var feedback: RunFeedback
@export var puffs: PuffPool
@export var boss_view: BossView
@export var finale: FinaleView
## All views, in the order they are refreshed.
@export var views: Array[RunView] = []

var run: RunSimulation
var paused := false


func _ready() -> void:
	steering.steered_to.connect(func(x: float) -> void: run.steer_to(x))
	boss_view.appeared_or_vanished.connect(feedback.on_boss_vanished)
	finale.hero_appeared.connect(_on_hero_appeared)
	finale.arrow_fired.connect(feedback.on_arrow_fired)
	finale.boss_struck.connect(feedback.on_boss_struck)


func start(level: LevelData, random_seed := 0) -> void:
	world.build(level)
	run = RunSimulation.new(level, random_seed)
	run.tip_requested.connect(tip_requested.emit)
	run.finished.connect(_on_run_finished)
	for view in views:
		view.bind(run)
	steering.reset()
	steering.enabled = true
	Sound.play_music(level.theme.music)
	advance(0.0)


func _process(delta: float) -> void:
	if run and not paused:
		advance(minf(delta, LONGEST_STEP))


## Moves the game forward by one frame. Tests call this directly.
func advance(dt: float) -> void:
	run.step(dt)
	for view in views:
		view.refresh(dt)
	camera.refresh(run, dt)
	if finale.is_close_up():
		finale.film(camera)
	world.follow(run.distance)


## How long the ending plays before the result may cover it.
func ending_seconds(won: bool) -> float:
	if not won:
		return LOSS_SECONDS
	return FinaleView.SECONDS if run.level.boss else WIN_SECONDS


func _on_hero_appeared(at: Vector3) -> void:
	feedback.on_hero_appeared(at)
	tip_requested.emit(run.level.boss.victory_cry, 3.0)


func _on_run_finished(won: bool, title: String, text: String) -> void:
	steering.enabled = false
	finished.emit(won, title, text)


func _exit_tree() -> void:
	if run:
		run.dispose()
