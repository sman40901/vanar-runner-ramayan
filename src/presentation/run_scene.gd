## Plays one level: it steps the simulation, then lets every view show the new state.
class_name RunScene
extends Node3D

signal tip_requested(text: String, seconds: float)
signal finished(won: bool, title: String, text: String)

const LONGEST_STEP := 0.05

@export var world: LevelWorld
@export var camera: ChaseCamera
@export var steering: SteeringInput
@export var feedback: RunFeedback
@export var puffs: PuffPool
@export var boss_view: BossView
## All views, in the order they are refreshed.
@export var views: Array[RunView] = []

var run: RunSimulation
var paused := false


func _ready() -> void:
	steering.steered_to.connect(func(x: float) -> void: run.steer_to(x))
	boss_view.arrow_landed.connect(feedback.on_arrow_landed)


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
	world.follow(run.distance)


func _on_run_finished(won: bool, title: String, text: String) -> void:
	steering.enabled = false
	finished.emit(won, title, text)


func _exit_tree() -> void:
	if run:
		run.dispose()
