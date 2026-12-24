## One figure on its own, such as the commander or Hanuman, with real fur when the quality setting allows it.
class_name Figure
extends Node3D

const FUR_SURFACE := "fur"

var _body := MeshInstance3D.new()


func _init(model: Mesh, size := 1.0, fur_length := 0.036) -> void:
	_body.mesh = model
	_body.scale = Vector3.ONE * size
	add_child(_body)
	set_pose(0.0, 0.0, 0.0)
	_grow_fur(fur_length)


## The running phase, how hard it runs and how much it cheers (0 to 1).
func set_pose(phase: float, run: float, cheer: float) -> void:
	_body.set_instance_shader_parameter(&"solo_pose", Vector4(phase, run, cheer, 1.0))


## Fur is the same surface drawn again a few times, each layer a little higher and thinner.
func _grow_fur(fur_length: float) -> void:
	var layers := Settings.fur_layers()
	if layers == 0:
		return
	for surface in _body.mesh.get_surface_count():
		if (_body.mesh as ArrayMesh).surface_get_name(surface) != FUR_SURFACE:
			continue
		var skin: ShaderMaterial = _body.mesh.surface_get_material(surface).duplicate()
		_body.set_surface_override_material(surface, skin)
		var below: ShaderMaterial = skin
		for i in layers:
			var layer: ShaderMaterial = ModelLibrary.material("fur_shell").duplicate()
			layer.set_shader_parameter(&"height", float(i + 1) / layers)
			layer.set_shader_parameter(&"fur_length", fur_length)
			below.next_pass = layer
			below = layer
