## Simple round shadows under a crowd, for the low quality setting where real shadows are off.
class_name BlobShadows
extends MultiMeshInstance3D

var _count := 0


func _init(capacity: int) -> void:
	var plane := PlaneMesh.new()
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = plane
	multimesh.instance_count = capacity
	multimesh.visible_instance_count = 0
	material_override = ModelLibrary.material("blob_shadow")
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = CrowdRenderer.EVERYWHERE


func begin() -> void:
	_count = 0
	visible = not Settings.shadows_on()


func put(at: Vector3, radius: float) -> void:
	if not visible or _count == multimesh.instance_count:
		return
	multimesh.set_instance_transform(_count, Transform3D(Basis.from_scale(Vector3.ONE * radius * 1.3), Vector3(at.x, 0.03, at.z)))
	_count += 1


func finish() -> void:
	multimesh.visible_instance_count = _count
