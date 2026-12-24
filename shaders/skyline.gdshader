// Real buildings used as a far skyline: lit simply and washed with haze.
shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;

#include "include/common.gdshaderinc"

uniform vec3 haze_color : source_color = vec3(0.8, 0.7, 0.6);
uniform vec3 tint : source_color = vec3(1.0);
uniform float haze : hint_range(0.0, 1.0) = 0.5;
uniform vec3 sun_direction = vec3(-0.5, 0.6, 0.6);

varying flat float kind;
varying float light;
varying float high;

void vertex() {
	kind = floor(UV2.y + 0.5);
	light = 0.42 + 0.58 * max(0.0, dot(normalize(MODEL_NORMAL_MATRIX * NORMAL), normalize(sun_direction)));
	high = smoothstep(0.0, 3.5, VERTEX.y);
}

void fragment() {
	vec3 color = to_linear(COLOR.rgb) * tint;
	bool glows = kind == 4.0;
	ALBEDO = glows ? color * 1.6 : mix(color * light, haze_color, clamp(haze + (1.0 - high) * 0.45, 0.0, 1.0));
}
