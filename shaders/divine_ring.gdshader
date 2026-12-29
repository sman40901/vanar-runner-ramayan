// The ring of light under a hero who has just appeared.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;

uniform vec3 light_color : source_color = vec3(1.0, 0.72, 0.28);

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	float angle = atan(p.y, p.x);
	float ring = smoothstep(0.09, 0.0, abs(r - 0.78)) + 0.6 * smoothstep(0.05, 0.0, abs(r - 0.6));
	float petals = smoothstep(0.35, 1.0, abs(cos(angle * 8.0 + TIME * 0.6))) * smoothstep(0.2, 0.0, abs(r - 0.69));
	float inside = 0.12 * smoothstep(1.0, 0.0, r);
	ALBEDO = light_color;
	ALPHA = clamp(ring * 0.7 + petals * 0.4 + inside, 0.0, 0.85) * smoothstep(1.0, 0.94, r);
}
