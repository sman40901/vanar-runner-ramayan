## Golden Lanka: palaces, towers, walls, banners and rows of fire.
class_name LankaScenery
extends Scenery


func build() -> void:
	scatter.add_model("props/palace", scatter.row(18.0, 34.0, 9.6, 3.7))
	_walls()
	_fires_and_banners()
	var temples: Array[Transform3D] = []
	for i in 14:
		temples.append(scatter.facing_road(context.rng.randf_range(15.0, 20.0) * (1 if i % 2 else -1), -(i + 0.5) / 14.0 * context.end, 1.2, 0.3))
	scatter.add_model("props/temple_red", temples)
	scatter.add_model("props/tower", scatter.band(60, 8.0, 28.0, 0.8, 1.7, 0.2))
	if context.theme.is_burning:
		_burn()
	scatter.add_model("nature/rock", scatter.band(50, 4.9, 7.0, 0.3, 0.8, 0.1))


func _walls() -> void:
	var places: Array[Transform3D] = []
	var at := 4.0
	while at < context.end:
		for side in [-1.0, 1.0]:
			var open_view: bool = context.is_free(side * 9.0, -at)
			places.append(scatter.facing_road(side * 5.9, -at, 0.72 if open_view else 0.42, 0.1))
		at += 5.1
	scatter.add_model("props/wall", places)


func _fires_and_banners() -> void:
	var braziers: Array[Transform3D] = []
	var banners: Array[Transform3D] = []
	var flames: Array[Vector3] = []
	var at := 0.0
	var side := 1.0
	while at < context.end:
		for s in [-1.0, 1.0]:
			braziers.append(scatter.stand(s * 4.6, -at, 1.0, 0.0, 0.0))
			flames.append(Vector3(s * 4.6, TerrainField.ROAD_LEVEL + 1.4, -at))
		side = -side
		banners.append(scatter.stand(side * 4.7, -at - 7.0, 0.9, -side * 0.7, 0.0))
		at += 14.0
	scatter.add_model("props/brazier", braziers)
	scatter.add_model("props/banner", banners)
	add_child(Flames.new(flames))


## Fire on the roofs and behind the walls, with smoke above it.
func _burn() -> void:
	var fires: Array[Vector3] = []
	var smoke := []
	var at := 6.0
	while at < context.end:
		for side in [-1.0, 1.0]:
			fires.append(Vector3(side * context.rng.randf_range(6.6, 8.2), TerrainField.ROAD_LEVEL + 0.3, -at + context.rng.randf_range(-3.0, 3.0)))
			fires.append(Vector3(side * context.rng.randf_range(9.0, 13.0), context.rng.randf_range(2.2, 4.0), -at + context.rng.randf_range(-3.0, 3.0)))
		smoke.append(Vector3((1 if smoke.size() % 2 else -1) * context.rng.randf_range(11.0, 17.0), context.rng.randf_range(6.0, 9.0), -at))
		at += 9.0
	add_child(Flames.new(fires, Vector2(2.6, 4.2)))
	mist(smoke, Vector2(15, 8), 0.5, Color("3a2024"))
