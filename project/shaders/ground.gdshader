shader_type spatial;

uniform vec3 grass_a = vec3(0.16, 0.36, 0.09);
uniform vec3 grass_b = vec3(0.24, 0.45, 0.12);

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec2 p = world_pos.xz;
	float v = noise(p * 0.08) * 0.6 + noise(p * 0.5) * 0.3 + noise(p * 3.0) * 0.1;
	ALBEDO = mix(grass_a, grass_b, v);
	ROUGHNESS = 0.95;
}
