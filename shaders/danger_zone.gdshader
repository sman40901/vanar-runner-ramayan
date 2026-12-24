// Red warning on the road: a circle that fills up, or a rectangle that pulses.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;

uniform bool is_circle = true;
uniform vec3 color : source_color = vec3(1.0, 0.13, 0.06);
// 0 to 1, how close the strike is.
instance uniform float progress = 0.0;

void fragment() {
	vec2 q = (UV - 0.5) * 2.0;
	float d = is_circle ? length(q) : max(abs(q.x), abs(q.y));
	float outline = smoothstep(0.80, 0.86, d) * smoothstep(1.0, 0.96, d);
	float fill = step(d, is_circle ? progress : 1.0) * (is_circle ? 0.42 : 0.28 + 0.22 * abs(sin(TIME * 12.0)));
	ALBEDO = color * 1.3;
	ALPHA = max(outline * 0.95, fill * step(d, 0.98));
}
