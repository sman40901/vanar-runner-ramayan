// Fire painted on cards that always face the camera.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled, fog_disabled;

uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
uniform vec3 core_color : source_color = vec3(1.0, 0.85, 0.42);
uniform vec3 edge_color : source_color = vec3(1.0, 0.24, 0.03);
uniform float energy = 1.15;

varying float seed;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	seed = fract(origin.x * 0.37 + origin.z * 0.71);
	// Turn around the upright axis only, so flames stay standing.
	vec3 to_camera = normalize((CAMERA_POSITION_WORLD - origin) * vec3(1.0, 0.0, 1.0));
	vec3 right = cross(vec3(0.0, 1.0, 0.0), to_camera);
	vec2 size = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	vec3 world = origin + right * VERTEX.x * size.x + vec3(0.0, VERTEX.y * size.y, 0.0);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(world, 1.0);
}

void fragment() {
	vec2 uv = vec2(UV.x, 1.0 - UV.y);
	float t = TIME + seed * 17.0;
	float lick = texture(noise_map, vec2(uv.x * 0.32 + seed, uv.y * 0.24 - t * 0.55)).g;
	float fine = texture(noise_map, vec2(uv.x * 0.7 - seed, uv.y * 0.5 - t * 0.95)).b;
	float x = (uv.x - 0.5) * 2.0 + (lick - 0.5) * uv.y * 1.5;
	float body = 1.0 - abs(x) / (0.72 * (1.0 - uv.y * 0.75) * smoothstep(-0.05, 0.16, uv.y) + 0.001);
	float heat = clamp(body * 1.1 + (fine - 0.5) * 0.9 - uv.y * 0.55, 0.0, 1.0);
	ALBEDO = mix(edge_color, core_color, smoothstep(0.25, 0.75, heat)) * smoothstep(0.02, 0.4, heat) * energy;
	ALPHA = smoothstep(0.0, 0.25, heat);
}
