## Hanuman, who flies ahead and clears the road. He is a helper and is never steered by the player.
class_name HanumanView
extends RunView

const SIZE := 1.9

var _figure: Figure


func bind(simulation: RunSimulation) -> void:
	super(simulation)
	_figure = Figure.new(ModelLibrary.mesh("characters/hanuman_flying"), SIZE)
	add_child(_figure)
	visible = false


func refresh(_dt: float) -> void:
	visible = run.hanuman.is_flying()
	if visible:
		var u := run.hanuman.progress()
		position = Vector3(run.leader_x * (1.0 - u), 2.0 + sin(u * PI) * 4.5, -run.distance + 6.0 - u * HanumanHelp.FLIGHT_LENGTH)
		rotation.x = -0.5 + u * 0.9
