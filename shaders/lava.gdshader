// Slow rivers of molten rock: dark crust drifting over glowing cracks.
shader_type spatial;
render_mode unshaded;

#include "include/common.gdshaderinc"

uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
uniform vec3 crust_color : source_color = vec3(0.13, 0.03, 0.03);
uniform vec3 glow_color : source_color = vec3(1.0, 0.28, 0.03);
uniform vec3 heart_color : source_color = vec3(1.0, 0.78, 0.25);
uniform float speed = 0.012;

varying vec3 spot;

void vertex() {
	spot = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 drift = vec2(0.0, TIME * speed);
	vec2 warp = texture(noise_map, spot.xz * 0.03 + drift * 0.6).rg - 0.5;
	float slow = texture(noise_map, spot.xz * 0.04 + drift + warp * 0.35).r;
	float fine = texture(noise_map, spot.xz * 0.11 - drift * 1.4 + warp * 0.5).g;
	float crack = 1.0 - abs(slow * 0.8 + fine * 0.2 - 0.5) * 11.0;
	float heat = smoothstep(-0.1, 1.0, crack + 0.12 * sin(TIME * 0.8 + spot.z * 0.3));
	vec3 tone = mix(crust_color, glow_color * 1.3, smoothstep(0.1, 0.65, heat));
	ALBEDO = mix(tone, heart_color * 1.5, smoothstep(0.82, 1.05, heat));
}
