## What the player sees while running: progress, army size, tips and the boss's strength.
class_name Hud
extends Control

signal home_pressed

const COUNT_HEIGHT := 2.35

@onready var _progress: ProgressBar = %Progress
@onready var _count: Label = %Count
@onready var _tip: Label = %Tip
@onready var _boss: Control = %Boss
@onready var _boss_name: Label = %BossName
@onready var _boss_health: ProgressBar = %BossHealth
@onready var _sound: Button = %Sound

var _tip_time := 0.0


func _ready() -> void:
	%Home.pressed.connect(home_pressed.emit)
	_sound.pressed.connect(_toggle_sound)
	Settings.changed.connect(_show_sound)
	_show_sound()


func reset(level: LevelData) -> void:
	_tip_time = 0.0
	_tip.modulate.a = 0.0
	_boss.hide()
	if level.boss:
		_boss_name.text = level.boss.display_name


func show_tip(text: String, seconds: float) -> void:
	_tip.text = text
	_tip_time = seconds


func refresh(run: RunSimulation, camera: Camera3D, dt: float) -> void:
	_progress.value = run.progress()
	_tip_time -= dt
	_tip.modulate.a = move_toward(_tip.modulate.a, 1.0 if _tip_time > 0.0 else 0.0, dt * 5.0)
	_boss.visible = run.boss != null and run.phase == RunSimulation.Phase.RUNNING
	if run.boss:
		_boss_health.value = run.boss.health
	_count.visible = run.phase == RunSimulation.Phase.RUNNING
	_count.text = str(run.army.size())
	_count.reset_size()
	_count.position = camera.unproject_position(Vector3(run.leader_x, COUNT_HEIGHT, -run.distance - 0.3)) - _count.size / 2.0


func _toggle_sound() -> void:
	var on := not Settings.sound_on
	Settings.sound_on = on
	Settings.music_on = on


func _show_sound() -> void:
	_sound.icon = load("res://assets/icons/sound_%s.svg" % ("on" if Settings.sound_on else "off"))
