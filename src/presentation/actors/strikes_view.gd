## Red circles, arrow volleys and lightning.
class_name StrikesView
extends RunView

const CIRCLES := 6
const ARROWS_EACH := 6
const BOLT_TIME := 0.18
const BOLT_PATH: PackedVector2Array = [Vector2(0, 0), Vector2(0.35, 1.5), Vector2(-0.15, 2.7), Vector2(0.4, 4.4), Vector2(-0.1, 5.8), Vector2(0.5, 8), Vector2(0.1, 10), Vector2(0.7, 14)]

var _circles: Array[MeshInstance3D] = []
var _arrows := MultiMeshInstance3D.new()
var _bolt: MeshInstance3D
var _bolt_time := 0.0


func bind(simulation: RunSimulation) -> void:
	super(simulation)
	for i in CIRCLES:
		var circle := Shapes.decal(ModelLibrary.material("danger_circle"), Vector2.ONE * Strike.REACH * 2.15)
		add_child(circle)
		_circles.append(circle)
	_arrows.multimesh = MultiMesh.new()
	_arrows.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_arrows.multimesh.mesh = ModelLibrary.mesh("props/arrow")
	_arrows.multimesh.instance_count = CIRCLES * ARROWS_EACH
	_arrows.custom_aabb = CrowdRenderer.EVERYWHERE
	add_child(_arrows)
	_bolt = Shapes.instance(_bolt_mesh(), null, false)
	_bolt.visible = false
	add_child(_bolt)
	run.happened.connect(_on_run_event)


func refresh(dt: float) -> void:
	var shown := 0
	for i in CIRCLES:
		_circles[i].visible = i < run.strikes.size()
		if not _circles[i].visible:
			continue
		var strike := run.strikes[i]
		_circles[i].position = Vector3(strike.x, 0.05, -run.distance - 0.2)
		_circles[i].set_instance_shader_parameter(&"progress", strike.progress())
		if not strike.is_lightning():
			for a in ARROWS_EACH:
				_arrows.multimesh.set_instance_transform(shown, _arrow_at(strike, a))
				shown += 1
	_arrows.multimesh.visible_instance_count = shown
	_bolt_time -= dt
	_bolt.visible = _bolt_time > 0.0


func _arrow_at(strike: Strike, index: int) -> Transform3D:
	var from := Vector3(strike.x + 2.5 + index * 0.5, 15.0, -run.distance - 14.0) if strike.from_sky else Vector3(strike.x, 1.4, -strike.archers.distance)
	var to := Vector3(strike.x + (index - 2.5) * 0.26, 0.0, -run.distance - 0.2 + (index % 2) * 0.45)
	var u := clampf(strike.progress() * 1.15 - index * 0.025, 0.0, 1.0)
	var at := from.lerp(to, u) + Vector3(0, sin(u * PI) * 2.7, 0)
	var direction := (to - from) + Vector3(0, cos(u * PI) * PI * 2.7, 0)
	return Transform3D(Basis.looking_at(-direction.normalized()).scaled(Vector3.ONE * 0.95), at)


func _on_run_event(event: StringName, at: Vector3) -> void:
	if event == RunEvent.LIGHTNING:
		_bolt_time = BOLT_TIME
		_bolt.position = Vector3(at.x, 0, at.z)


func _bolt_mesh() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in BOLT_PATH.size() - 1:
		var a := BOLT_PATH[i]
		var b := BOLT_PATH[i + 1]
		var w := 0.05 + 0.02 * i
		for corner: Vector2 in [a - Vector2(w, 0), a + Vector2(w, 0), b + Vector2(w, 0), a - Vector2(w, 0), b + Vector2(w, 0), b - Vector2(w, 0)]:
			tool.add_vertex(Vector3(corner.x, corner.y, 0))
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(3.2, 3.4, 4.0)
	material.disable_fog = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	tool.set_material(material)
	return tool.commit()
