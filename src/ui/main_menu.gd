## The first screen: every level, and the settings.
class_name MainMenu
extends Control

signal level_chosen(index: int)

const LEVEL_BUTTON := preload("res://scenes/ui/level_button.tscn")
const QUALITY_NAMES := ["Graphics: low", "Graphics: balanced", "Graphics: high"]
const WIDE := 1.0   # width / height from which the levels get more columns
const LIST_SHARE := 0.5   # of the screen height; the rest shows Hanuman

@onready var _scroll: ScrollContainer = %Scroll
@onready var _levels: GridContainer = %Levels
@onready var _sound: Button = %Sound
@onready var _music: Button = %Music
@onready var _quality: Button = %Quality


func _ready() -> void:
	_sound.pressed.connect(func() -> void: Settings.sound_on = not Settings.sound_on)
	_music.pressed.connect(func() -> void: Settings.music_on = not Settings.music_on)
	_quality.pressed.connect(func() -> void: Settings.quality = (Settings.quality + 1) % 3 as Settings.Quality)
	Settings.changed.connect(_show_settings)
	resized.connect(_fit_columns)
	_show_settings()
	_fit_columns()


func show_levels(catalog: LevelCatalog) -> void:
	for old in _levels.get_children():
		old.queue_free()
	for i in catalog.levels.size():
		var button: LevelButton = LEVEL_BUTTON.instantiate()
		_levels.add_child(button)
		button.show_level(i, catalog.levels[i])
		button.pressed.connect(func() -> void: level_chosen.emit(i))


func _show_settings() -> void:
	_sound.icon = load("res://assets/icons/sound_%s.svg" % ("on" if Settings.sound_on else "off"))
	_music.icon = load("res://assets/icons/music_%s.svg" % ("on" if Settings.music_on else "off"))
	_quality.text = QUALITY_NAMES[Settings.quality]


func _fit_columns() -> void:
	_levels.columns = 5 if size.x / size.y > WIDE else 2
	_scroll.custom_minimum_size.y = roundf(size.y * LIST_SHARE)
