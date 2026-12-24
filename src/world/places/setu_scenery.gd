## The bridge across the sea: islands with palms, corals, boats and leaping dolphins.
class_name SetuScenery
extends Scenery

const DOLPHINS := 4

var _dolphins: Array[MeshInstance3D] = []
var _time := 0.0


func build() -> void:
	_islands()
	var water := TerrainField.SEA_LEVEL
	scatter.add_model("nature/rock", _in_sea(scatter.band(90, 5.4, 26.0, 0.8, 2.8, 0.45)))
	scatter.add_model("nature/boulder", _piles(), false)
	scatter.add_model("props/coral", _in_sea(scatter.band(70, 4.9, 8.0, 0.9, 1.7, 0.1)), false)
	var boats: Array[Transform3D] = []
	for i in 10:
		var x := context.rng.randf_range(12.0, 26.0) * (1 if i % 2 else -1)
		boats.append(Transform3D(Basis(Vector3.UP, context.rng.randf() * TAU).scaled(Vector3.ONE * 1.2), Vector3(x, water - 0.12, -(i + 0.5) / 10.0 * context.end)))
	scatter.add_model("props/boat_saffron", boats)
	flags(30.0)
	if not context.theme.is_storm:
		for i in DOLPHINS:
			var dolphin := Shapes.model("props/dolphin")
			add_child(dolphin)
			_dolphins.append(dolphin)


## Boulders under both edges of the road carry the causeway.
func _piles() -> Array[Transform3D]:
	var places: Array[Transform3D] = []
	var at := -20.0
	while at < context.end + 20.0:
		if not context.is_in_gap(-at, 0.6):
			for side in [-1.0, 1.0]:
				var basis := Basis.from_euler(Vector3(context.rng.randf() * TAU, context.rng.randf() * TAU, 0)).scaled(Vector3.ONE * context.rng.randf_range(0.7, 1.05))
				places.append(Transform3D(basis, Vector3(side * context.rng.randf_range(3.9, 4.35), -1.0, -at)))
		at += 1.7
	return places


func _in_sea(places: Array[Transform3D]) -> Array[Transform3D]:
	return places


func _islands() -> void:
	var land := GroundBuilder.land_material(context.theme)
	land.set_shader_parameter(&"cover_map", load("res://assets/textures/grass.png"))
	land.set_shader_parameter(&"cover_color", Color("7fa046").darkened(0.35 if context.theme.is_storm else 0.0))
	land.set_shader_parameter(&"soil_color", Color("e2cd9c").darkened(0.4 if context.theme.is_storm else 0.0))
	land.set_shader_parameter(&"wet_below", TerrainField.SEA_LEVEL + 0.12)
	var mound := _mound()
	var hills: Array[Transform3D] = []
	var palms: Array[Transform3D] = []
	var bushes: Array[Transform3D] = []
	var tufts: Array[Transform3D] = []
	var side := 1.0
	var at := 20.0
	while at < context.end:
		side = -side
		var x := side * context.rng.randf_range(10.5, 16.0)
		var size := context.rng.randf_range(0.9, 1.3)
		var top := TerrainField.SEA_LEVEL + 0.95 * size
		hills.append(Transform3D(Basis(Vector3.UP, at).scaled(Vector3.ONE * size), Vector3(x, TerrainField.SEA_LEVEL, -at)))
		context.reserve(x, -at, 4.6)
		for i in 4:
			var angle := i * 1.7 + at
			palms.append(Transform3D(Basis(Vector3.UP, angle * 3.0).scaled(Vector3.ONE * context.rng.randf_range(0.7, 1.15)), Vector3(x + cos(angle) * 1.3, top - 0.35, -at + sin(angle) * 1.2)))
			bushes.append(Transform3D(Basis(Vector3.UP, angle).scaled(Vector3.ONE * context.rng.randf_range(0.6, 1.0)), Vector3(x + cos(angle + 1.0) * 1.8, top - 0.42, -at + sin(angle + 1.0) * 1.6)))
			tufts.append(Transform3D(Basis(Vector3.UP, angle).scaled(Vector3.ONE * 1.6), Vector3(x + cos(angle + 2.0) * 1.0, top - 0.2, -at + sin(angle + 2.0) * 1.0)))
		at += 27.0
	scatter.add_mesh(mound, hills, true, land)
	scatter.add_model("nature/palm", palms)
	scatter.add_model("nature/bush", bushes)
	scatter.add_model("nature/grass", tufts, false)


## A low round hill, 1 m high and about 4 m to its beach.
func _mound() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 9
	var around := 22
	for r in rings + 1:
		var u := float(r) / rings
		for a in around + 1:
			var angle := TAU * a / around
			var reach := u * 4.4 * (1.0 + 0.13 * sin(angle * 3.0) + 0.08 * sin(angle * 5.0 + 1.0))
			tool.add_vertex(Vector3(cos(angle) * reach, 1.35 * (cos(u * PI) * 0.5 + 0.5) - 0.4, sin(angle) * reach))
	for r in rings:
		for a in around:
			var i := r * (around + 1) + a
			for corner: int in [i, i + 1, i + around + 1, i + 1, i + around + 2, i + around + 1]:
				tool.add_index(corner)
	tool.generate_normals()
	return tool.commit()


func _process(delta: float) -> void:
	_time += delta
	var camera := get_viewport().get_camera_3d()
	if not camera:
		return
	for i in _dolphins.size():
		var moment := fmod(_time * 1.5 + i * 1.7, TAU)
		var side := 1.0 if i % 2 else -1.0
		_dolphins[i].visible = moment < 3.3
		_dolphins[i].position = Vector3(side * (6.8 + i * 0.5), -1.5 + sin(moment) * 2.1, camera.position.z - 30.0 - i * 5.0 - moment * 1.6)
		_dolphins[i].rotation.x = (PI / 2.0 - moment) * 0.62
