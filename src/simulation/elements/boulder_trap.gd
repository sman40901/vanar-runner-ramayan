## Rolls down the road towards the army.
class_name BoulderTrap
extends TrapElement

const SPEED := 8.0

var roll := 0.0


func step(dt: float, ahead: float) -> void:
	distance -= SPEED * dt
	roll += SPEED * dt
	super(dt, ahead)
