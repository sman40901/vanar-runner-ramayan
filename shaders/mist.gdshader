// A soft patch of mist that faces the camera and drifts.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
uniform vec3 mist_color : source_color = vec3(0.95, 0.94, 0.88);
uniform float density : hint_range(0.0, 1.0) = 0.5;

varying float seed;
varying float fade;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	seed = fract(origin.x * 0.13 + origin.z * 0.29);
	vec2 size = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	vec4 center = VIEW_MATRIX * vec4(origin, 1.0);
	fade = smoothstep(4.0, 14.0, -center.z);   // never blocks the view up close
	POSITION = PROJECTION_MATRIX * (center + vec4(VERTEX.xy * size, 0.0, 0.0));
}

void fragment() {
	vec2 q = UV - 0.5;
	float cloud = texture(noise_map, UV * 0.33 + vec2(seed + TIME * 0.008, seed * 3.0)).r;
	float soft = smoothstep(0.5, 0.05, length(q));
	ALBEDO = mist_color;
	ALPHA = soft * smoothstep(0.15, 0.85, cloud + 0.2) * density * fade;
}
