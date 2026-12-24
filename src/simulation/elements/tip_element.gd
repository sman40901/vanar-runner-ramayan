class_name TipElement
extends LevelElement

var text: String


func _init(item: TipItem, simulation: RunSimulation) -> void:
	super(item, simulation)
	text = item.text


func step(_dt: float, ahead: float) -> void:
	if ahead <= 0.0:
		active = false
		run.tip_requested.emit(text, 2.6)
