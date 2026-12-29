## The end of a boss fight: Ram, Lakshman or Hanuman appears before the army and strikes the boss down.
## It films the hero from the front while the bow is drawn, then hands the camera back to follow the arrow.
class_name FinaleView
extends RunView

const FIRES_AT := 1.75
const CLOSE_UP_UNTIL := 1.95
const FLIGHT_TIME := 0.5
const SECONDS := 4.6
const SIZE := 1.6
const HANUMAN_SIZE := 1.9
## Metres in front of the army.
const AHEAD := 4.4
## The archers' bows point this far to one side, so the figure is turned back by the same angle.
const BOW_ANGLE := 0.6435
const CAMERA_FROM := Vector3(-2.7, 2.5, -4.4)
const CAMERA_TO := Vector3(-2.2, 2.35, -3.7)

signal hero_appeared(at: Vector3)
signal arrow_fired(at: Vector3)
signal boss_struck(at: Vector3)

@export var boss_view: BossView

var _hero: BossData.Hero
var _stand: Node3D
var _aiming: Node3D
var _released: Node3D
var _arrow: Node3D
var _light: OmniLight3D
var _glow: MeshInstance3D
var _began := false
var _fired := false
var _struck := false


func bind(simulation: RunSimulation) -> void:
	super(simulation)
	if not run.level.boss:
		return
	_hero = run.level.boss.hero
	_stand = Node3D.new()
	add_child(_stand)
	_stand.visible = false
	if _hero == BossData.Hero.HANUMAN:
		_aiming = _figure("hanuman_flying", HANUMAN_SIZE, 0.0)
		_arrow = _aiming   # he is his own arrow
	else:
		var hero_name := "ram" if _hero == BossData.Hero.RAM else "lakshman"
		_aiming = _figure(hero_name + "_aiming", SIZE, BOW_ANGLE)
		_released = _figure(hero_name + "_released", SIZE, BOW_ANGLE)
		_released.visible = false
		_arrow = Shapes.model("props/holy_arrow", false)
		_arrow.visible = false
		_arrow.scale = Vector3.ONE * 0.55
		add_child(_arrow)
	_add_light()


func refresh(_dt: float) -> void:
	if not run.level.boss or run.phase != RunSimulation.Phase.WON:
		return
	var t := run.time_since_end
	if not _began:
		_begin()
	var grown := minf(1.0, t / 0.3)
	_stand.scale = Vector3.ONE * (0.4 + 0.6 * sin(grown * PI / 2.0))
	_light.light_energy = 1.1 * grown
	_glow.scale = Vector3.ONE * (1.0 + 0.06 * sin(t * 5.0))
	if _hero == BossData.Hero.HANUMAN and t < FIRES_AT:
		_aiming.position.y = 0.9 + sin(t * 3.0) * 0.12
	if t >= FIRES_AT:
		_fly(t - FIRES_AT)


func is_close_up() -> bool:
	return _began and run.time_since_end < CLOSE_UP_UNTIL


## Places the camera before the hero, with the army behind him.
func film(camera: Camera3D) -> void:
	var u := smoothstep(0.0, CLOSE_UP_UNTIL, run.time_since_end)
	var middle := 2.6 if _hero == BossData.Hero.HANUMAN else 1.75
	camera.position = _stand.position + CAMERA_FROM.lerp(CAMERA_TO, u) + Vector3(0, middle - 1.75, 0)
	camera.look_at(_stand.position + Vector3(0.1, middle, 0.0))


func _begin() -> void:
	_began = true
	_stand.visible = true
	_stand.position = Vector3(0, 0, -run.distance - AHEAD)
	hero_appeared.emit(_stand.position + Vector3(0, 1.4, 0))


func _fly(t: float) -> void:
	var from := _stand.position + Vector3(0, 2.5, -1.0)
	var to := boss_view.heart()
	if not _fired:
		_fired = true
		if _released:
			_aiming.visible = false
			_released.visible = true
		else:
			_aiming.reparent(self)
		arrow_fired.emit(from)
	var u := t / FLIGHT_TIME
	_arrow.visible = u < 1.0 or _hero == BossData.Hero.HANUMAN
	if u < 1.0:
		_arrow.position = from.lerp(to, u)
		if _hero == BossData.Hero.HANUMAN:
			_arrow.rotation.x = -0.35
		else:
			_arrow.basis = Basis(Quaternion(Vector3.UP, (to - from).normalized())).scaled(Vector3.ONE * 0.55)
	elif not _struck:
		_struck = true
		boss_view.fall()
		boss_struck.emit(to + Vector3(0, 0, 0.8))
	elif _hero == BossData.Hero.HANUMAN:   # rises over the fallen boss
		_arrow.position = to + Vector3(0, minf(3.4, (u - 1.0) * 2.2), 0.6)
		_arrow.rotation.x = 0.0


func _figure(model_name: String, size: float, turn: float) -> Node3D:
	var figure := Figure.new(ModelLibrary.mesh("characters/" + model_name), size)
	figure.rotation.y = turn
	_stand.add_child(figure)
	return figure


## A golden light on his face and a ring of light around his feet.
func _add_light() -> void:
	_light = OmniLight3D.new()
	_light.position = Vector3(-2.2, 3.4, -3.0)
	_light.light_color = Color("ffe6b8")
	_light.omni_range = 9.0
	_light.shadow_enabled = false
	_stand.add_child(_light)
	_glow = Shapes.decal(ModelLibrary.material("divine_ring"), Vector2.ONE * 4.6)
	_glow.position.y = 0.05
	_stand.add_child(_glow)
