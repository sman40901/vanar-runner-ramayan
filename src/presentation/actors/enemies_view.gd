## Draws every enemy group as a crowd, with the number that shows how strong it is.
class_name EnemiesView
extends RunView

const ENEMY_SCALE := 0.7
const SEE_AHEAD := 110.0
const CROWD_LIMIT := 90
const FLYER_SIZE := 1.25
const TAG_RED := Color("8c1d2f")

var _crowds := {}   # EnemyData -> CrowdRenderer
var _tags := {}     # EnemyElement -> Label3D
var _flyers: CrowdRenderer
var _shadows: BlobShadows


func bind(simulation: RunSimulation) -> void:
	super(simulation)
	for element in run.elements:
		var enemy := element as EnemyElement
		if not enemy:
			continue
		if not enemy.data.is_door and enemy.data not in _crowds:
			_crowds[enemy.data] = CrowdRenderer.new(ModelLibrary.mesh_of(enemy.data.model), CROWD_LIMIT, ENEMY_SCALE)
			add_child(_crowds[enemy.data])
		_add_tag(enemy)
	_flyers = CrowdRenderer.new(ModelLibrary.mesh("characters/flyer"), 12, ENEMY_SCALE)
	_shadows = BlobShadows.new(120)
	add_child(_flyers)
	add_child(_shadows)


func refresh(_dt: float) -> void:
	for crowd: CrowdRenderer in _crowds.values():
		crowd.begin()
	_flyers.begin()
	_shadows.begin()
	for element in run.elements:
		if element is EnemyElement:
			_draw_group(element)
		elif element is FlyerTrap and element.active and element.distance < run.distance + SEE_AHEAD:
			_draw_flyers(element)
	for crowd: CrowdRenderer in _crowds.values():
		crowd.finish()
	_flyers.finish()
	_shadows.finish()


func _add_tag(enemy: EnemyElement) -> void:
	var tag := Shapes.text(str(enemy.strength_left), 0.95, TAG_RED, true)
	tag.position.y = 5.9 if enemy.data.is_door else 1.15 + enemy.data.size * 1.45
	add_child(tag)
	_tags[enemy] = tag


func _draw_group(enemy: EnemyElement) -> void:
	var near := enemy.active and enemy.distance < run.distance + SEE_AHEAD
	var tag: Label3D = _tags[enemy]
	tag.visible = near and enemy.distance < run.distance + 62.0
	tag.text = str(enemy.strength_left)
	tag.position.x = enemy.x
	tag.position.z = -enemy.distance
	if not near or enemy.data.is_door:
		return
	var fighting := run.clash != null and run.clash.enemy == enemy
	var lunge := minf(1.0, run.clash.time * 3.0) if fighting else 0.0
	var moves := enemy.is_charging() if enemy.data.charge_speed > 0.0 else not enemy.data.shoots_arrows
	var pace := 6.0 if enemy.data.strength > 5 else 9.0
	var crowd: CrowdRenderer = _crowds[enemy.data]
	for member in enemy.members:
		var at := Vector3(member.x, 0.0, member.y - enemy.distance + lunge)
		var phase: float = member.z + (run.time * pace if moves else sin(run.time * 1.6 + member.z) * 0.3)
		crowd.put(at, phase, enemy.data.size, PI, 1.0 if moves else 0.0)
		_shadows.put(at, 0.3 * enemy.data.size)


func _draw_flyers(trap: FlyerTrap) -> void:
	for i in trap.count:
		var x := trap.x + (i - (trap.count - 1) / 2.0) * 1.25
		var z := -trap.distance + (i % 2) * 0.5
		var height := 0.25 + clampf((trap.distance - run.distance) / 9.0, 0.0, 1.0) * 1.9 + sin(run.time * 3.0 + i) * 0.12
		_flyers.put(Vector3(x, height, z), run.time * 9.0 + i, FLYER_SIZE, PI, 0.0)
		_shadows.put(Vector3(x, 0, z), 0.42)
