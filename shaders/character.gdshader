// Fur, skin, cloth and polished gold for every living figure.
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

#include "include/common.gdshaderinc"
#include "include/character_pose.gdshaderinc"

uniform sampler2D fur_map : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gold_map : filter_linear_mipmap, repeat_enable;
uniform sampler2D cloth_map : filter_linear_mipmap, repeat_enable;
uniform float strand_scale = 1.7;
uniform float rim_light : hint_range(0.0, 1.0) = 0.45;
// Figures that stand alone are posed with this. Crowds use INSTANCE_CUSTOM instead.
instance uniform vec4 solo_pose = vec4(0.0);

varying vec3 rest;
varying vec3 rest_normal;
varying vec2 surface;   // kind, fur tint

void vertex() {
	vec4 pose = INSTANCE_CUSTOM + solo_pose;
	rest = VERTEX;
	rest_normal = NORMAL;
	surface = vec2(UV2.y, pose.w > 0.0 ? pose.w : 1.0);
	pose_figure(VERTEX, NORMAL, UV, UV2.x, pose);
}

void fragment() {
	float coat = clamp(surface.x, 0.0, 1.0);
	float metal = smoothstep(0.62, 0.82, -surface.x);
	float cloth = smoothstep(0.2, 0.35, -surface.x) * (1.0 - metal);
	vec3 n = normalize(rest_normal);
	vec2 uv = plane_uv(rest, n);
	vec4 hair = texture(fur_map, uv * strand_scale);
	vec4 hair_clumps = texture(fur_map, uv * strand_scale * 0.37 + 0.3);
	vec4 engraving = texture(gold_map, uv * 2.6);
	vec4 weave = texture(cloth_map, uv * 1.6);

	vec3 color = to_linear(COLOR.rgb);
	color *= mix(1.0, surface.y, coat);
	float strands = hair.r * 0.62 + hair_clumps.r * 0.38;
	color *= mix(1.0, 0.52 + strands * 1.16, coat);
	color *= mix(1.0, 0.6 + weave.r * 1.0, cloth);
	color *= mix(1.0, 0.75 + engraving.a * 0.5, metal);
	float skin = (1.0 - coat) * (1.0 - cloth) * (1.0 - metal);
	color *= 1.0 + skin * (hair_clumps.r - 0.5) * 0.35;   // uneven, living skin
	ALBEDO = color;

	vec2 bump = (hair.gb - 0.5) * 1.5 * coat + (engraving.gb - 0.5) * 0.7 * metal + (weave.gb - 0.5) * 1.1 * cloth;
	NORMAL = normalize(NORMAL + vec3(bump.x, -bump.y, 0.0));

	METALLIC = metal;
	ROUGHNESS = mix(mix(mix(0.66, 0.86, coat), 0.8, cloth), 0.27, metal);
	SPECULAR = mix(0.5, 0.25, coat);
	RIM = rim_light * max(coat, cloth * 0.4);
	RIM_TINT = 0.6;
}
