## Draws the commander, the army and the vanaras who hold the bridge.
class_name ArmyView
extends RunView

const VANARA_SCALE := 0.66
const COMMANDER_HEIGHT := 2.25
## One stride of the walking movement is a full circle of a vanara's phase.
const CHEER_PACE := 7.0
## Only the last rows, closest to the camera, use the detailed model.
const NEAR_ROWS := 2.4
const NEAR_LIMIT := 60
const SHOW_BEHIND := 9.0

var _commander: Actor
var _near: CrowdRenderer
var _far: CrowdRenderer
var _shadows: BlobShadows


func bind(simulation: RunSimulation) -> void:
	super(simulation)
	_commander = Actor.named("vanara_guard", COMMANDER_HEIGHT)
	_commander.brighten(1.9)
	_near = CrowdRenderer.new(ModelLibrary.crowd("vanara_near"), NEAR_LIMIT, VANARA_SCALE)
	_far = CrowdRenderer.new(ModelLibrary.crowd("vanara_far"), Army.MAX_SIZE + 120, VANARA_SCALE)
	_shadows = BlobShadows.new(Army.MAX_SIZE + 120)
	for node: Node3D in [_commander, _near, _far, _shadows]:
		add_child(node)


func refresh(_dt: float) -> void:
	_near.begin()
	_far.begin()
	_shadows.begin()
	_commander.visible = run.army.size() > 0
	var cheering := run.phase == RunSimulation.Phase.WON
	var rear := -9.0
	for member in run.army.members:
		rear = maxf(rear, member.z)
	for i in run.army.members.size():
		_draw_member(i, run.army.members[i], cheering, rear)
	for element in run.elements:
		if element is GapElement:
			_draw_bridge_holders(element)
	_near.finish()
	_far.finish()
	_shadows.finish()


func _draw_member(index: int, member: Army.Member, cheering: bool, rear: float) -> void:
	var at := Vector3(member.x, 0.0, member.z - run.distance)
	var turn := 0.0
	if cheering:
		at.y = absf(sin(run.time * 7.0 + member.phase)) * 0.6
		turn = PI + (sin(member.phase * 9.0) * 0.25 if index > 0 else 0.0)
	var pace := 0.0 if cheering else 1.0
	var phase := member.phase + (run.time * CHEER_PACE if cheering else 0.0)
	_shadows.put(at, 0.36 if index == 0 else 0.27)
	if index == 0:
		_commander.position = at + Vector3(0, absf(cos(phase)) * 0.045 * pace, 0)
		_commander.rotation = Vector3(-0.16 * pace, turn, sin(phase) * 0.035 * pace)
		var movement := &"attack_1" if cheering else &"walk"
		_commander.show_loop(movement, phase / TAU * _commander.length_of(movement))
	elif cheering or member.z > rear - NEAR_ROWS:
		_near.put(at, phase, 1.0, turn, pace, member.tint)
	else:
		_far.put(at, phase, 1.0, turn, pace, member.tint)


func _draw_bridge_holders(gap: GapElement) -> void:
	for row in gap.laid:
		if row.distance > run.distance - SHOW_BEHIND:
			var at := Vector3(row.x + row.side * 1.95, 0.02 + absf(sin(run.time * 6.0 + row.phase)) * 0.18, -row.distance)
			_far.put(at, row.phase + run.time * 6.0, 1.0, row.side * 1.2, 0.0, row.tint)
