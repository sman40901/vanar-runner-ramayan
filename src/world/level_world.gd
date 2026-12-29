## Builds everything around the road for one level: land, sky, scenery and horizon. It holds no game rules.
class_name LevelWorld
extends Node3D

@export var environment: WorldEnvironment
@export var sun: DirectionalLight3D

var context: WorldContext
var _follows: Array[Node3D] = []   # what moves along with the army


func build(level: LevelData) -> void:
	clear()
	context = WorldContext.new(level)
	SkyBuilder.apply(level.theme, environment.environment, sun)
	_set_moss(level.theme)
	var scatter := Scatter.new(context)
	add_child(scatter)
	var ground := GroundBuilder.new(context)
	add_child(ground)
	ground.build(scatter)
	var scenery := _create_scenery(level.theme.place, scatter)
	add_child(scenery)
	scenery.build()
	if not level.boss:
		var arch := Shapes.model("props/finish_arch")
		arch.position.z = -level.length
		add_child(arch)
	var horizon := Horizon.new(context)
	add_child(horizon)
	var air := Air.new(context)
	add_child(air)
	air.build()
	_follows = [horizon, air]


func _create_scenery(place: ThemeData.Place, scatter: Scatter) -> Scenery:
	match place:
		ThemeData.Place.HILLS: return HillsScenery.new(context, scatter)
		ThemeData.Place.CAVE: return CaveScenery.new(context, scatter)
		ThemeData.Place.SHORE: return ShoreScenery.new(context, scatter)
		ThemeData.Place.SETU: return SetuScenery.new(context, scatter)
		ThemeData.Place.LANKA: return LankaScenery.new(context, scatter)
		ThemeData.Place.SNOW: return SnowScenery.new(context, scatter)
		ThemeData.Place.GROVE: return GroveScenery.new(context, scatter)
		ThemeData.Place.BATTLEFIELD: return BattlefieldScenery.new(context, scatter)
		ThemeData.Place.PATALA: return PatalaScenery.new(context, scatter)
	return ForestScenery.new(context, scatter)


func clear() -> void:
	_follows = []
	for child in get_children():
		if child != environment and child != sun:
			remove_child(child)
			child.queue_free()


func follow(distance: float) -> void:
	for node in _follows:
		node.position.z = -distance


## Forest temples are overgrown; the sea and Lanka's walls are clean.
func _set_moss(theme: ThemeData) -> void:
	var growth: float = {ThemeData.Place.FOREST: 0.85, ThemeData.Place.HILLS: 0.45, ThemeData.Place.CAVE: 0.25, ThemeData.Place.GROVE: 0.7}.get(theme.place, 0.0)
	for material_name: String in ["prop", "rock", "bark"]:
		ModelLibrary.material(material_name).set_shader_parameter(&"moss", growth)
	ModelLibrary.material("rock").set_shader_parameter(&"tint", {ThemeData.Place.CAVE: Color("7d9aa6"), ThemeData.Place.LANKA: Color("a0686a"), ThemeData.Place.SHORE: Color("ffe2b8"), ThemeData.Place.SNOW: Color("d4e2f2"), ThemeData.Place.BATTLEFIELD: Color("b89a86"), ThemeData.Place.PATALA: Color("6a4a50")}.get(theme.place, Color.WHITE))
	ModelLibrary.material("prop").set_shader_parameter(&"glow_energy", 1.3 if theme.place == ThemeData.Place.CAVE else 2.2)
