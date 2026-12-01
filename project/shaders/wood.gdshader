shader_type spatial;

uniform vec3 dark_color = vec3(0.05, 0.022, 0.01);
uniform vec3 light_color = vec3(0.16, 0.075, 0.035);
uniform float model_scale = 40.0;
uniform float ring_scale = 60.0;
uniform float distortion = 3.0;
uniform float roughness_value = 0.5;

varying vec3 local_pos;

void vertex() {
	local_pos = VERTEX;
}

float hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float noise(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x),
				   mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
			   mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x),
				   mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

float fbm(vec3 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 3; i++) {
		v += a * noise(p);
		p *= 2.0;
		a *= 0.5;
	}
	return v / 0.875;
}

void fragment() {
	vec3 b = vec3(local_pos.x, -local_pos.z, local_pos.y) / model_scale;
	vec3 p = (b + vec3(0.0, 0.37, -0.55)) * ring_scale;
	float n = length(p.yz) * 20.0 + distortion * (fbm(p) * 2.0 - 1.0);
	float aa = clamp(1.0 - fwidth(n) / 3.0, 0.0, 1.0);
	float wave = 0.5 + 0.5 * sin(n - 1.5707963) * aa;
	ALBEDO = mix(dark_color, light_color, clamp((wave - 0.2) / 0.7, 0.0, 1.0));
	ROUGHNESS = roughness_value;
}
