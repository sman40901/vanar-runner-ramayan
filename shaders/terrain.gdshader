// The land beside the road: a cover (grass, sand or stone) worn down to soil near the path and on slopes.
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

#include "include/common.gdshaderinc"

uniform sampler2D cover_map : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D soil_map : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
uniform vec3 cover_color : source_color = vec3(0.4, 0.5, 0.25);
uniform vec3 soil_color : source_color = vec3(0.5, 0.4, 0.28);
uniform float road_edge = 4.0;
uniform float soil_amount : hint_range(0.0, 1.0) = 0.4;
// Below this height the ground is wet, for beaches.
uniform float wet_below = -100.0;

varying vec3 spot;
varying vec3 facing;

void vertex() {
	spot = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	facing = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec3 n = normalize(facing);
	vec4 patches = texture(noise_map, spot.xz * 0.021);
	vec4 patches_small = texture(noise_map, spot.xz * 0.11);
	vec4 cover = texture(cover_map, spot.xz * 0.27);
	vec4 cover_far = texture(cover_map, spot.zx * 0.061);
	vec4 soil = texture(soil_map, spot.xz * 0.3);

	float worn = soil_amount * smoothstep(0.42, 0.7, patches.r * 0.6 + patches_small.g * 0.45);
	worn = max(worn, 1.0 - smoothstep(road_edge, road_edge + 1.3, abs(spot.x) + (patches_small.g - 0.5) * 2.2));
	worn = max(worn, smoothstep(0.86, 0.7, n.y));
	float blend = smoothstep(0.35, 0.65, worn + (soil.a - cover.a) * 0.35);

	vec3 cover_tone = cover_color * (0.3 + cover.r * 0.9 + cover_far.r * 0.55) * (0.72 + patches.g * 0.5);
	cover_tone = mix(cover_tone, cover_tone * vec3(1.25, 1.1, 0.7), patches.b * 0.5);
	vec3 soil_tone = soil_color * (0.35 + soil.r * 1.35);
	float wet = smoothstep(wet_below + 0.25, wet_below, spot.y);
	ALBEDO = mix(cover_tone, soil_tone, blend) * mix(1.0, 0.55, wet);
	ROUGHNESS = mix(0.95, 0.3, wet);
	vec2 bump = mix(cover.gb, soil.gb, blend) - 0.5;
	vec3 bent = normalize(n + vec3(bump.x, 0.0, bump.y) * 1.7);
	NORMAL = normalize((VIEW_MATRIX * vec4(bent, 0.0)).xyz);
}
