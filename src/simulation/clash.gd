## A fight between the army and one enemy group. Vanaras and enemy strength fall one for one.
class_name Clash
extends RefCounted

var enemy: EnemyElement
var time := 0.0
var _engaged: int
var _progress := 0.0


func _init(target: EnemyElement, army_size: int) -> void:
	enemy = target
	_engaged = mini(target.strength_left, army_size)


## Returns true when the enemy group is beaten.
func step(dt: float, run: RunSimulation) -> bool:
	time += dt
	_progress += maxf(16.0, _engaged / 1.2) * dt
	while _progress >= 1.0 and enemy.strength_left > 0 and run.army.size() > 0:
		_progress -= 1.0
		enemy.take_damage(1)
		if run.army.size() > run.level.protected_vanaras:
			run.lose_member(run.army.size() - 1)
		run.report(RunEvent.CLASH_BLOW, Vector3(enemy.x, 0.6, -enemy.distance))
	return enemy.strength_left <= 0
