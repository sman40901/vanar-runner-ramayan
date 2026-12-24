## One level in the menu: its number, name, and the stars already earned.
class_name LevelButton
extends Button

const STAR_FULL := preload("res://assets/icons/star_full.svg")
const STAR_EMPTY := preload("res://assets/icons/star_empty.svg")

@onready var _number: Label = %Number
@onready var _title: Label = %Title
@onready var _note: Label = %Note
@onready var _stars: HBoxContainer = %Stars


func show_level(index: int, level: LevelData) -> void:
	_number.text = str(index + 1)
	_title.text = level.title
	_note.text = level.note
	_paint(level.button_color)
	var best := SaveGame.best_army(index)
	var earned := level.stars_for(best) if best > 0 else 0
	for i in _stars.get_child_count():
		(_stars.get_child(i) as TextureRect).texture = STAR_FULL if i < earned else STAR_EMPTY
		(_stars.get_child(i) as TextureRect).modulate.a = 1.0 if i < earned else 0.35


func _paint(color: Color) -> void:
	for state in ["normal", "hover", "pressed"]:
		var box: StyleBoxFlat = get_theme_stylebox(state).duplicate()
		box.bg_color = color.darkened(0.12) if state == "pressed" else color
		add_theme_stylebox_override(state, box)
