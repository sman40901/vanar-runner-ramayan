## The height of the land at any point. The ground mesh and everything standing on it ask the same field.
class_name TerrainField
extends RefCounted

const ROAD_LEVEL := -0.25
const SEA_LEVEL := -1.1

## Where hills start and end growing, and how high they get, for each place.
const PROFILES := {
	ThemeData.Place.FOREST: {"from": 8.0, "to": 42.0, "rise": 5.5, "bumps": 1.0},
	ThemeData.Place.HILLS: {"from": 7.5, "to": 45.0, "rise": 13.0, "bumps": 1.5},
	ThemeData.Place.CAVE: {"from": 8.5, "to": 17.0, "rise": 15.0, "bumps": 1.0},
	ThemeData.Place.SHORE: {"from": 7.0, "to": 40.0, "rise": 3.0, "bumps": 0.8},
	ThemeData.Place.LANKA: {"from": 12.0, "to": 50.0, "rise": 3.0, "bumps": 0.3},
	ThemeData.Place.SNOW: {"from": 8.0, "to": 48.0, "rise": 17.0, "bumps": 1.2},
	ThemeData.Place.GROVE: {"from": 9.0, "to": 42.0, "rise": 6.0, "bumps": 1.0},
	ThemeData.Place.BATTLEFIELD: {"from": 14.0, "to": 60.0, "rise": 3.5, "bumps": 0.9},
	ThemeData.Place.PATALA: {"from": 13.0, "to": 21.0, "rise": 16.0, "bumps": 1.0},
}
## In Patala a river of fire runs on both sides, between these distances from the road.
const LAVA_FROM := 6.6
const LAVA_TO := 12.6
## On the beach the sea begins this far to the right of the road.
const SHORE_X := 11.0

var place: ThemeData.Place
var _noise := FastNoiseLite.new()


func _init(for_place: ThemeData.Place, random_seed: int) -> void:
	place = for_place
	_noise.seed = random_seed
	_noise.frequency = 0.045


func has_ground() -> bool:
	return place != ThemeData.Place.SETU


func height(x: float, z: float) -> float:
	if not has_ground():
		return SEA_LEVEL
	var profile: Dictionary = PROFILES[place]
	var away := smoothstep(profile.from, profile.to, absf(x))
	var wild := _noise.get_noise_2d(x, z)
	var land: float = ROAD_LEVEL + away * profile.rise * (0.65 + 0.7 * wild) + smoothstep(4.0, 9.0, absf(x)) * wild * profile.bumps * 0.5
	if place == ThemeData.Place.SHORE and x > 6.0:
		land = lerpf(ROAD_LEVEL + wild * 0.2, SEA_LEVEL - 1.5, smoothstep(6.5, 20.0, x))
	if place == ThemeData.Place.PATALA:
		land -= 1.9 * smoothstep(LAVA_FROM - 0.9, LAVA_FROM + 0.5, absf(x) + wild) * (1.0 - smoothstep(LAVA_TO - 0.6, LAVA_TO + 1.0, absf(x) + wild))
	return land


## Where still water or lava stands, or -1000 when there is none.
func water_height() -> float:
	match place:
		ThemeData.Place.SHORE: return SEA_LEVEL + 0.35
		ThemeData.Place.SETU, ThemeData.Place.PATALA: return SEA_LEVEL
	return -1000.0
