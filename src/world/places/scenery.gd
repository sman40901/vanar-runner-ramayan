## Base for the scenery of one kind of place. Subclasses decide what grows and stands beside the road.
class_name Scenery
extends Node3D

var context: WorldContext
var scatter: Scatter


func _init(world_context: WorldContext, world_scatter: Scatter) -> void:
	context = world_context
	scatter = world_scatter
	name = "Scenery"


func build() -> void:
	pass


## Flags of the army along the road, left and right in turn.
func flags(step: float) -> void:
	var places: Array[Transform3D] = []
	var side := 1.0
	var at := 6.0
	while at < context.end:
		side = -side
		if not context.is_in_gap(-at, 2.0):
			places.append(scatter.stand(side * 4.35, -at, 0.9, 0.0))
		at += step
	scatter.add_model("props/flag", places)


func flowers(models: Array, count: int, to_x := 8.0) -> void:
	for model_name: String in models:
		scatter.add_model("nature/" + model_name, scatter.band(count, 4.25, to_x, 1.2, 2.2, 0.02), false)


func grass(count: int, to_x := 10.0) -> void:
	scatter.add_model("nature/grass", scatter.band(count, 4.1, to_x, 0.9, 1.8, 0.02), false)


func mist(places: Array, size: Vector2, density: float, color := Color("f2efe2")) -> void:
	var material: ShaderMaterial = ModelLibrary.material("mist").duplicate()
	material.set_shader_parameter(&"mist_color", color)
	material.set_shader_parameter(&"density", density)
	var quad := QuadMesh.new()
	var transforms: Array[Transform3D] = []
	for place: Vector3 in places:
		transforms.append(Transform3D(Basis.from_scale(Vector3(size.x, size.y, 1.0)), place))
	scatter.add_mesh(quad, transforms, false, material)


## Low mist lying in the hollows on both sides.
func valley_mist(step: float, density: float, color := Color("f2efe2")) -> void:
	var places := []
	var at := 30.0
	while at < context.end:
		for side in [-1.0, 1.0]:
			var x: float = side * context.rng.randf_range(16.0, 26.0)
			places.append(Vector3(x, context.terrain.height(x, -at) + 1.6, -at + context.rng.randf_range(-6.0, 6.0)))
		at += step
	mist(places, Vector2(22, 8), density, color)
