// A small bird that flaps and glides. INSTANCE_CUSTOM.x = flapping phase.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform vec3 color : source_color = vec3(1.0);

void vertex() {
	float glide = smoothstep(-0.2, 0.5, sin(TIME * 0.7 + INSTANCE_CUSTOM.x));
	VERTEX.y += abs(VERTEX.x) * mix(0.12, sin(TIME * 8.0 + INSTANCE_CUSTOM.x) * 0.7, glide);
}

void fragment() {
	ALBEDO = color;
}
