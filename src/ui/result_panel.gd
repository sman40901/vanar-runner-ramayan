## Shown when a level ends: stars, what happened, and where to go next.
class_name ResultPanel
extends PanelContainer

signal replay_pressed
signal next_pressed
signal levels_pressed

const STAR_FULL := preload("res://assets/icons/star_full.svg")
const STAR_EMPTY := preload("res://assets/icons/star_empty.svg")

@onready var _stars: HBoxContainer = %Stars
@onready var _heading: Label = %Heading
@onready var _text: Label = %Text
@onready var _replay: Button = %Replay
@onready var _next: Button = %Next


func _ready() -> void:
	_replay.pressed.connect(replay_pressed.emit)
	_next.pressed.connect(next_pressed.emit)
	%LevelList.pressed.connect(levels_pressed.emit)


func show_win(level: LevelData, army_size: int, has_next: bool) -> void:
	var earned := level.stars_for(army_size)
	var goal := "Three stars!"
	if earned < 3:
		goal = "Reach %d for %d stars." % [level.two_star_count if earned == 1 else level.three_star_count, earned + 1]
	_show(level.win_text, "%d vanaras with you. %s" % [army_size, goal], earned, has_next)


func show_loss(title: String, text: String) -> void:
	_show(title, text, 0, false)


func _show(title: String, text: String, stars: int, has_next: bool) -> void:
	_heading.text = title
	_text.text = text
	for i in _stars.get_child_count():
		(_stars.get_child(i) as TextureRect).texture = STAR_FULL if i < stars else STAR_EMPTY
	_next.visible = has_next
	_replay.theme_type_variation = &"" if has_next else &"MainButton"
	show()
