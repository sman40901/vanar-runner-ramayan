## Answers what happens in a run with sound, dust and camera shake. Change an entry here to change how a moment feels.
class_name RunFeedback
extends RunView

const DUST := Color(0.8, 0.66, 0.46, 0.5)
const GOLD := Color(1.0, 0.8, 0.3, 0.95)
const DARK := Color(0.45, 0.3, 0.4, 0.8)
const SPRAY := Color(0.9, 0.98, 1.0, 0.85)
const SHADOW := Color(0.25, 0.3, 0.5, 0.75)
const SPARK := Color(1.0, 0.6, 0.25, 0.95)

## sound, its volume in dB, number of puffs, their colour, size, spread, camera shake
const REACTIONS := {
	RunEvent.GATE_GOOD: [&"gate_good", -4.0, 14, GOLD, 0.45, 0.8, 0.0],
	RunEvent.GATE_BAD: [&"gate_bad", -4.0, 10, DARK, 0.6, 0.7, 0.0],
	RunEvent.GATE_SWAPPED: [&"tap", -12.0, 4, Color(0.75, 0.5, 1.0, 0.9), 0.4, 1.5, 0.0],
	RunEvent.CAGE_OPENED: [&"cage_open", -3.0, 16, DUST, 0.6, 0.7, 0.0],
	RunEvent.LOTUS_TAKEN: [&"conch", -2.0, 18, Color(1.0, 0.6, 0.75, 0.95), 0.5, 0.6, 0.0],
	RunEvent.VANARA_LOST: [&"", 0.0, 2, DUST, 0.45, 0.15, 0.0],
	RunEvent.TRAP_HIT: [&"hit", -5.0, 0, DUST, 0.5, 0.3, 0.12],
	RunEvent.TRAP_CLEARED: [&"slam", -6.0, 22, DUST, 0.9, 0.9, 0.25],
	RunEvent.ROCK_LANDED: [&"slam", -5.0, 18, DUST, 0.9, 1.0, 0.2],
	RunEvent.ENEMY_DOWN: [&"", 0.0, 2, DARK, 0.6, 0.2, 0.0],
	RunEvent.CLASH_BLOW: [&"hit", -13.0, 0, DUST, 0.5, 0.2, 0.0],
	RunEvent.CLASH_WON: [&"gate_good", -12.0, 0, GOLD, 0.5, 0.5, 0.0],
	RunEvent.DOOR_FELL: [&"slam", -1.0, 46, DUST, 1.3, 3.0, 0.4],
	RunEvent.ARROWS_FIRED: [&"bow", -6.0, 0, DUST, 0.5, 0.2, 0.0],
	RunEvent.ARROWS_LANDED: [&"hit", -8.0, 6, DUST, 0.5, 0.5, 0.0],
	RunEvent.LIGHTNING: [&"thunder", -3.0, 16, SPARK, 0.6, 0.5, 0.15],
	RunEvent.ROW_LAID: [&"stone", -9.0, 3, SPRAY, 0.7, 1.4, 0.0],
	RunEvent.BOSS_BLOW: [&"slam", 0.0, 26, DUST, 1.1, 1.1, 0.35],
}
const FOOTSTEP_EVERY := 0.28

@export var puffs: PuffPool
@export var camera: ChaseCamera

var _until_step := 0.0


func bind(simulation: RunSimulation) -> void:
	super(simulation)
	run.happened.connect(_on_run_event)
	run.finished.connect(_on_finished)


## A soft beat of feet that grows with the army.
func refresh(dt: float) -> void:
	if run.phase != RunSimulation.Phase.RUNNING or run.clash or run.boss:
		return
	_until_step -= dt
	if _until_step <= 0.0:
		_until_step = FOOTSTEP_EVERY
		Sound.play(&"tap", -26.0 + minf(9.0, run.army.size() * 0.06), 0.25)


func on_hero_appeared(at: Vector3) -> void:
	Sound.play(&"conch")
	puffs.burst(at, 50, GOLD, 0.7, 1.3)


func on_arrow_fired(at: Vector3) -> void:
	Sound.play(&"bow", 0.0)
	puffs.burst(at, 14, GOLD, 0.5, 0.4)


func on_boss_vanished(at: Vector3) -> void:
	Sound.play(&"lotus", -8.0, 0.1)
	puffs.burst(at, 26, SHADOW, 2.4, 1.8)


func on_boss_struck(at: Vector3) -> void:
	Sound.play(&"slam")
	puffs.burst(at, 60, GOLD, 1.6, 1.6)
	camera.shake(0.5)


func _on_run_event(event: StringName, at: Vector3) -> void:
	var reaction: Array = REACTIONS[event]
	if reaction[0]:
		Sound.play(reaction[0], reaction[1], 0.08)
	puffs.burst(at, reaction[2], reaction[3], reaction[4], reaction[5])
	if reaction[6] > 0.0:
		camera.shake(reaction[6])


func _on_finished(won: bool, _title: String, _text: String) -> void:
	Sound.play(&"win" if won else &"lose", -3.0)
