// Dust, sparks and splashes. INSTANCE_CUSTOM = colour and opacity.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "include/common.gdshaderinc"

uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;

varying flat vec4 tone;
varying flat float seed;

void vertex() {
	tone = INSTANCE_CUSTOM;
	vec3 origin = MODEL_MATRIX[3].xyz;
	seed = fract(float(INSTANCE_ID) * 0.137);
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(origin, 1.0) + vec4(VERTEX.xy * length(MODEL_MATRIX[0].xyz), 0.0, 0.0));
}

void fragment() {
	float cloud = texture(noise_map, UV * 0.25 + seed * 7.0).g;
	ALBEDO = to_linear(tone.rgb) * (0.8 + cloud * 0.4);
	ALPHA = smoothstep(0.5, 0.12, length(UV - 0.5) + (cloud - 0.5) * 0.25) * tone.a;
}
