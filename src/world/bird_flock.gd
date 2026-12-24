## Birds crossing the sky ahead of the army.
class_name BirdFlock
extends MultiMeshInstance3D

const SPAN := 64.0

var _birds: Array[Dictionary] = []
var _time := 0.0


func _init(count: int, color: Color, size: float, rng: RandomNumberGenerator) -> void:
	name = "Birds"
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = _bird_mesh()
	multimesh.instance_count = count
	var material: ShaderMaterial = ModelLibrary.material("bird").duplicate()
	material.set_shader_parameter(&"color", color)
	material_override = material
	custom_aabb = AABB(Vector3(-40, 0, -60), Vector3(80, 25, 60))
	for i in count:
		_birds.append({"start": rng.randf() * SPAN, "height": rng.randf_range(7.0, 12.0), "depth": rng.randf_range(-48.0, -26.0), "speed": rng.randf_range(3.0, 6.0), "size": size * rng.randf_range(0.6, 1.0)})
		multimesh.set_instance_custom_data(i, Color(rng.randf() * TAU, 0, 0, 0))


func _process(delta: float) -> void:
	_time += delta
	for i in _birds.size():
		var bird := _birds[i]
		var x := fmod(bird.start + _time * bird.speed, SPAN) - SPAN / 2.0
		var turn := -PI / 2.0 + sin(_time * 0.4 + i) * 0.2
		multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * bird.size), Vector3(x, bird.height + sin(_time * 0.7 + i) * 0.7, bird.depth)))


## Two bent wings, a body and a tail.
func _bird_mesh() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1.0, 1.0]:
		for corner: Vector3 in [Vector3(0, 0, -0.28), Vector3(0.62 * side, 0, -0.2), Vector3(0, 0, 0.2), Vector3(0, 0, 0.2), Vector3(0.62 * side, 0, -0.2), Vector3(0.6 * side, 0, 0.06), Vector3(0.62 * side, 0, -0.2), Vector3(1.35 * side, 0, 0.16), Vector3(0.6 * side, 0, 0.06)]:
			tool.add_vertex(corner)
	for corner: Vector3 in [Vector3(-0.07, 0, -0.3), Vector3(0, 0, -0.62), Vector3(0.07, 0, -0.3), Vector3(-0.07, 0, -0.3), Vector3(0.07, 0, -0.3), Vector3(0, 0, 0.3), Vector3(0, 0, 0.2), Vector3(-0.14, 0, 0.6), Vector3(0.14, 0, 0.6)]:
		tool.add_vertex(corner)
	return tool.commit()
