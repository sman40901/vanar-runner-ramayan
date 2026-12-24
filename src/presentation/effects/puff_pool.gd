## Short-lived dust, sparks and splashes, all in one draw call.
class_name PuffPool
extends RunView

const LIMIT := 220
const LIFE := 0.55

class Puff:
	var at := Vector3.ZERO
	var velocity := Vector3.ZERO
	var time_left := LIFE
	var color := Color.WHITE
	var size := 0.5

var _puffs: Array[Puff] = []
var _drawing := MultiMeshInstance3D.new()


func bind(simulation: RunSimulation) -> void:
	super(simulation)
	_drawing.multimesh = MultiMesh.new()
	_drawing.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_drawing.multimesh.use_custom_data = true
	_drawing.multimesh.mesh = QuadMesh.new()
	_drawing.multimesh.instance_count = LIMIT
	_drawing.multimesh.visible_instance_count = 0
	_drawing.material_override = ModelLibrary.material("puff")
	_drawing.custom_aabb = CrowdRenderer.EVERYWHERE
	add_child(_drawing)


func burst(at: Vector3, count: int, color: Color, size := 0.6, spread := 0.25) -> void:
	for i in mini(count, LIMIT - _puffs.size()):
		var puff := Puff.new()
		puff.at = at + Vector3(randf_range(-spread, spread), randf_range(0.0, 0.5), randf_range(-spread, spread))
		puff.velocity = Vector3(randf_range(-1.7, 1.7), randf_range(0.9, 3.2), randf_range(-0.8, 0.8))
		puff.color = color.lightened(randf_range(0.0, 0.15))
		puff.size = size * randf_range(0.7, 1.3)
		_puffs.append(puff)


func refresh(dt: float) -> void:
	for i in range(_puffs.size() - 1, -1, -1):
		var puff := _puffs[i]
		puff.time_left -= dt
		puff.at += puff.velocity * dt
		puff.velocity.y -= 5.0 * dt
		if puff.time_left <= 0.0:
			_puffs.remove_at(i)
	_drawing.multimesh.visible_instance_count = _puffs.size()
	for i in _puffs.size():
		var puff := _puffs[i]
		var age := 1.0 - puff.time_left / LIFE
		_drawing.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * puff.size * (0.6 + age)), puff.at))
		_drawing.multimesh.set_instance_custom_data(i, Color(puff.color, puff.color.a * (1.0 - age)))
