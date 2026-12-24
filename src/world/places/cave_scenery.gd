## Swayamprabha's hidden garden: crystals, golden trees and still pools under a rock roof.
class_name CaveScenery
extends Scenery


func build() -> void:
	_pools()
	scatter.add_model("nature/golden_tree", scatter.band(34, 5.6, 9.2, 0.9, 1.35))
	scatter.add_model("nature/cliff", scatter.band(54, 11.5, 16.0, 0.9, 1.7, 1.5), false)
	scatter.add_model("nature/stalagmite", scatter.band(60, 5.2, 11.0, 0.5, 1.4))
	scatter.add_model("nature/rock", scatter.band(80, 4.8, 10.0, 0.4, 1.4, 0.12))
	scatter.add_model("props/crystal_teal", scatter.band(64, 4.7, 10.0, 0.5, 1.5, 0.05), false)
	scatter.add_model("props/crystal_violet", scatter.band(46, 4.7, 10.0, 0.5, 1.3, 0.05), false)
	scatter.add_model("props/crystal_gold", scatter.band(24, 4.8, 10.0, 0.4, 1.0, 0.05), false)
	_roof()
	valley_mist(30.0, 0.3, Color("5fb8b4"))


func _pools() -> void:
	var disc := CylinderMesh.new()
	disc.top_radius = 2.2
	disc.bottom_radius = 2.2
	disc.height = 0.1
	var water: ShaderMaterial = ModelLibrary.material("water").duplicate()
	water.set_shader_parameter(&"swell", 0.015)
	water.set_shader_parameter(&"deep_color", Color("1d7f86"))
	water.set_shader_parameter(&"shallow_color", Color("5fe0d8"))
	water.set_shader_parameter(&"foam_amount", 0.1)
	var rim: Array[Transform3D] = []
	var side := 1.0
	var at := 24.0
	while at < context.end:
		side = -side
		var x := side * 6.9
		var node := Shapes.instance(disc, water, false)
		node.position = Vector3(x, TerrainField.ROAD_LEVEL + 0.08, -at)
		add_child(node)
		for i in 9:
			var angle := i * TAU / 9.0
			rim.append(scatter.stand(x + cos(angle) * 2.2, -at + sin(angle) * 2.2, context.rng.randf_range(0.35, 0.65), angle, 0.12))
		context.reserve(x, -at, 2.4)
		at += 38.0
	scatter.add_model("nature/rock", rim, false)


## Rock hanging from the dark above.
func _roof() -> void:
	var places: Array[Transform3D] = []
	for i in ceili(90 * Settings.scenery_density()):
		var x := context.rng.randf_range(4.5, 13.0) * (1 if i % 2 else -1)
		var size := context.rng.randf_range(0.9, 2.1)
		var basis := Basis(Vector3.RIGHT, PI) * Basis(Vector3.UP, context.rng.randf() * TAU)
		places.append(Transform3D(basis.scaled(Vector3(size, size * 1.5, size)), Vector3(x, context.rng.randf_range(10.5, 13.0), -context.rng.randf() * context.end)))
	scatter.add_model("nature/stalagmite", places, false)
