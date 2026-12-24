class_name LogView
extends ElementView

const RADIUS := 0.5

var _log := Node3D.new()


func build() -> void:
	var width := (element as SwingingTrap).width
	var trunk := Shapes.model("props/spiked_log")
	trunk.position.y = -0.55
	var holder := Node3D.new()
	holder.scale = Vector3(width, 1, 1)
	holder.add_child(trunk)
	_log.position.y = 0.55
	_log.add_child(holder)
	add_child(_log)
	var x := -width / 2.0 + 0.3
	var ring := 0
	while x < width / 2.0 - 0.1:
		for i in 5:
			var spike := Shapes.model("props/log_spike")
			var angle := i * TAU / 5.0 + ring * 0.6
			spike.position = Vector3(x, cos(angle) * RADIUS * 0.94, sin(angle) * RADIUS * 0.94)
			spike.rotation.x = angle
			_log.add_child(spike)
		x += 0.45
		ring += 1


func refresh(dt: float) -> void:
	var before := position.x
	super(dt)
	_log.rotation.x += (absf(position.x - before) + dt * 0.8) / RADIUS
