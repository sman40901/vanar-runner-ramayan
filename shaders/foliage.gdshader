// Leaves, fronds, grass and flowers that sway in the wind and glow when the sun is behind them.
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

#include "include/common.gdshaderinc"

uniform sampler2D shape_map : filter_linear_mipmap, repeat_disable;
uniform bool has_shape = true;
uniform float wind = 1.0;
uniform vec3 tint : source_color = vec3(1.0);
uniform float see_through : hint_range(0.0, 1.0) = 0.45;

void vertex() {
	vec3 at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float gust = 0.6 + 0.4 * sin(TIME * 0.6 + at.x * 0.05 + at.z * 0.08);
	float sway = sin(TIME * 1.7 + at.x * 0.7 + at.z * 0.5) * 0.10 + sin(TIME * 4.3 + at.x * 2.3 + at.y * 1.7) * 0.03;
	VERTEX += vec3(sway, -abs(sway) * 0.3, sway * 0.6) * gust * wind * UV2.x;
}

void fragment() {
	vec3 color = to_linear(COLOR.rgb) * tint;
	if (has_shape) {
		vec4 shape = texture(shape_map, UV);
		// Keep far leaves from thinning out as their picture gets smaller.
		float near = 1.0 + clamp(-VERTEX.z * 0.018, 0.0, 1.2);
		if (shape.a * near < 0.45) discard;
		color *= 0.45 + shape.r * 0.95;
	}
	ALBEDO = color;
	// The painted normals already make a round, soft crown, whichever side of the leaf is seen.
	if (!FRONT_FACING) NORMAL = -NORMAL;
	BACKLIGHT = color * see_through;
	ROUGHNESS = 0.75;
	SPECULAR = 0.2;
}
