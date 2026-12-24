## Flames for braziers, campfires and fire pits, drawn together.
class_name Flames
extends MultiMeshInstance3D


func _init(places: Array[Vector3], size := Vector2(0.9, 1.7)) -> void:
	name = "Flames"
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = Shapes.card()
	multimesh.instance_count = places.size()
	for i in places.size():
		multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(size.x, size.y, size.x)), places[i]))
	material_override = ModelLibrary.material("flame")
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
