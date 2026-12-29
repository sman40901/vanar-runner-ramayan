## Draws many copies of one figure in a single draw call. Each copy has its own phase, movement and brightness.
## Use it every frame: begin(), put() for each figure, finish().
class_name CrowdRenderer
extends MultiMeshInstance3D

const FLOATS_EACH := 20   # 12 for the transform, 4 for a colour that stays white, 4 for the pose
const POSE_AT := 16
const EVERYWHERE := AABB(Vector3(-50, -5, -2000), Vector3(100, 60, 2100))

var _model_scale := 1.0
var _capacity := 0
var _count := 0
var _buffer: PackedFloat32Array = []


func _init(model: Mesh, capacity: int, model_scale := 1.0) -> void:
	_capacity = capacity
	_model_scale = model_scale
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true   # without it, phones on the older OpenGL renderer show wrong colours
	multimesh.use_custom_data = true
	multimesh.mesh = model
	multimesh.instance_count = capacity
	multimesh.visible_instance_count = 0
	_buffer.resize(capacity * FLOATS_EACH)
	_buffer.fill(1.0)
	custom_aabb = EVERYWHERE
	if not Settings.crowd_shadows():
		cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func begin() -> void:
	_count = 0


## `turn` is in radians; 0 faces away from the camera. `run` 1 shows the moving clip and 0 the resting one.
func put(at: Vector3, phase: float, size := 1.0, turn := 0.0, run := 1.0, tint := 1.0) -> void:
	if _count == _capacity:
		return
	var s := size * _model_scale
	var basis := Basis.from_euler(Vector3(-0.16 * run, turn, sin(phase) * 0.035 * run)) * s
	var i := _count * FLOATS_EACH
	_buffer[i] = basis.x.x
	_buffer[i + 1] = basis.y.x
	_buffer[i + 2] = basis.z.x
	_buffer[i + 3] = at.x
	_buffer[i + 4] = basis.x.y
	_buffer[i + 5] = basis.y.y
	_buffer[i + 6] = basis.z.y
	_buffer[i + 7] = at.y + absf(cos(phase)) * 0.05 * run * s
	_buffer[i + 8] = basis.x.z
	_buffer[i + 9] = basis.y.z
	_buffer[i + 10] = basis.z.z
	_buffer[i + 11] = at.z
	_buffer[i + POSE_AT] = phase
	_buffer[i + POSE_AT + 1] = run
	_buffer[i + POSE_AT + 2] = 0.0
	_buffer[i + POSE_AT + 3] = tint
	_count += 1


func finish() -> void:
	multimesh.visible_instance_count = _count
	if _count:
		multimesh.buffer = _buffer
