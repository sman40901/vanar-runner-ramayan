## Remembers the best army for each level, by the level's own name, so levels can be added or moved.
extends Node

const PATH := "user://progress.cfg"
const SECTION := "best_army"
## The first version of the game saved these levels by their position.
const FIRST_LEVELS := ["kishkindha_forest", "rishyamukha_hills", "swayamprabhas_cave", "march_to_sea", "ram_setu",
	"five_days_of_setu", "suvela_by_moonlight", "gates_of_lanka", "kumbhakarna", "ravan"]

var _file := ConfigFile.new()


func _ready() -> void:
	_file.load(PATH)   # missing on the first start, which is fine
	_rename_old_entries()


## 0 when the level has not been won yet.
func best_army(level: LevelData) -> int:
	return _file.get_value(SECTION, _key(level), 0)


## Returns true when this is a new best.
func record_win(level: LevelData, army_size: int) -> bool:
	if army_size <= best_army(level):
		return false
	_file.set_value(SECTION, _key(level), army_size)
	_file.save(PATH)
	return true


## "res://data/levels/20_ravan.tres" becomes "ravan".
func _key(level: LevelData) -> String:
	return level.resource_path.get_file().get_basename().substr(3)


func _rename_old_entries() -> void:
	for i in FIRST_LEVELS.size():
		if _file.has_section_key(SECTION, str(i)):
			_file.set_value(SECTION, FIRST_LEVELS[i], _file.get_value(SECTION, str(i)))
			_file.erase_section_key(SECTION, str(i))
