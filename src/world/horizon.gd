## Hills and skylines at the edge of the world. It moves along with the army and is never reached.
class_name Horizon
extends Node3D

## Each ridge: distance, height, roughness, haze and colour. Near ridges come last.
const RIDGES := {
	ThemeData.Place.FOREST: [[230, 46, 0.7, 0.72, "8fa9b0"], [190, 30, 1.0, 0.5, "7d9c84"], [160, 17, 1.5, 0.25, "5f8450"]],
	ThemeData.Place.HILLS: [[240, 60, 0.6, 0.75, "9db7c9"], [195, 40, 0.8, 0.5, "a89a80"], [160, 20, 1.4, 0.25, "8a8a55"]],
	ThemeData.Place.SHORE: [[230, 26, 0.8, 0.65, "d9a878"], [185, 14, 1.2, 0.4, "c98f56"]],
	ThemeData.Place.SETU: [[235, 24, 0.9, 0.7, "8fc0c0"], [200, 13, 1.4, 0.45, "6fa593"]],
	ThemeData.Place.CAVE: [[150, 34, 1.6, 0.35, "1c3a42"]],
	ThemeData.Place.SNOW: [[240, 92, 1.0, 0.45, "e6eef8"], [200, 58, 1.3, 0.3, "c3d2e4"], [165, 26, 1.6, 0.2, "a9bbcf"]],
	ThemeData.Place.GROVE: [[215, 34, 0.9, 0.55, "3d4a5e"], [170, 20, 1.6, 0.3, "2c3a3c"]],
	ThemeData.Place.BATTLEFIELD: [[235, 40, 0.8, 0.6, "8a6a62"], [195, 16, 1.2, 0.45, "7a5a4c"]],
	ThemeData.Place.PATALA: [[150, 38, 1.8, 0.3, "3a1016"]],
	ThemeData.Place.LANKA: [[235, 44, 0.8, 0.45, "5a2136"], [190, 18, 1.3, 0.3, "4a1626"]],
}
const ARC := 1.25   # radians to each side
const STEPS := 90

var _context: WorldContext


func _init(context: WorldContext) -> void:
	_context = context
	name = "Horizon"
	for ridge: Array in RIDGES[context.theme.place]:
		_add_ridge(ridge[0], ridge[1], ridge[2], ridge[3], Color(ridge[4]) * context.theme.far_color)
	match context.theme.place:
		ThemeData.Place.LANKA: _add_city(64, 185.0, 0.52)
		ThemeData.Place.SETU: _add_city(26, 175.0, 0.32)
		ThemeData.Place.BATTLEFIELD: _add_city(40, 182.0, 0.42)


func _add_ridge(radius: float, height: float, roughness: float, haze: float, color: Color) -> void:
	var noise := FastNoiseLite.new()
	noise.seed = _context.rng.randi() % 9999
	noise.frequency = 0.012 * roughness
	noise.fractal_octaves = 5
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in STEPS + 1:
		var u := float(i) / STEPS
		var angle := lerpf(-ARC, ARC, u)
		var crest := height * (0.55 + 0.75 * noise.get_noise_1d(u * 900.0)) * (0.75 + 0.35 * absf(u - 0.5) * 2.0)
		var foot := Vector3(sin(angle) * radius, -6.0, -cos(angle) * radius)
		tool.set_uv(Vector2(u, 0.0))
		tool.add_vertex(foot + Vector3(0, crest + 6.0, 0))
		tool.set_uv(Vector2(u, 1.0))
		tool.add_vertex(foot)
	for i in STEPS:
		for corner: int in [0, 1, 2, 2, 1, 3]:
			tool.add_index(i * 2 + corner)
	var material: ShaderMaterial = ModelLibrary.material("ridge").duplicate()
	material.set_shader_parameter(&"top_color", color)
	material.set_shader_parameter(&"haze_color", _context.theme.fog_color)
	material.set_shader_parameter(&"haze", haze)
	add_child(Shapes.instance(tool.commit(), material, false))


## Lanka itself: real palaces and towers, far away in the haze.
func _add_city(count: int, distance: float, size: float) -> void:
	var material: ShaderMaterial = ModelLibrary.material("skyline").duplicate()
	material.set_shader_parameter(&"haze_color", _context.theme.fog_color)
	material.set_shader_parameter(&"haze", 0.5 if _context.theme.place == ThemeData.Place.LANKA else 0.62)
	for model_name: String in ["props/tower", "props/palace"]:
		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = ModelLibrary.mesh(model_name)
		multimesh.instance_count = count / 2
		for i in multimesh.instance_count:
			var u := (i + _context.rng.randf()) / multimesh.instance_count * 2.0 - 1.0
			var angle := u * (0.32 if _context.theme.place == ThemeData.Place.SETU else 0.95)
			var middle := 1.0 - absf(u)
			var s := size * _context.rng.randf_range(3.2, 5.0) * (0.75 + middle * 0.9)
			var r := distance + _context.rng.randf_range(-12.0, 16.0)
			var basis := Basis(Vector3.UP, -angle + _context.rng.randf_range(-0.3, 0.3)).scaled(Vector3(s, s * _context.rng.randf_range(0.9, 1.35), s))
			multimesh.set_instance_transform(i, Transform3D(basis, Vector3(sin(angle) * r, -3.0, -cos(angle) * r)))
		var node := MultiMeshInstance3D.new()
		node.multimesh = multimesh
		node.material_override = material
		add_child(node)
