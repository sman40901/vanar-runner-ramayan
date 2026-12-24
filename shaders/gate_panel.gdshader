// The glowing curtain of a number gate.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;
instance uniform vec4 panel_color : source_color = vec4(1.0, 0.6, 0.12, 0.7);

void fragment() {
	float drift = texture(noise_map, UV * vec2(0.35, 0.5) + vec2(0.0, TIME * 0.09)).g;
	float edge = max(abs(UV.x - 0.5), abs(UV.y - 0.5)) * 2.0;
	float frame = smoothstep(0.86, 1.0, edge);
	ALBEDO = panel_color.rgb * (0.75 + drift * 0.6 + frame * 1.2);
	ALPHA = panel_color.a * (0.62 + drift * 0.35 + frame * 0.5) * mix(1.0, 0.82, UV.y);
}
