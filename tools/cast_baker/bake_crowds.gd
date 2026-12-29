## Turns rigged characters into light models that can be drawn hundreds of times in one draw call.
## Each one gets fewer triangles and a motion texture that holds every vertex for every frame of two movements,
## so the graphics chip needs no skeleton.
## Run:  godot --headless --path . -s tools/cast_baker/bake_crowds.gd -- <folder with the .glb files> [name ...]
## Afterwards open the project once, or run it with --import, so that Godot imports the pictures.
extends SceneTree

const OUT := "res://assets/models/crowds/"
const SHADER := "res://shaders/crowd_figure.gdshader"
const FRAMES := 16
const TEXTURE_SIZE := 512

## name: [source, height in metres, triangles, moving clip, resting clip, tone (if any)]
const CROWDS := {
	"vanara_near": ["vanara_scout", 2.0, 2700, "walk", "attack_1", Vector3(2.0, 2.5, 2.2)],
	"vanara_far": ["vanara_scout", 2.0, 900, "walk", "attack_1", Vector3(2.0, 2.5, 2.2)],
	"rakshasa_grunt": ["rakshasa_grunt", 2.0, 2700, "walk", "idle"],
	"lanka_soldier": ["lanka_soldier", 2.0, 2700, "walk", "idle"],
	"rakshasa_archer": ["rakshasa_archer", 2.0, 2700, "walk", "attack_1"],
	"rakshasa_elite": ["rakshasa_elite", 2.0, 3000, "walk", "idle"],
	"cave_demon": ["cave_demon", 2.0, 2700, "walk", "idle"],
	"vajradamshtra": ["vajradamshtra", 2.0, 5000, "walk", "idle"],
	"mahodara": ["mahodara", 2.0, 5000, "walk", "idle"],
	"war_elephant": ["war_elephant", 2.0, 4000, "walk", "idle"],
	"wild_beast": ["wild_beast", 1.35, 2600, "walk", "idle"],
	"giant_bat": ["giant_bat", 1.2, 2600, "walk", "idle"],
}


func _initialize() -> void:
	_bake_all()


func _bake_all() -> void:
	await process_frame   # animations only move a skeleton once the tree is running
	var args := OS.get_cmdline_user_args()
	for crowd: String in CROWDS:
		if args.size() == 1 or crowd in args.slice(1):
			_bake(crowd, args[0].path_join(CROWDS[crowd][0] + ".glb"), CROWDS[crowd])
	quit()


