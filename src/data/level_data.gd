## One level: where it plays, how it is won and everything on the road.
class_name LevelData
extends Resource

@export var title := ""
@export var note := ""
@export var win_text := ""
@export var button_color := Color("3f7d2c")
@export var theme: ThemeData
@export var length := 480.0
## Metres per second.
@export var speed := 11.0
## Every level starts with the commander alone.
@export var starting_vanaras := 1
## Traps never take the army below this number. Used to keep the first level gentle.
@export var protected_vanaras := 0
@export var two_star_count := 60
@export var three_star_count := 120
@export var boss: BossData
@export var items: Array[LevelItem] = []


func stars_for(count: int) -> int:
	return 1 + int(count >= two_star_count) + int(count >= three_star_count)
