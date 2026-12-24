## Small ready-made shapes and signs shared by several views.
class_name Shapes
extends RefCounted

const FONT := preload("res://assets/fonts/baloo2_extrabold.woff2")


static func model(model_name: String, casts_shadow := true) -> MeshInstance3D:
	return instance(ModelLibrary.mesh(model_name), null, casts_shadow)


static func instance(mesh: Mesh, material: Material = null, casts_shadow := true) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	if not casts_shadow:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


## A flat square lying on the road.
static func decal(material: Material, size := Vector2.ONE) -> MeshInstance3D:
	var plane := PlaneMesh.new()
	plane.size = size
	return instance(plane, material, false)


## An upright card whose foot is at the origin.
static func card(size := Vector2.ONE) -> QuadMesh:
	var quad := QuadMesh.new()
	quad.size = size
	quad.center_offset = Vector3(0, size.y / 2.0, 0)
	return quad


static func text(words: String, height: float, outline: Color, faces_camera := false) -> Label3D:
	var label := Label3D.new()
	label.text = words
	label.font = FONT
	label.font_size = 128
	label.pixel_size = height / 128.0
	label.outline_size = 34
	label.outline_modulate = outline
	label.shaded = false
	label.double_sided = false
	if faces_camera:
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = true
		label.render_priority = 6
		label.outline_render_priority = 5
	return label
