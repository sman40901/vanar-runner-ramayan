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
