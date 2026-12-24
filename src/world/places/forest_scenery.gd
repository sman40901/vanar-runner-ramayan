## Kishkindha: banyans, waterfalls, overgrown temples. At night it holds the army's camp below Suvela.
class_name ForestScenery
extends Scenery


func build() -> void:
	var falls := scatter.row(48.0, 92.0, 11.4, 5.6)
	var temples := scatter.row(26.0, 58.0, 9.4, 3.8, 0.95, 0.15)
	scatter.add_model("props/temple", temples)
	if context.theme.is_night:
		_camp()
	else:
		flags(32.0)
	_waterfalls(falls)
	var banyans := scatter.band(74, 7.4, 26.0, 0.95, 1.7, 0.1)
	scatter.add_model("nature/banyan", banyans)
	scatter.add_model("nature/vine", banyans.filter(func(tree: Transform3D) -> bool: return absf(tree.origin.x) < 15.0), false)   # vines hang from the nearer trees
	scatter.add_model("nature/cliff", scatter.band(18, 19.0, 30.0, 1.0, 1.9, 1.0))
	scatter.add_model("nature/bush", scatter.band(170, 4.9, 16.0, 0.8, 1.7))
	scatter.add_model("nature/rock", scatter.band(70, 4.7, 13.0, 0.4, 1.4, 0.12))
	scatter.add_model("props/pillar", scatter.band(18, 5.2, 7.2, 0.7, 1.1, 0.1))
	grass(1100)
	flowers(["flower_pink", "flower_marigold", "flower_white"], 130)
	valley_mist(26.0, 0.3 if context.theme.is_night else 0.42, Color("8fa9cc") if context.theme.is_night else Color("f2efe2"))


func _waterfalls(places: Array[Transform3D]) -> void:
	var curtain := CylinderMesh.new()
	curtain.top_radius = 1.7
	curtain.bottom_radius = 2.2
	curtain.height = 10.0
	curtain.cap_top = false
	curtain.cap_bottom = false
	var pool := CylinderMesh.new()
	pool.top_radius = 3.4
	pool.bottom_radius = 3.4
	pool.height = 0.1
	var water: ShaderMaterial = ModelLibrary.material("water").duplicate()
	water.set_shader_parameter(&"swell", 0.02)
	water.set_shader_parameter(&"shallow_color", Color("6fb3b0"))
	water.set_shader_parameter(&"deep_color", Color("3f8a8c"))
	water.set_shader_parameter(&"foam_amount", 0.8)
	var cliffs: Array[Transform3D] = []
	var stones: Array[Transform3D] = []
	var spray := []
	for place in places:
		var x := place.origin.x
		var z := place.origin.z
		var side := signf(x)
		var ground := context.terrain.height(x - side * 1.6, z)
		cliffs.append(scatter.stand(x + side * 4.8, z + 3.5, 1.2, 0.4, 1.4))
		cliffs.append(scatter.stand(x + side * 3.8, z - 3.7, 1.15, 2.0, 1.4))
		cliffs.append(scatter.stand(x + side * 6.4, z - 0.2, 1.3, 4.0, 1.0))
		var stream := Shapes.instance(curtain, ModelLibrary.material("waterfall"), false)
		stream.position = Vector3(x + side * 2.3, ground + 4.7, z)
		add_child(stream)
		var basin := Shapes.instance(pool, water, false)
		basin.position = Vector3(x - side * 1.5, ground + 0.06, z)
		add_child(basin)
		for i in 10:
			var angle := i * TAU / 10.0
			stones.append(scatter.stand(x - side * 1.5 + cos(angle) * 3.45, z + sin(angle) * 3.45, context.rng.randf_range(0.5, 0.95), angle, 0.15))
		spray.append(Vector3(x + side * 0.2, ground + 0.9, z + 0.6))
		spray.append(Vector3(x - side * 0.8, ground + 0.7, z - 0.6))
	scatter.add_model("nature/cliff", cliffs)
	scatter.add_model("nature/rock", stones)
	mist(spray, Vector2(6.5, 3.6), 0.75)


func _camp() -> void:
	var tents: Array[Transform3D] = []
	var fires: Array[Transform3D] = []
	var flames: Array[Vector3] = []
	var side := 1.0
	var at := 14.0
	while at < context.end:
		side = -side
		var x := side * context.rng.randf_range(5.7, 6.3)
		fires.append(scatter.stand(x, -at, 1.0, at, 0.0))
		flames.append(Vector3(x, context.terrain.height(x, -at) + 0.05, -at))
		if context.is_free(x * 1.35, -at - 3.0):
			tents.append(scatter.facing_road(x * 1.35, -at - 3.0, 1.1))
			context.reserve(x * 1.35, -at - 3.0, 1.8)
		context.reserve(x, -at, 1.2)
		at += 26.0
	scatter.add_model("props/tent", tents)
	scatter.add_model("props/campfire", fires, false)
	add_child(Flames.new(flames, Vector2(1.0, 1.35)))
