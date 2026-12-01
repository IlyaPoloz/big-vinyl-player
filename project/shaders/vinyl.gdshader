shader_type spatial;

uniform float model_scale = 40.0;
uniform float groove_scale = 22.0;
uniform float bump_strength = 0.18;

varying vec3 local_pos;
varying vec3 local_normal;

void vertex() {
	local_pos = VERTEX;
	local_normal = NORMAL;
}

void fragment() {
	vec2 b = local_pos.xz / model_scale;
	float r = length(b);
	float n = r * groove_scale * 20.0;
	float aa = clamp(1.0 - fwidth(n) / 3.0, 0.0, 1.0);
	float h = 0.5 + 0.5 * sin(n - 1.5707963) * aa;
	ALBEDO = vec3(0.008) + vec3(0.01) * h;
	ROUGHNESS = 0.22 + 0.12 * h;
	SPECULAR = 0.5;
	if (local_normal.y > 0.9 && r > 0.0001) {
		vec3 radial = vec3(b.x, 0.0, b.y) / r;
		vec3 n_local = normalize(vec3(0.0, 1.0, 0.0) - bump_strength * aa * cos(n - 1.5707963) * radial);
		NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(n_local, 0.0)).xyz);
	}
}
