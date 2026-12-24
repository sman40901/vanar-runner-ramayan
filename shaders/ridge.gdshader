// Hills at the edge of the world, painted in haze.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;

uniform sampler2D rock_map : filter_linear_mipmap, repeat_enable;
uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
uniform vec3 top_color : source_color = vec3(0.6, 0.7, 0.7);
uniform vec3 haze_color : source_color = vec3(0.85, 0.85, 0.78);
uniform float haze : hint_range(0.0, 1.0) = 0.5;

void fragment() {
	// UV.y runs from 0 on the crest to 1 at the foot.
	float detail = texture(rock_map, UV * vec2(9.0, 1.3)).r - 0.4;
	float slopes = texture(noise_map, UV * vec2(3.0, 0.5)).g - 0.5;
	vec3 color = top_color * (1.0 + (detail * 0.7 + slopes * 0.7) * (1.0 - haze));
	ALBEDO = mix(color, haze_color, clamp(haze * 0.6 + smoothstep(0.25, 0.95, UV.y), 0.0, 1.0));
}
