## Colours, light and weather of one place.
class_name ThemeData
extends Resource

enum Place { FOREST, HILLS, CAVE, SHORE, SETU, LANKA, SNOW, GROVE, BATTLEFIELD, PATALA }
enum Paving { EARTH, STONE, SAND }

@export var place := Place.FOREST
@export var is_night := false
@export var is_storm := false
## The city stands in flames.
@export var is_burning := false
@export var music: AudioStream

@export_group("Sky")
@export var sky_top := Color("8fa6b8")
@export var sky_horizon := Color("e9dfca")
@export_range(0.0, 1.0) var clouds := 0.5
@export var cloud_color := Color.WHITE

@export_group("Light")
@export var sun_color := Color.WHITE
@export var sun_energy := 1.6
## Height above the horizon and compass turn, in degrees.
@export var sun_angle := Vector2(42, -35)
@export var ambient_color := Color.WHITE
@export var ambient_energy := 0.8

@export_group("Fog")
@export var fog_color := Color("cfcbb4")
@export var fog_begin := 40.0
@export var fog_end := 135.0

@export_group("Ground")
@export var ground_color := Color("6d8044")
@export var soil_color := Color("8a6a48")
@export var road_color := Color("a98258")
@export var kerb_color := Color("6b5438")
@export var paving := Paving.EARTH
## Tint of the painted hills far away.
@export var far_color := Color.WHITE
