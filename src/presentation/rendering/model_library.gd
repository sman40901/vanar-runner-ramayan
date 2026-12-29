## Finds sculpted models by name and dresses each surface with the material of the same name.
class_name ModelLibrary
extends RefCounted

const MODEL := "res://assets/models/%s.glb"
const CROWD := "res://assets/models/crowds/%s.res"
const MATERIAL := "res://materials/%s.tres"
## Surface names used by the asset sculptor, where they differ from the material file.
const ALIASES := {"solid": "prop"}

static var _meshes := {}


## For example mesh("nature/palm").
static func mesh(model_name: String) -> Mesh:
	return mesh_of(load(MODEL % model_name))


static func mesh_of(scene: PackedScene) -> Mesh:
	if scene not in _meshes:
		var root := scene.instantiate()
		var found := _first_mesh(root)
		for surface in found.get_surface_count():
			var name := found.surface_get_material(surface).resource_name
			found.surface_set_material(surface, material(ALIASES.get(name, name)))
		_meshes[scene] = found
		root.free()
	return _meshes[scene]


## A light character made for crowds by tools/cast_baker, for example crowd("vanara_far").
static func crowd(character: String) -> Mesh:
	return load(CROWD % character)


static func material(material_name: String) -> ShaderMaterial:
	return load(MATERIAL % material_name)


static func _first_mesh(node: Node) -> ArrayMesh:
	if node is MeshInstance3D:
		return node.mesh
	for child in node.get_children():
		var found := _first_mesh(child)
		if found:
			return found
	return null