func _bake(crowd: String, file: String, recipe: Array) -> void:
	var state := GLTFState.new()
	var document := GLTFDocument.new()
	assert(document.append_from_file(file, state) == OK, "can't read " + file)
	var scene := document.generate_scene(state)
	root.add_child(scene)
	var body: MeshInstance3D = scene.find_children("*", "MeshInstance3D", true, false)[0]
	var skeleton: Skeleton3D = scene.find_children("*", "Skeleton3D", true, false)[0]
	var player: AnimationPlayer = scene.find_children("*", "AnimationPlayer", true, false)[0]
	var source := body.mesh.surface_get_arrays(0)
	var indices := _simplify(source, recipe[2])

	# Keep only the vertices that are still used.
	var kept := {}
	var new_indices: PackedInt32Array = []
	for index in indices:
		if index not in kept:
			kept[index] = kept.size()
		new_indices.append(kept[index])
	var old: Array = kept.keys()
	var uvs: PackedVector2Array = []
	var columns: PackedVector2Array = []   # which column of the motion texture belongs to each vertex
	for index: int in old:
		uvs.append(source[Mesh.ARRAY_TEX_UV][index])
		columns.append(Vector2(columns.size(), 0))

	# Every model faces away from the camera (-Z) and stands on the ground.
	var fit := Transform3D(Basis(Vector3.UP, PI) * (float(recipe[1]) / body.mesh.get_aabb().size.y), Vector3.ZERO)
	var motion := Image.create(old.size(), FRAMES * 4, false, Image.FORMAT_RGBAH)
	var first_points: PackedVector3Array = []
	var first_normals: PackedVector3Array = []
	for clip in 2:
		var animation: String = recipe[3 + clip]
		player.play(animation)
		for frame in FRAMES:
			player.seek(player.get_animation(animation).length * frame / FRAMES, true)
			skeleton.force_update_all_bone_transforms()
			var bones := _bone_transforms(skeleton, body.skin, fit)
			for i in old.size():
				var moved := _skin(source, old[i], bones)
				motion.set_pixel(i, clip * FRAMES * 2 + frame, Color(moved[0].x, moved[0].y, moved[0].z))
				motion.set_pixel(i, clip * FRAMES * 2 + FRAMES + frame, Color(moved[1].x, moved[1].y, moved[1].z))
				if clip == 0 and frame == 0:
					first_points.append(moved[0])
					first_normals.append(moved[1])

	var picture: Image = body.mesh.surface_get_material(0).albedo_texture.get_image()
	picture.clear_mipmaps()
	picture.resize(TEXTURE_SIZE, TEXTURE_SIZE, Image.INTERPOLATE_LANCZOS)
	picture.convert(Image.FORMAT_RGB8)
	var picture_file: String = OUT + recipe[0] + ".png"
	picture.save_png(picture_file)

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = first_points
	arrays[Mesh.ARRAY_NORMAL] = first_normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_TEX_UV2] = columns
	arrays[Mesh.ARRAY_INDEX] = new_indices
	var levels := ImporterMesh.new()
	levels.add_surface(Mesh.PRIMITIVE_TRIANGLES, arrays)
	levels.generate_lods(60.0, 60.0, [])   # Godot picks a simpler version by itself when a crowd is far away
	var mesh := levels.get_mesh()
	var material := ShaderMaterial.new()
	material.shader = load(SHADER)
	material.set_shader_parameter(&"motion", ImageTexture.create_from_image(motion))
	if recipe.size() > 5:
		material.set_shader_parameter(&"tone", recipe[5])
	if ResourceLoader.exists(picture_file):
		material.set_shader_parameter(&"picture", load(picture_file))
	mesh.surface_set_material(0, material)
	ResourceSaver.save(mesh, OUT + crowd + ".res", ResourceSaver.FLAG_COMPRESS)
	print("%-16s %5d triangles  %5d vertices" % [crowd, new_indices.size() / 3, old.size()])
	scene.free()


## Picks the simplified version closest to the wanted number of triangles.
func _simplify(source: Array, triangles: int) -> PackedInt32Array:
	var importer := ImporterMesh.new()
	importer.add_surface(Mesh.PRIMITIVE_TRIANGLES, source)
	importer.generate_lods(60.0, 60.0, [])
	var best: PackedInt32Array = source[Mesh.ARRAY_INDEX]
	var sizes := [best.size() / 3]
	for i in importer.get_surface_lod_count(0):
		var level := importer.get_surface_lod_indices(0, i)
		sizes.append(level.size() / 3)
		if absi(level.size() / 3 - triangles) < absi(best.size() / 3 - triangles):
			best = level
	print("  sizes ", sizes)
	return best


func _bone_transforms(skeleton: Skeleton3D, skin: Skin, fit: Transform3D) -> Array[Transform3D]:
	var result: Array[Transform3D] = []
	for i in skin.get_bind_count():
		var bone := skin.get_bind_bone(i)
		if bone < 0:
			bone = skeleton.find_bone(skin.get_bind_name(i))
		result.append(fit * skeleton.get_bone_global_pose(bone) * skin.get_bind_pose(i))
	return result


func _skin(source: Array, vertex: int, bones: Array[Transform3D]) -> Array[Vector3]:
	var point := Vector3.ZERO
	var normal := Vector3.ZERO
	for i in 4:
		var weight: float = source[Mesh.ARRAY_WEIGHTS][vertex * 4 + i]
		if weight > 0.0:
			var bone := bones[source[Mesh.ARRAY_BONES][vertex * 4 + i]]
			point += bone * source[Mesh.ARRAY_VERTEX][vertex] * weight
			normal += bone.basis * source[Mesh.ARRAY_NORMAL][vertex] * weight
	return [point, normal.normalized()]
