## Plants, rocks and buildings placed in large numbers. They are drawn in blocks along the road, so blocks that
## are behind the camera or lost in the haze cost nothing.
class_name Scatter
extends Node3D

const BLOCK := 36.0

var _context: WorldContext


func _init(context: WorldContext) -> void:
	_context = context
	name = "Scatter"


## A band beside the road, on both sides.
func band(count: int, from_x: float, to_x: float, min_size: float, max_size: float, sink := 0.05, thin_out := true) -> Array[Transform3D]:
	var rng := _context.rng
	var result: Array[Transform3D] = []
	if thin_out:
		count = ceili(count * Settings.scenery_density())
	for i in count:
		var x := rng.randf_range(from_x, to_x) * (1 if i % 2 else -1)
		var z := 12.0 - (i + rng.randf()) / count * (_context.end + 12.0)
		if _context.is_free(x, z):
			result.append(stand(x, z, rng.randf_range(min_size, max_size), rng.randf_range(0.0, TAU), sink, rng.randf_range(0.88, 1.15)))
	return result


## Large things at regular steps, left and right in turn. Their ground is kept clear of everything placed later.
func row(first: float, step: float, x: float, clear_radius: float, size := 1.0, sink := 0.05) -> Array[Transform3D]:
	var result: Array[Transform3D] = []
	var side := 1
	var at := first
	while at < _context.level.length - 14.0:
		side = -side
		result.append(facing_road(side * x, -at, size, sink))
		_context.reserve(side * x, -at, clear_radius)
		at += step
	return result


func facing_road(x: float, z: float, size := 1.0, sink := 0.05) -> Transform3D:
	return stand(x, z, size, -signf(x) * PI / 2.0, sink)


func stand(x: float, z: float, size: float, turn: float, sink := 0.05, stretch := 1.0) -> Transform3D:
	var basis := Basis(Vector3.UP, turn).scaled(Vector3(size, size * stretch, size))
	return Transform3D(basis, Vector3(x, _context.terrain.height(x, z) - sink, z))


func add_model(model_name: String, places: Array[Transform3D], casts_shadow := true, material: Material = null) -> void:
	add_mesh(ModelLibrary.mesh(model_name), places, casts_shadow, material)


func add_mesh(mesh: Mesh, places: Array[Transform3D], casts_shadow := true, material: Material = null) -> void:
	var blocks := {}
	for place in places:
		var key := floori(-place.origin.z / BLOCK)
		if key not in blocks:
			blocks[key] = []
		blocks[key].append(place)
	for key: int in blocks:
		_add_block(mesh, blocks[key], Vector3(0, 0, -(key + 0.5) * BLOCK), casts_shadow, material)


func _add_block(mesh: Mesh, places: Array, center: Vector3, casts_shadow: bool, material: Material) -> void:
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = mesh
	multimesh.instance_count = places.size()
	for i in places.size():
		var place: Transform3D = places[i]
		place.origin -= center
		multimesh.set_instance_transform(i, place)
	var block := MultiMeshInstance3D.new()
	block.multimesh = multimesh
	block.position = center
	block.material_override = material
	block.visibility_range_end = Settings.view_distance() + BLOCK / 2.0
	if not casts_shadow:
		block.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(block)
