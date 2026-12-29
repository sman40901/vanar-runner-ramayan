## Nikumbhila: a dark banyan grove where fire altars burn for Indrajit's secret ritual.
class_name GroveScenery
extends Scenery


func build() -> void:
	_altars()
	var banyans := scatter.band(120, 7.0, 25.0, 1.0, 1.8, 0.1)
	scatter.add_model("nature/banyan", banyans)
	scatter.add_model("nature/vine", banyans.filter(func(tree: Transform3D) -> bool: return absf(tree.origin.x) < 14.0), false)
	scatter.add_model("nature/bush", scatter.band(130, 4.9, 15.0, 0.8, 1.6))
	scatter.add_model("nature/rock", scatter.band(60, 4.7, 12.0, 0.4, 1.3, 0.12))
	scatter.add_model("props/pillar", scatter.band(26, 5.0, 7.2, 0.8, 1.2, 0.1))
	scatter.add_model("props/skull_totem", scatter.band(22, 4.7, 6.2, 0.7, 0.95, 0.05))
	grass(800)
	flowers(["flower_violet"], 90)
	valley_mist(20.0, 0.45, Color("7d86a8"))


func _altars() -> void:
	var places := scatter.row(22.0, 30.0, 7.0, 2.4, 1.0, 0.05)
	var flames: Array[Vector3] = []
	var smoke := []
	for place in places:
		flames.append(place.origin + Vector3(0, 1.0, 0))
		smoke.append(place.origin + Vector3(0, 4.4, 0))
	scatter.add_model("props/altar", places)
	add_child(Flames.new(flames, Vector2(1.5, 2.5)))
	mist(smoke, Vector2(5, 4), 0.35, Color("c9a08a"))
