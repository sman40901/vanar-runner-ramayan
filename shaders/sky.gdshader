// Painted sky with drifting cloud banks, a sun or moon, and stars at night.
shader_type sky;

uniform vec3 top_color : source_color = vec3(0.4, 0.6, 0.8);
uniform vec3 horizon_color : source_color = vec3(0.95, 0.88, 0.75);
uniform vec3 ground_color : source_color = vec3(0.6, 0.6, 0.5);
uniform vec3 cloud_color : source_color = vec3(1.0);
uniform float cloud_amount : hint_range(0.0, 1.0) = 0.5;
uniform float stars : hint_range(0.0, 1.0) = 0.0;
uniform float disc_size = 0.05;
// Where the sun or moon is drawn. It hangs lower than the light comes from, so the player can see it.
uniform vec3 disc_direction = vec3(0.2, 0.1, -1.0);
uniform sampler2D noise_map : filter_linear_mipmap, repeat_enable;

float bank(vec2 uv) {
	return texture(noise_map, uv).r * 0.6 + texture(noise_map, uv * 2.7 + 0.31).g * 0.28 + texture(noise_map, uv * 6.1).b * 0.12;
}

void sky() {
	float up = EYEDIR.y;
	vec3 color = mix(horizon_color, top_color, 1.0 - exp(-max(up, 0.0) * 5.5));
	vec3 disc_at = normalize(disc_direction);
	float toward_sun = max(dot(EYEDIR, disc_at), 0.0);
	color += LIGHT0_COLOR * (pow(toward_sun, 8.0) * 0.05 + pow(toward_sun, 90.0) * 0.12) * (1.0 - stars * 0.6);

	if (up > 0.0) {
		// Wrapped around the horizon, because that is the part of the sky the player sees.
		vec2 uv = vec2(atan(EYEDIR.x, -EYEDIR.z) / TAU * 2.0, up * 1.35);
		float thick = bank(uv);
		float cover = smoothstep(0.62 - cloud_amount * 0.32, 0.86 - cloud_amount * 0.2, thick) * smoothstep(0.0, 0.05, up) * step(0.01, cloud_amount);
		float lit = clamp(0.85 + (thick - bank(uv + vec2(0.012, 0.03))) * 5.0, 0.45, 1.2);
		vec3 cloud = cloud_color * mix(mix(top_color, horizon_color, 0.45), vec3(1.0), lit);
		color = mix(color, cloud, cover * 0.88);
		if (stars > 0.0) {
			vec2 cell = floor(uv * vec2(700.0, 500.0));
			float twinkle = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
			color += vec3(0.9, 0.95, 1.0) * step(0.9965, twinkle) * stars * (1.0 - cover) * fract(twinkle * 91.0);
		}
		if (disc_size > 0.0) {
			float away = acos(clamp(dot(EYEDIR, disc_at), -1.0, 1.0)) / disc_size;
			float disc = smoothstep(1.05, 0.9, away);
			float halo = exp(-max(away - 1.0, 0.0) * 1.1) * 0.3;
			color = mix(color, LIGHT0_COLOR * 1.15, clamp(max(disc, halo) * (1.0 - cover * 0.6), 0.0, 1.0));
		}
	}
	COLOR = mix(color, ground_color, smoothstep(0.0, -0.12, up));
}
