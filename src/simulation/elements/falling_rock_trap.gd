## Drops from the cave roof when the army comes near. Its shadow shows where.
class_name FallingRockTrap
extends TrapElement

const DROP_AHEAD := 13.0
const GRAVITY := 34.0

var height := 16.0
var _speed := 0.0


func step(dt: float, ahead: float) -> void:
	if ahead < DROP_AHEAD and height > 0.0:
		_speed += GRAVITY * dt
		height = maxf(0.0, height - _speed * dt)
		if height == 0.0:
			run.report(RunEvent.ROCK_LANDED, position(0.3))
	if height < 1.5:
		super(dt, ahead)


## How dark the shadow on the road is, from 0 to 1.
func shadow_strength() -> float:
	return clampf((26.0 - (distance - run.distance)) / 26.0, 0.0, 1.0)
