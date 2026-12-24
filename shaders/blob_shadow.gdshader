// A soft round shadow, for the low quality setting and for rocks about to fall.
shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled, blend_mix;

instance uniform float strength = 0.45;

void fragment() {
	ALBEDO = vec3(0.02, 0.015, 0.02);
	ALPHA = smoothstep(0.5, 0.08, length(UV - 0.5)) * strength;
}
