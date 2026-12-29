## Builds the land, the sea and the road.
class_name GroundBuilder
extends Node3D

const BLOCK := 48.0
const STEP := 3.0
## Columns are close together near the road, where the player looks, and wide apart far away.
const COLUMNS: PackedFloat32Array = [-90, -66, -50, -40, -32, -26, -21, -17, -14, -12, -10, -8.5, -7, -5.5, -4, -2, 0, 2, 4, 5.5, 7, 8.5, 10, 12, 14, 17, 21, 26, 32, 40, 50, 66, 90]
const ROAD_WIDTH := RunRules.ROAD_HALF_WIDTH * 2.0 + 0.4
const KERB_X := RunRules.ROAD_HALF_WIDTH + 0.34
const KERB_STEP := 1.56
const COVER := {
	ThemeData.Place.FOREST: "grass", ThemeData.Place.HILLS: "grass", ThemeData.Place.CAVE: "rock",
	ThemeData.Place.SHORE: "sand", ThemeData.Place.SETU: "sand", ThemeData.Place.LANKA: "soil",
	ThemeData.Place.SNOW: "sand", ThemeData.Place.GROVE: "grass", ThemeData.Place.BATTLEFIELD: "soil", ThemeData.Place.PATALA: "rock",
}
const PAVING := {ThemeData.Paving.EARTH: "soil", ThemeData.Paving.STONE: "paving", ThemeData.Paving.SAND: "sand"}

var _context: WorldContext


func _init(context: WorldContext) -> void:
	_context = context
	name = "Ground"


func build(scatter: Scatter) -> void:
	if _context.terrain.has_ground():
		_build_land()
	if _context.terrain.water_height() > -100.0:
		_build_sea()
	_build_road(scatter)


static func land_material(theme: ThemeData) -> ShaderMaterial:
	var material: ShaderMaterial = ModelLibrary.material("terrain").duplicate()
	material.set_shader_parameter(&"cover_map", _texture(COVER[theme.place]))
	material.set_shader_parameter(&"cover_color", theme.ground_color)
	material.set_shader_parameter(&"soil_color", theme.soil_color)
	if theme.place == ThemeData.Place.SHORE:
		material.set_shader_parameter(&"wet_below", TerrainField.SEA_LEVEL + 0.6)
		material.set_shader_parameter(&"soil_amount", 0.1)
	if theme.place == ThemeData.Place.SNOW:
		material.set_shader_parameter(&"soil_amount", 0.12)
	return material


static func _texture(texture_name: String) -> Texture2D:
	return load("res://assets/textures/%s.png" % texture_name)


func _build_land() -> void:
	var material := land_material(_context.theme)
	var from := 30.0
	while from > -_context.end - 60.0:
		var node := MeshInstance3D.new()
		node.mesh = _land_block(from)
		node.material_override = material
		add_child(node)
		from -= BLOCK


func _land_block(from: float) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := int(BLOCK / STEP) + 1
	for r in rows:
		var z := from - r * STEP
		for x in COLUMNS:
			var h := _context.terrain.height(x, z)
			var dx := _context.terrain.height(x + 0.6, z) - _context.terrain.height(x - 0.6, z)
			var dz := _context.terrain.height(x, z + 0.6) - _context.terrain.height(x, z - 0.6)
			tool.set_normal(Vector3(-dx, 1.2, -dz).normalized())
			tool.add_vertex(Vector3(x, h, z))
	var wide := COLUMNS.size()
	for r in rows - 1:
		for c in wide - 1:
			var i := r * wide + c
			for corner: int in [i, i + wide, i + 1, i + 1, i + wide, i + wide + 1]:
				tool.add_index(corner)
	return tool.commit()


func _build_sea() -> void:
	var material := _sea_material()
	var from := 40.0
	while from > -_context.end - 160.0:
		var plane := PlaneMesh.new()
		plane.size = Vector2(300, BLOCK)
		plane.subdivide_width = 74
		plane.subdivide_depth = 13
		var node := Shapes.instance(plane, material, false)
		node.position = Vector3(0, _context.terrain.water_height(), from - BLOCK / 2.0)
		add_child(node)
		from -= BLOCK


func _sea_material() -> ShaderMaterial:
	var theme := _context.theme
	if theme.place == ThemeData.Place.PATALA:
		return ModelLibrary.material("lava")
	var material: ShaderMaterial = ModelLibrary.material("water").duplicate()
	if theme.is_storm:
		material.set_shader_parameter(&"deep_color", Color("12303c"))
		material.set_shader_parameter(&"shallow_color", Color("3f7480"))
		material.set_shader_parameter(&"swell", 0.34)
		material.set_shader_parameter(&"speed", 1.9)
		material.set_shader_parameter(&"ripple", 0.9)
		material.set_shader_parameter(&"foam_amount", 0.9)
	if theme.place == ThemeData.Place.SHORE:
		material.set_shader_parameter(&"shore_x", TerrainField.SHORE_X)
		material.set_shader_parameter(&"swell", 0.1)
	else:
		material.set_shader_parameter(&"bridge_half_width", RunRules.ROAD_HALF_WIDTH + 0.7)
	return material


func _build_road(scatter: Scatter) -> void:
	var theme := _context.theme
	var top: ShaderMaterial = ModelLibrary.material("road").duplicate()
	top.set_shader_parameter(&"surface_map", _texture(PAVING[theme.paving]))
	top.set_shader_parameter(&"road_color", theme.road_color)
	top.set_shader_parameter(&"dust_color", theme.soil_color)
	top.set_shader_parameter(&"wetness", 0.75 if theme.is_storm else 0.0)
	var base: ShaderMaterial = ModelLibrary.material("rock").duplicate()
	base.set_shader_parameter(&"tint", theme.kerb_color * 1.3)
	var from := -30.0
	for item in _context.level.items:
		if item is GapItem:
			_add_road_piece(from, item.distance, top, base)
			from = item.distance + item.rows
	_add_road_piece(from, _context.end + 60.0, top, base)
	_add_kerbs(scatter, theme)


func _add_road_piece(from: float, to: float, top: Material, base: Material) -> void:
	var middle := -(from + to) / 2.0
	var surface := Shapes.decal(top, Vector2(ROAD_WIDTH, to - from))
	surface.position.z = middle
	add_child(surface)
	var box := BoxMesh.new()
	box.size = Vector3(ROAD_WIDTH, 1.6, to - from)
	var body := Shapes.instance(box, base, false)
	body.position = Vector3(0, -0.805, middle)
	add_child(body)


func _add_kerbs(scatter: Scatter, theme: ThemeData) -> void:
	var material: ShaderMaterial = ModelLibrary.material("kerb").duplicate()
	material.set_shader_parameter(&"tint", Color("ffffff").lerp(theme.kerb_color * 1.4, 0.45) * 0.85)
	material.set_shader_parameter(&"moss", 0.5 if theme.place in [ThemeData.Place.FOREST, ThemeData.Place.GROVE] else 0.1)
	var places: Array[Transform3D] = []
	var at := -22.0
	while at < _context.end + 20.0:
		if not _context.is_in_gap(-at, 0.4):
			for side in [-1.0, 1.0]:
				var turn: float = _context.rng.randf_range(-0.08, 0.08) + (PI if _context.rng.randf() < 0.5 else 0.0)
				places.append(Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * _context.rng.randf_range(0.92, 1.12)), Vector3(side * KERB_X, -0.06, -at)))
		at += KERB_STEP
	scatter.add_model("nature/kerb", places, false, material)
