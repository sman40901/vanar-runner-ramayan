## Anything that knocks out the vanaras who touch it.
class_name TrapItem
extends LevelItem

enum Kind { SPIKED_ROCKS, ROLLING_LOG, FIRE_PIT, BOULDER, FALLING_ROCK, FLYERS }

@export var kind := Kind.SPIKED_ROCKS
@export_range(-3.0, 3.0) var x := 0.0
@export var width := 2.4
@export_group("Moving traps")
## How far it swings to each side, and how fast.
@export var reach := 2.0
@export var swing_speed := 1.5
@export_group("Fire")
## Fires with different offsets burn at different moments (0 to 1).
@export_range(0.0, 1.0) var fire_offset := 0.0
@export_group("Flyers")
@export var flyer_count := 1
