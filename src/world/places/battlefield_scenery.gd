## The plain before Lanka: broken chariots, spears in the ground, watch fires and smoke.
class_name BattlefieldScenery
extends Scenery


func build() -> void:
	scatter.add_model("props/broken_chariot", _scattered(scatter.row(20.0, 27.0, 7.4, 2.6, 1.1, 0.05)))
	flags(26.0)
	_fires()
	scatter.add_model("props/war_litter", scatter.band(120, 4.7, 17.0, 0.8, 1.3, 0.05))
	scatter.add_model("props/arrow", _stuck_arrows(), false)
	scatter.add_model("props/banner", scatter.band(26, 6.0, 20.0, 0.8, 1.2, 0.1))
	scatter.add_model("props/tent", scatter.band(16, 13.0, 24.0, 1.1, 1.6))
	scatter.add_model("nature/boulder", scatter.band(40, 6.0, 22.0, 0.5, 1.4, 0.2))
	scatter.add_model("nature/rock", scatter.band(90, 4.8, 18.0, 0.4, 1.4, 0.12))
	scatter.add_model("nature/bush", scatter.band(36, 6.0, 20.0, 0.5, 0.9))
	grass(420, 16.0)
	valley_mist(28.0, 0.35, context.theme.fog_color.lightened(0.15))


func _scattered(places: Array[Transform3D]) -> Array[Transform3D]:
	for i in places.size():
		places[i].basis = places[i].basis.rotated(Vector3.UP, context.rng.randf() * TAU)
	return places


func _stuck_arrows() -> Array[Transform3D]:
	var places: Array[Transform3D] = []
	for spot in scatter.band(420, 4.2, 13.0, 0.9, 1.2, 0.0):
		var lean := Basis(Vector3.UP, context.rng.randf() * TAU) * Basis(Vector3.RIGHT, context.rng.randf_range(1.0, 1.4))
		places.append(Transform3D(lean.scaled(Vector3.ONE * 1.1), spot.origin + Vector3(0, 0.4, 0)))
	return places


func _fires() -> void:
	var fires: Array[Transform3D] = []
	var flames: Array[Vector3] = []
	var smoke := []
	for spot in scatter.band(26, 5.6, 16.0, 1.1, 1.5, 0.0, false):
		fires.append(spot)
		flames.append(spot.origin + Vector3(0, 0.05, 0))
		smoke.append(spot.origin + Vector3(1.0, 4.0, 0))
	scatter.add_model("props/campfire", fires, false)
	add_child(Flames.new(flames, Vector2(1.4, 1.9)))
	mist(smoke, Vector2(5.5, 6), 0.3, Color("5a4a48"))
