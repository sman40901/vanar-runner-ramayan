// Sea and pools: rolling waves, moving ripples, foam on the crests and along the shore.
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D wave_map : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 deep_color : source_color = vec3(0.02, 0.22, 0.28);
uniform vec3 shallow_color : source_color = vec3(0.1, 0.55, 0.55);
uniform vec3 foam_color : source_color = vec3(0.95, 0.98, 0.95);
uniform float swell = 0.16;
uniform float speed = 1.0;
uniform float ripple = 0.55;
uniform float foam_amount : hint_range(0.0, 1.0) = 0.4;
// Water turns shallow and foams near this line. Set far away to switch it off.
uniform float shore_x = 1000.0;
// Foam where the bridge piles stand.
uniform float bridge_half_width = 0.0;

varying vec3 spot;
varying float crest;

void vertex() {
	spot = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME * speed;
	crest = sin(spot.x * 0.32 + t * 1.1) * 0.5 + sin(spot.z * 0.24 - t * 0.9 + spot.x * 0.13) * 0.6 + sin((spot.x + spot.z) * 0.71 + t * 1.9) * 0.25;
	VERTEX.y += crest * swell;
	spot.y += crest * swell;
}

void fragment() {
	float t = TIME * speed;
	vec4 a = texture(wave_map, spot.xz * 0.075 + vec2(t * 0.012, t * 0.02));
	vec4 b = texture(wave_map, spot.zx * 0.13 + vec2(-t * 0.018, t * 0.011));
	vec2 slope = (a.gb + b.gb - 1.0) * ripple;
	vec3 n = normalize(vec3(slope.x, 1.0, slope.y));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);

	float shore = abs(spot.x - shore_x) - 1.2 * sin(t * 0.8 + spot.z * 0.2) * 0.5;
	float shallow = smoothstep(16.0, 0.0, shore) * 0.9 + smoothstep(-0.6, 1.2, crest) * 0.3;
	vec3 color = mix(deep_color, shallow_color, clamp(shallow, 0.0, 1.0));
	float lace = a.r * b.r;   // the bright patches of both ripples together
	float foam = smoothstep(0.30, 0.62, lace) * foam_amount * smoothstep(-0.2, 0.9, crest);
	foam = max(foam, smoothstep(2.6, 0.2, shore + (a.a - 0.5) * 2.5) * smoothstep(0.3, 0.55, b.a + 0.12));
	if (bridge_half_width > 0.0)
		foam = max(foam, smoothstep(1.5, 0.0, abs(abs(spot.x) - bridge_half_width) + (a.a - 0.4) * 1.6) * 0.75);
	ALBEDO = mix(color, foam_color, clamp(foam, 0.0, 1.0));
	ROUGHNESS = mix(0.09, 0.8, foam);
	SPECULAR = 0.6;
}
