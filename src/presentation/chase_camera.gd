## Follows the army from behind and above, steps back for a boss and shakes on heavy blows.
class_name ChaseCamera
extends Camera3D

const HEIGHT := 7.6
const BEHIND := 9.4
const LOOK_AHEAD := 9.0
const BOSS_STEP_BACK := 2.4
const FOV_TALL := 58.0
const FOV_WIDE := 46.0

var _shake := 0.0
var _boss_view := 0.0


func shake(strength: float) -> void:
	_shake = maxf(_shake, strength)


func refresh(run: RunSimulation, dt: float) -> void:
	var size := get_viewport().get_visible_rect().size
	fov = FOV_TALL if size.x / size.y < 0.75 else FOV_WIDE
	_boss_view = move_toward(_boss_view, 1.0 if run.boss else 0.0, dt * 1.6)
	_shake = maxf(0.0, _shake - dt)
	var back := BOSS_STEP_BACK * _boss_view
	var jolt := Vector3(randf_range(-_shake, _shake) * 0.6, randf_range(-_shake, _shake) * 0.5, 0)
	position = Vector3(run.leader_x * 0.45, HEIGHT + back * 0.6, -run.distance + BEHIND + back) + jolt
	look_at(Vector3(run.leader_x * 0.3, lerpf(0.6, 2.4, _boss_view), -run.distance - LOOK_AHEAD))
