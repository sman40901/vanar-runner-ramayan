## The southern shore: palms, fishing huts and boats beside a warm sea.
class_name ShoreScenery
extends Scenery


func build() -> void:
	var huts: Array[Transform3D] = []
	var boats: Array[Transform3D] = []
	var at := 22.0
	while at < context.level.length - 14.0:
		huts.append(scatter.facing_road(-8.8, -at))
		context.reserve(-8.8, -at, 2.7)
		boats.append(scatter.stand(8.0, -at - 18.0, 1.0, context.rng.randf_range(0.6, 1.2), 0.1))
		context.reserve(8.0, -at - 18.0, 2.5)
		at += 40.0
	scatter.add_model("props/hut", huts)
	scatter.add_model("props/boat_saffron", boats)
	flags(34.0)
	_boats_at_sea()
	scatter.add_model("nature/palm", _on_sand(scatter.band(110, 5.6, 24.0, 0.85, 1.4, 0.05)))
	scatter.add_model("nature/bush", _on_sand(scatter.band(60, 5.4, 20.0, 0.5, 1.1)))
	scatter.add_model("nature/rock", _on_sand(scatter.band(60, 4.9, 16.0, 0.4, 1.4, 0.12)))
	scatter.add_model("props/shells", _on_sand(scatter.band(90, 4.3, 9.5, 0.8, 1.4, 0.0)), false)
	scatter.add_model("nature/grass", _on_sand(scatter.band(420, 4.2, 13.0, 0.8, 1.6, 0.02)), false)


## Keeps things out of the sea.
func _on_sand(places: Array[Transform3D]) -> Array[Transform3D]:
	return places.filter(func(place: Transform3D) -> bool: return place.origin.x < TerrainField.SHORE_X - 1.4)


func _boats_at_sea() -> void:
	var places: Array[Transform3D] = []
	for i in 10:
		var basis := Basis(Vector3.UP, context.rng.randf() * TAU).scaled(Vector3.ONE * 1.4)
		places.append(Transform3D(basis, Vector3(context.rng.randf_range(19.0, 36.0), context.terrain.water_height() - 0.15, -(i + 0.5) / 10.0 * context.end)))
	scatter.add_model("props/boat_cream", places)
