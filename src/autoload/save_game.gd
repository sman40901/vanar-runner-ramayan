## Remembers the best army for each level.
extends Node

const PATH := "user://progress.cfg"
const SECTION := "best_army"

var _file := ConfigFile.new()


func _ready() -> void:
	_file.load(PATH)   # missing on the first start, which is fine


## 0 when the level has not been won yet.
func best_army(level_index: int) -> int:
	return _file.get_value(SECTION, str(level_index), 0)


## Returns true when this is a new best.
func record_win(level_index: int, army_size: int) -> bool:
	if army_size <= best_army(level_index):
		return false
	_file.set_value(SECTION, str(level_index), army_size)
	_file.save(PATH)
	return true
