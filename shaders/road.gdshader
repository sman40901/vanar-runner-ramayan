// The road: packed earth, sand or worn paving, with softer, dirtier edges.
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D surface_map : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D soil_map : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
uniform vec3 road_color : source_color = vec3(0.6, 0.48, 0.32);
uniform vec3 dust_color : source_color = vec3(0.5, 0.4, 0.28);
uniform float texture_scale = 0.24;
uniform float bump = 1.0;
uniform float wetness : hint_range(0.0, 1.0) = 0.0;

varying vec3 spot;

void vertex() {
	spot = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec4 top = texture(surface_map, spot.xz * texture_scale);
	vec4 soil = texture(soil_map, spot.xz * 0.31);
	vec4 patches = texture(noise_map, spot.xz * 0.045);
	float side = smoothstep(1.9, 3.7, abs(spot.x) + (patches.g - 0.5) * 1.8);
	float dust = clamp(side * 0.85 + smoothstep(0.58, 0.8, patches.r) * 0.6, 0.0, 1.0);
	float blend = smoothstep(0.3, 0.7, dust + (soil.a - top.a) * 0.4);
	// Thousands of feet keep the middle light and smooth.
	float worn = 1.0 + 0.12 * (1.0 - smoothstep(0.3, 2.4, abs(spot.x)));
	vec3 color = mix(road_color * (0.35 + top.r * 1.45) * worn, dust_color * (0.4 + soil.r * 1.3), blend);
	float puddle = wetness * smoothstep(0.5, 0.62, patches.b * 0.5 + (1.0 - top.a) * 0.5);
	ALBEDO = color * (0.82 + 0.32 * patches.g) * mix(1.0, 0.45, max(puddle, wetness * 0.5));
	ROUGHNESS = mix(mix(0.93, 0.45, wetness), 0.06, puddle);
	vec2 bent = (mix(top.gb, soil.gb, blend) - 0.5) * 1.7 * bump * (1.0 - puddle);
	NORMAL = normalize((VIEW_MATRIX * vec4(bent.x, 1.0, bent.y, 0.0)).xyz);
}
