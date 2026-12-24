## Everything the world builders share while one level is built.
class_name WorldContext
extends RefCounted

var level: LevelData
var theme: ThemeData
var terrain: TerrainField
var rng := RandomNumberGenerator.new()
## The scenery runs a little past the finish.
var end: float
## Places already taken by large things: x, z and radius.
var reserved: Array[Vector3] = []


func _init(level_data: LevelData) -> void:
	level = level_data
	theme = level.theme
	rng.seed = hash(level.title)
	terrain = TerrainField.new(theme.place, rng.seed % 100000)
	end = level.length + 70.0


func reserve(x: float, z: float, radius: float) -> void:
	reserved.append(Vector3(x, z, radius))


func is_free(x: float, z: float) -> bool:
	for spot in reserved:
		if absf(spot.x - x) < spot.z and absf(spot.y - z) < spot.z:
			return false
	return true


## True when open sea lies here because the army has to build a bridge.
func is_in_gap(z: float, margin := 0.0) -> bool:
	for item in level.items:
		var gap := item as GapItem
		if gap and -z > gap.distance - margin and -z < gap.distance + gap.rows + margin:
			return true
	return false
