// Buildings and objects. UV2.y says what each part is made of, so one material draws stone, wood, cloth and gold.
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

#include "include/common.gdshaderinc"

const float WOOD = 1.0;
const float CLOTH = 2.0;
const float GOLD = 3.0;
const float GLOW = 4.0;
const float PLAIN = 5.0;

uniform sampler2DArray detail_maps : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
uniform float glow_energy = 2.2;
uniform float moss : hint_range(0.0, 1.0) = 0.0;
uniform vec3 moss_color : source_color = vec3(0.36, 0.46, 0.2);
uniform vec3 tint : source_color = vec3(1.0);

varying flat float kind;
varying vec3 spot;
varying vec3 facing;

void vertex() {
	kind = floor(UV2.y + 0.5);
	if (kind == CLOTH) {
		vec3 origin = MODEL_MATRIX[3].xyz;
		float wave = sin(TIME * 3.2 + VERTEX.x * 3.0 + VERTEX.y * 1.4 + origin.x + origin.z * 0.7);
		VERTEX.z += wave * 0.11 * min(UV2.x, 1.0);
	}
	spot = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	facing = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec3 n = normalize(facing);
	vec2 uv = plane_uv(spot, n);
	float scale = kind == GOLD ? 0.9 : (kind == CLOTH ? 0.7 : (kind == WOOD ? 0.45 : 0.32));
	float layer = kind >= GLOW ? 0.0 : kind;
	vec4 detail = texture(detail_maps, vec3(kind == WOOD ? uv.yx * vec2(1.0, 0.5) : uv * scale, layer));
	vec3 color = to_linear(COLOR.rgb) * tint;
	float strength = kind == PLAIN || kind == GLOW ? 0.25 : 1.0;
	color *= mix(1.0, detail.r * 2.05, strength);

	float metal = kind == GOLD ? 1.0 : 0.0;
	ROUGHNESS = kind == GOLD ? 0.3 + detail.r * 0.12 : (kind == PLAIN ? 0.55 : 0.9);
	if (kind == 0.0) {   // rain streaks and moss on old stone
		float stain = texture(noise_map, uv * vec2(0.22, 0.06)).g;
		color *= 0.78 + 0.4 * stain;
		float growth = moss * smoothstep(0.35, 0.75, n.y * 0.55 + texture(noise_map, spot.xz * 0.13 + spot.y * 0.05).r * 0.7);
		color = mix(color, moss_color * (0.45 + detail.r * 0.9), growth);
	}
	ALBEDO = color;
	METALLIC = metal;
	if (kind == GLOW) EMISSION = color * glow_energy;
	n = plane_bump(n, detail.gb, kind == GOLD ? 0.35 : 0.85 * strength);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
