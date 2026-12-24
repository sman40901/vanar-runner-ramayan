// Cliffs, boulders, kerbs and tree bark, with moss where rain would settle.
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

#include "include/common.gdshaderinc"

uniform sampler2D rock_map : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
uniform float texture_scale = 0.22;
uniform float bump = 1.0;
uniform float moss : hint_range(0.0, 1.0) = 0.6;
uniform vec3 moss_color : source_color = vec3(0.4, 0.5, 0.22);
uniform vec3 tint : source_color = vec3(1.0);
uniform float wetness : hint_range(0.0, 1.0) = 0.0;
// Rolling rocks carry their texture with them.
uniform bool follow_object = false;

varying vec3 spot;
varying vec3 facing;
varying vec3 pattern_normal;

void vertex() {
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	spot = follow_object ? VERTEX * 1.6 : world;
	facing = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	pattern_normal = follow_object ? NORMAL : facing;
}

void fragment() {
	vec3 n = normalize(facing), pn = normalize(pattern_normal);
	// Blend the three planes softly: rounded rock would show a hard seam otherwise.
	vec3 w = pow(abs(pn), vec3(5.0));
	w /= w.x + w.y + w.z;
	vec3 p = spot * texture_scale;
	vec4 a = texture(rock_map, vec2(p.z, -p.y)), b = texture(rock_map, p.xz), c = texture(rock_map, vec2(p.x, -p.y));
	vec4 detail = a * w.x + b * w.y + c * w.z;
	vec3 color = to_linear(COLOR.rgb) * tint * (0.35 + detail.r * 1.5);
	color *= 0.8 + 0.4 * texture(noise_map, p.xz * 0.25 + p.y * 0.1).r;
	float growth = moss * smoothstep(0.45, 0.8, n.y * 0.6 + texture(noise_map, spot.xz * 0.12).g * 0.65);
	color = mix(color, moss_color * (0.35 + detail.r), growth);
	ALBEDO = color * mix(1.0, 0.7, wetness);
	ROUGHNESS = mix(0.92, 0.35, wetness * (1.0 - growth));
	vec3 bent = n + bump * 2.0 * (vec3(0.0, -(a.b - 0.5), a.g - 0.5) * w.x + vec3(b.g - 0.5, 0.0, b.b - 0.5) * w.y + vec3(c.g - 0.5, -(c.b - 0.5), 0.0) * w.z);
	NORMAL = normalize((VIEW_MATRIX * vec4(bent, 0.0)).xyz);
}
