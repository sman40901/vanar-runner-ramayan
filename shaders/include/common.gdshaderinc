// Shared helpers. Model colours are painted in sRGB, so every shader converts them before lighting.

vec3 to_linear(vec3 c) {
	return mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
}

vec2 turn(vec2 p, float angle) {
	float c = cos(angle), s = sin(angle);
	return vec2(c * p.x - s * p.y, s * p.x + c * p.y);
}

// Picks the texture plane that a surface faces, for objects without texture coordinates.
vec2 plane_uv(vec3 p, vec3 n) {
	vec3 a = abs(n);
	if (a.y > a.x && a.y > a.z) return p.xz;
	return a.x > a.z ? vec2(p.z, -p.y) : vec2(p.x, -p.y);
}

// Bends a world normal by a packed normal map read on that same plane.
vec3 plane_bump(vec3 n, vec2 packed, float strength) {
	vec2 d = (packed - 0.5) * 2.0 * strength;
	vec3 a = abs(n);
	if (a.y > a.x && a.y > a.z) return normalize(n + vec3(d.x, 0.0, d.y));
	return normalize(n + (a.x > a.z ? vec3(0.0, -d.y, d.x) : vec3(d.x, -d.y, 0.0)));
}
