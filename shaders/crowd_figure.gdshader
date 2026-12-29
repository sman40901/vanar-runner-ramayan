// A rigged character drawn many times at once. Its movements were baked into a texture by tools/cast_baker:
// one column for each vertex, one row for each frame. Rows: moving places, moving normals, resting places, resting normals.
// INSTANCE_CUSTOM = phase of the movement, how much it moves, how much it cheers, brightness.
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

const int FRAMES = 16;

uniform sampler2D picture : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D motion : filter_nearest, repeat_disable;
// Lightens dark fur, so a crowd seen from behind does not become one dark shape.
uniform vec3 tone = vec3(1.0);
uniform float rim_light : hint_range(0.0, 1.0) = 0.35;

varying float brightness;

void vertex() {
	float progress = fract(INSTANCE_CUSTOM.x / TAU) * float(FRAMES);
	int now = int(progress) % FRAMES;
	int next = (now + 1) % FRAMES;
	int column = int(UV2.x + 0.5);
	int clip = INSTANCE_CUSTOM.y > 0.5 ? 0 : FRAMES * 2;
	vec3 from = texelFetch(motion, ivec2(column, clip + now), 0).xyz;
	vec3 to = texelFetch(motion, ivec2(column, clip + next), 0).xyz;
	VERTEX = mix(from, to, fract(progress));
	NORMAL = texelFetch(motion, ivec2(column, clip + FRAMES + now), 0).xyz;
	brightness = INSTANCE_CUSTOM.w > 0.0 ? INSTANCE_CUSTOM.w : 1.0;
}

void fragment() {
	ALBEDO = texture(picture, UV).rgb * tone * brightness;
	ROUGHNESS = 0.72;
	SPECULAR = 0.35;
	RIM = rim_light;
	RIM_TINT = 0.6;
}
