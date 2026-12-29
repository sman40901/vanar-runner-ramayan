## Sets the sun, sky, fog and colour grading of a place.
class_name SkyBuilder
extends RefCounted


static func apply(theme: ThemeData, environment: Environment, sun: DirectionalLight3D) -> void:
	_light(theme, sun)
	_sky(theme, environment)
	_fog(theme, environment)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = theme.ambient_color
	environment.ambient_light_energy = theme.ambient_energy
	environment.ambient_light_sky_contribution = 0.35
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	environment.tonemap_white = 7.0
	environment.tonemap_exposure = 0.5 if Settings.is_old_renderer() else 0.72
	environment.glow_enabled = Settings.glow_on()
	environment.glow_intensity = 0.7
	environment.glow_bloom = 0.04
	environment.glow_hdr_threshold = 1.05
	environment.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	environment.adjustment_enabled = true
	environment.adjustment_saturation = 1.12
	environment.adjustment_contrast = 1.04


static func _light(theme: ThemeData, sun: DirectionalLight3D) -> void:
	sun.light_color = theme.sun_color
	sun.light_energy = theme.sun_energy
	sun.rotation_degrees = Vector3(-theme.sun_angle.x, theme.sun_angle.y, 0)
	sun.shadow_enabled = Settings.shadows_on()
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 62.0
	sun.directional_shadow_split_1 = 0.34
	sun.directional_shadow_blend_splits = true
	sun.shadow_blur = 1.2
	sun.shadow_opacity = 0.88


static func _sky(theme: ThemeData, environment: Environment) -> void:
	var material: ShaderMaterial = ModelLibrary.material("sky").duplicate()
	material.set_shader_parameter(&"top_color", theme.sky_top)
	material.set_shader_parameter(&"horizon_color", theme.sky_horizon)
	material.set_shader_parameter(&"ground_color", theme.fog_color)
	material.set_shader_parameter(&"cloud_color", theme.cloud_color)
	material.set_shader_parameter(&"cloud_amount", theme.clouds)
	material.set_shader_parameter(&"stars", 1.0 if theme.is_night else 0.0)
	material.set_shader_parameter(&"disc_size", 0.0 if theme.place in [ThemeData.Place.CAVE, ThemeData.Place.PATALA] or theme.is_storm else (0.085 if theme.is_night else 0.035))
	var sky := Sky.new()
	sky.sky_material = material
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky


static func _fog(theme: ThemeData, environment: Environment) -> void:
	environment.fog_enabled = true
	environment.fog_mode = Environment.FOG_MODE_DEPTH
	environment.fog_light_color = theme.fog_color
	environment.fog_light_energy = 1.0
	environment.fog_density = 1.0
	environment.fog_depth_begin = theme.fog_begin
	environment.fog_depth_end = theme.fog_end
	environment.fog_depth_curve = 1.2
	environment.fog_sky_affect = 0.0
	environment.fog_sun_scatter = 0.08
