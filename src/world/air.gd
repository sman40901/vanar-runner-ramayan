## Things that float around the army: petals, sparks, rain, fireflies and birds.
class_name Air
extends Node3D

const BOX := Vector3(17, 6, 26)

var _context: WorldContext


func _init(context: WorldContext) -> void:
	_context = context
	name = "Air"


func build() -> void:
	var theme := _context.theme
	match theme.place:
		ThemeData.Place.FOREST:
			if theme.is_night:
				_float("e2ff86", 0.09, 70, Vector3(0.3, 0.15, 0), 2.6)
			else:
				_float("ffe9a8", 0.09, 60, Vector3(0.5, -0.35, 0), 1.0)
				_birds(9, Color("f7f3e8"), 0.8)
		ThemeData.Place.HILLS:
			_float("fff0cc", 0.07, 40, Vector3(1.4, -0.1, 0), 1.0)
			_birds(8, Color("4a3a30"), 1.1)
		ThemeData.Place.CAVE:
			_float("9ffff0", 0.08, 90, Vector3(0.2, 0.3, 0), 2.6)
		ThemeData.Place.SHORE:
			_float("fff0cc", 0.06, 40, Vector3(1.6, -0.1, 0), 1.0)
			_birds(10, Color.WHITE, 0.8)
		ThemeData.Place.SETU:
			if theme.is_storm:
				_rain()
			else:
				_float("ffffff", 0.07, 50, Vector3(0.9, 0.2, 0), 1.0)
				_birds(12, Color.WHITE, 0.8)
		ThemeData.Place.LANKA:
			_float("ff8a30", 0.08, 110, Vector3(0.7, 1.1, 0.3), 3.0)
			_birds(8, Color("2a0c18"), 0.9)
		ThemeData.Place.SNOW:
			_float("ffffff", 0.085, 260, Vector3(0.9, -1.7, 0.2), 1.0)
			_birds(5, Color("39424e"), 1.2)
		ThemeData.Place.GROVE when theme.is_storm:
			_rain()
			_float("8fe8ff", 0.07, 50, Vector3(0.4, 0.5, 0), 2.4)
		ThemeData.Place.GROVE:
			_float("d8ff86", 0.09, 70, Vector3(0.3, 0.15, 0), 2.4)
			_float("ff9a40", 0.06, 40, Vector3(0.4, 0.9, 0), 2.6)
		ThemeData.Place.BATTLEFIELD when theme.is_storm:
			_rain()
		ThemeData.Place.BATTLEFIELD:
			_float("ffb070", 0.06, 60, Vector3(1.2, 0.5, 0), 1.6)
			_birds(12, Color("241a1c"), 1.2)
		ThemeData.Place.PATALA:
			_float("ff7a20", 0.09, 130, Vector3(0.3, 1.4, 0), 3.2)


func _float(color: String, size: float, count: int, drift: Vector3, energy: float) -> void:
	var process := _box_process(drift)
	process.turbulence_enabled = true
	process.turbulence_noise_strength = 0.35
	process.scale_min = 0.5
	process.scale_max = 1.3
	_add_particles(process, _dot(Color(color) * energy, Vector2(size, size)), count, 7.0)


func _rain() -> void:
	var process := _box_process(Vector3(-2.5, -19, 0))
	process.particle_flag_align_y = true
	_add_particles(process, _dot(Color(0.8, 0.88, 0.95, 0.4), Vector2(0.022, 0.75), false), 420, 0.75)


func _box_process(velocity: Vector3) -> ParticleProcessMaterial:
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = BOX
	process.gravity = Vector3.ZERO
	process.direction = velocity.normalized()
	process.spread = 6.0
	process.initial_velocity_min = velocity.length() * 0.8
	process.initial_velocity_max = velocity.length() * 1.2
	return process


func _add_particles(process: ParticleProcessMaterial, mesh: Mesh, count: int, lifetime: float) -> void:
	var particles := GPUParticles3D.new()
	particles.amount = maxi(8, int(count * Settings.scenery_density()))
	particles.lifetime = lifetime
	particles.preprocess = lifetime
	particles.process_material = process
	particles.draw_pass_1 = mesh
	particles.position = Vector3(0, 6, -16)
	particles.visibility_aabb = AABB(-BOX * 2.0, BOX * 4.0)
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(particles)


func _dot(color: Color, size: Vector2, faces_camera := true) -> QuadMesh:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = color
	material.albedo_texture = _soft_dot()
	material.disable_fog = true
	if faces_camera:
		material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var quad := QuadMesh.new()
	quad.size = size
	quad.material = material
	return quad


static func _soft_dot() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color.WHITE)
	gradient.set_color(1, Color(1, 1, 1, 0))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 32
	texture.height = 32
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(0.5, 0.0)
	return texture


func _birds(count: int, color: Color, size: float) -> void:
	var flock := BirdFlock.new(count, color, size, _context.rng)
	add_child(flock)
