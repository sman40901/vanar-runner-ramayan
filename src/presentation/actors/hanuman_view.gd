## Hanuman, who flies ahead and clears the road. He is a helper and is never steered by the player.
class_name HanumanView
extends RunView

const HEIGHT := 3.6

var _figure: Actor


func bind(simulation: RunSimulation) -> void:
	super(simulation)
	_figure = Actor.named("hanuman", HEIGHT)
	add_child(_figure)
	visible = false


func refresh(_dt: float) -> void:
	visible = run.hanuman.is_flying()
	if visible:
		var u := run.hanuman.progress()
		position = Vector3(run.leader_x * (1.0 - u), 2.0 + sin(u * PI) * 4.5, -run.distance + 6.0 - u * HanumanHelp.FLIGHT_LENGTH)
		rotation.x = -0.9 + u * 0.9
		_figure.show_moment(&"jump", lerpf(0.25, 0.6, u))
