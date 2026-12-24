shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_opaque, diffuse_burley;

uniform sampler2D wave_map : filter_linear_mipmap, repeat_enable;
uniform vec3 water_color : source_color = vec3(0.55, 0.78, 0.82);

void fragment() {
	float a = texture(wave_map, vec2(UV.x * 3.0, UV.y * 0.7 - TIME * 0.55)).a;
	float b = texture(wave_map, vec2(UV.x * 7.0 + 0.3, UV.y * 1.1 - TIME * 0.85)).a;
	float streak = smoothstep(0.3, 0.8, a * 0.55 + b * 0.6);
	ALBEDO = mix(water_color, vec3(1.0), streak);
	EMISSION = ALBEDO * 0.12;
	ALPHA = mix(0.62, 0.96, streak) * smoothstep(0.0, 0.06, UV.y);
	ROUGHNESS = 0.35;
}
