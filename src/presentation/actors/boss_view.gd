## The boss, his swinging arms, the red areas he is about to hit and the stones thrown at him.
class_name BossView
extends RunView

const SIZE := 4.1
const SHOULDER := Vector3(1.2, 6.02, 0)
const BEHIND_FINISH := 13.0
const ARM_UP := -2.8
const ARM_DOWN := -1.0
const MAX_STONES := 60

class Stone:
	var from := Vector3.ZERO
	var height := 0.0
	var time := 0.0

signal appeared_or_vanished(at: Vector3)

var _body: Node3D
var _arms := {}   # side (-1 or 1) -> Node3D
var _zones: Array[MeshInstance3D] = []
var _stones: Array[Stone] = []
var _stone_meshes: MultiMeshInstance3D
var _fall_time := -1.0   # seconds since he was struck down, or -1


func bind(simulation: RunSimulation) -> void:
	super(simulation)
	if not run.level.boss:
		return
	_body = Node3D.new()
	_body.position.z = -run.level.length - BEHIND_FINISH
	add_child(_body)
	var figure := Figure.new(ModelLibrary.mesh_of(run.level.boss.body), SIZE)
	figure.rotation.y = PI
	_body.add_child(figure)
	for side in [-1, 1]:
		var arm := Node3D.new()
		arm.position = Vector3(SHOULDER.x * side, SHOULDER.y, 0)
		arm.rotation.z = side * 0.16
		arm.add_child(Figure.new(ModelLibrary.mesh_of(run.level.boss.arm), SIZE))
		_body.add_child(arm)
		_arms[side] = arm
	_light_up()
	for i in 2:
		var zone := Shapes.decal(ModelLibrary.material("danger_area"))
		zone.visible = false
		add_child(zone)
		_zones.append(zone)
	_stone_meshes = MultiMeshInstance3D.new()
	_stone_meshes.multimesh = MultiMesh.new()
	_stone_meshes.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_stone_meshes.multimesh.mesh = ModelLibrary.mesh("nature/rock")
	_stone_meshes.multimesh.instance_count = MAX_STONES
	_stone_meshes.custom_aabb = CrowdRenderer.EVERYWHERE
	add_child(_stone_meshes)


## Firelight from the front, so his face can be read against the dark city.
func _light_up() -> void:
	var light := OmniLight3D.new()
	light.position = Vector3(-2.5, 6.5, 7.5)
	light.light_color = Color("ffc890")
	light.light_energy = 10.0
	light.omni_range = 17.0
	light.shadow_enabled = false
	_body.add_child(light)


func refresh(dt: float) -> void:
	if not run.level.boss:
		return
	var was_visible := _body.visible
	var near := run.distance > run.level.length - 150.0
	_body.visible = near and not (run.boss and run.phase == RunSimulation.Phase.RUNNING and run.boss.is_hidden())
	if run.boss and was_visible != _body.visible:
		appeared_or_vanished.emit(_body.position + Vector3(0, 4, 2))
	if not near:
		return
	_body.position.y = absf(sin(run.time * 2.0)) * 0.12
	_show_danger()
	_swing_arms(dt)
	_throw_stones(dt)
	if _fall_time >= 0.0:
		_fall_time += dt
		_body.rotation.x = -minf(1.5, _fall_time * _fall_time * 2.0)


## Where the final arrow has to land.
func heart() -> Vector3:
	return Vector3(0, 5.2, -run.level.length - BEHIND_FINISH + 0.9)


func fall() -> void:
	_fall_time = 0.0


func _show_danger() -> void:
	var fight := run.boss
	for i in _zones.size():
		_zones[i].visible = fight != null and run.phase == RunSimulation.Phase.RUNNING and i < fight.danger_xs.size()
		if _zones[i].visible:
			_zones[i].scale = Vector3(fight.danger_width, 1, 9)
			_zones[i].position = Vector3(fight.danger_xs[i], 0.04, -run.distance + 1.0)


func _swing_arms(dt: float) -> void:
	for side: int in _arms:
		var arm: Node3D = _arms[side]
		if run.boss and run.boss.is_striking() and _strikes_with(side):
			arm.rotation.x = ARM_UP * clampf((1.05 - run.boss.danger_time_left) * 2.0, 0.0, 1.0)
		elif arm.rotation.x < ARM_DOWN:   # the blow itself
			arm.rotation.x = ARM_DOWN
		else:
			arm.rotation.x *= 1.0 - minf(1.0, dt * 4.0)


func _strikes_with(side: int) -> bool:
	return run.boss.danger_xs.size() > 1 or (run.boss.danger_xs[0] < 0.0) == (side < 0)


func _throw_stones(dt: float) -> void:
	var fighting := run.boss and run.phase == RunSimulation.Phase.RUNNING
	if fighting and run.army.size() > 0 and _stones.size() < MAX_STONES and randf() < dt * minf(26.0, run.army.size() * 0.6):
		var thrower: Army.Member = run.army.members.pick_random()
		var stone := Stone.new()
		stone.from = Vector3(thrower.x, 0.8, thrower.z - run.distance)
		stone.height = randf_range(2.4, 6.0)
		_stones.append(stone)
	for i in range(_stones.size() - 1, -1, -1):
		_stones[i].time += dt * 1.6
		if _stones[i].time >= 1.0:
			_stones.remove_at(i)
	_stone_meshes.multimesh.visible_instance_count = _stones.size()
	for i in _stones.size():
		var stone := _stones[i]
		var at := stone.from.lerp(Vector3(stone.from.x * 0.3, stone.height, _body.position.z + 1.6), stone.time)
		at.y += sin(stone.time * PI) * 1.8
		_stone_meshes.multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.RIGHT, stone.time * 9.0).scaled(Vector3.ONE * 0.24), at))

