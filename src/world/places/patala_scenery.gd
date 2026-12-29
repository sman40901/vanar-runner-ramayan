## Patala, Mahiravan's underworld: rivers of fire, stone serpents and skull totems under a rock roof.
class_name PatalaScenery
extends Scenery


func build() -> void:
	var lamps := scatter.row(16.0, 21.0, 5.3, 1.2, 1.0, 0.05)
	scatter.add_model("props/serpent_lamp", lamps)
	_braziers()
	scatter.add_model("props/skull_totem", scatter.band(60, 4.7, 6.0, 0.8, 1.1, 0.05))
	scatter.add_model("nature/rock", scatter.band(80, 4.7, 6.4, 0.3, 0.9, 0.12))
	scatter.add_model("nature/boulder", _in_lava(), false)
	scatter.add_model("nature/cliff", scatter.band(60, 14.5, 19.0, 1.0, 1.8, 1.5), false)
	scatter.add_model("nature/stalagmite", scatter.band(70, 12.8, 16.5, 0.8, 2.0, 0.2))
	scatter.add_model("props/crystal_violet", scatter.band(40, 4.8, 6.4, 0.5, 1.2, 0.05), false)
	_roof()
	valley_mist(26.0, 0.35, Color("b8402a"))


func _braziers() -> void:
	var places: Array[Transform3D] = []
	var flames: Array[Vector3] = []
	var at := 5.0
	while at < context.end:
		for side in [-1.0, 1.0]:
			places.append(scatter.stand(side * 4.6, -at, 1.0, 0.0, 0.0))
			flames.append(Vector3(side * 4.6, TerrainField.ROAD_LEVEL + 1.4, -at))
		at += 21.0
	scatter.add_model("props/brazier", places)
	add_child(Flames.new(flames))


## Stones that stand in the fire river.
func _in_lava() -> Array[Transform3D]:
	var places: Array[Transform3D] = []
	for i in 50:
		var x := context.rng.randf_range(TerrainField.LAVA_FROM + 1.4, TerrainField.LAVA_TO - 0.8) * (1 if i % 2 else -1)
		places.append(Transform3D(Basis(Vector3.UP, i * 1.7).scaled(Vector3.ONE * context.rng.randf_range(0.5, 1.3)), Vector3(x, TerrainField.SEA_LEVEL - 0.1, -context.rng.randf() * context.end)))
	return places


func _roof() -> void:
	var places: Array[Transform3D] = []
	for i in ceili(90 * Settings.scenery_density()):
		var x := context.rng.randf_range(4.5, 15.0) * (1 if i % 2 else -1)
		var size := context.rng.randf_range(0.9, 2.3)
		var hanging := Basis(Vector3.RIGHT, PI) * Basis(Vector3.UP, context.rng.randf() * TAU)
		places.append(Transform3D(hanging.scaled(Vector3(size, size * 1.6, size)), Vector3(x, context.rng.randf_range(11.0, 14.0), -context.rng.randf() * context.end)))
	scatter.add_model("nature/stalagmite", places, false)
