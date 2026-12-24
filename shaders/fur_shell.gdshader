// One thin layer of fur above the body. Several of these, each a little higher, look like real hair.
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx, shadows_disabled;

#include "include/common.gdshaderinc"
#include "include/character_pose.gdshaderinc"

uniform sampler2D strand_map : filter_linear_mipmap, repeat_enable;
uniform sampler2D fur_map : filter_linear_mipmap, repeat_enable;
// 0 is the skin, 1 is the tip of the hair.
uniform float height : hint_range(0.0, 1.0) = 0.5;
uniform float fur_length = 0.036;
uniform float strand_density = 5.0;
instance uniform vec4 solo_pose = vec4(0.0);

varying vec3 rest;
varying vec3 rest_normal;
varying vec2 surface;

void vertex() {
	vec4 pose = INSTANCE_CUSTOM + solo_pose;
	rest = VERTEX;
	rest_normal = NORMAL;
	surface = vec2(max(UV2.y, 0.0), pose.w > 0.0 ? pose.w : 1.0);
	// Hair droops, and moves a little as the figure runs.
	vec3 comb = vec3(sin(pose.x + VERTEX.y * 4.0) * 0.25 * pose.y, -0.9, 0.35 * pose.y) * height;
	// Short hair on the face, so the brows do not hide the eyes.
	float face = smoothstep(-0.05, -0.10, VERTEX.z) * smoothstep(1.62, 1.67, VERTEX.y);
	VERTEX += (NORMAL + comb) * height * fur_length * surface.x * (1.0 - 0.85 * face);
	pose_figure(VERTEX, NORMAL, UV, UV2.x, pose);
}

void fragment() {
	vec2 uv = plane_uv(rest, rest_normal);
	float strand = texture(strand_map, uv * strand_density).b;
	if (surface.x < 0.3 || strand < 0.3 + 0.42 * height) discard;
	float tone = texture(fur_map, uv * 1.7).r;
	ALBEDO = to_linear(COLOR.rgb) * surface.y * (0.5 + 0.55 * height + 0.6 * (tone - 0.3));
	ROUGHNESS = 0.85;
	SPECULAR = 0.25;
	RIM = 0.5;
	RIM_TINT = 0.6;
}
