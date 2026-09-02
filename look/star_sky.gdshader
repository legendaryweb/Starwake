shader_type sky;

float hash(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.11, 0.17, 0.23));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float value_noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(
			mix(hash(i), hash(i + vec3(1.0, 0.0, 0.0)), f.x),
			mix(hash(i + vec3(0.0, 1.0, 0.0)), hash(i + vec3(1.0, 1.0, 0.0)), f.x),
			f.y),
		mix(
			mix(hash(i + vec3(0.0, 0.0, 1.0)), hash(i + vec3(1.0, 0.0, 1.0)), f.x),
			mix(hash(i + vec3(0.0, 1.0, 1.0)), hash(i + vec3(1.0, 1.0, 1.0)), f.x),
			f.y),
		f.z);
}

float fbm(vec3 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 5; i++) {
		v += a * value_noise(p);
		p = p * 2.07 + vec3(0.17, 0.31, 0.11);
		a *= 0.5;
	}
	return v;
}

void sky() {
	vec3 d = normalize(EYEDIR);

	// Dim plum void — never black, never a blown-out disc.
	vec3 col = vec3(0.075, 0.042, 0.068);

	float n = fbm(d * 2.15);
	float n2 = fbm(d * 4.4 + vec3(6.1, 1.4, 2.2));
	float wispy = fbm(d * 8.0 + vec3(n, n2, 0.4));

	float right = clamp(d.x * 0.55 + 0.45, 0.0, 1.0);
	float left = clamp(-d.x * 0.55 + 0.45, 0.0, 1.0);

	float orange = smoothstep(0.36, 0.72, n) * (0.35 + 0.65 * right);
	col += vec3(0.55, 0.24, 0.08) * orange * 0.32;

	float purple = smoothstep(0.38, 0.74, n2) * (0.35 + 0.65 * left);
	col += vec3(0.36, 0.12, 0.48) * purple * 0.36;

	float dust = smoothstep(0.22, 0.7, wispy) * smoothstep(0.62, 0.04, abs(d.y - 0.06));
	col += vec3(0.22, 0.12, 0.14) * dust * 0.22;

	// Dim stars behind the clouds.
	float s = fract(sin(dot(floor(d * 260.0), vec3(12.9898, 78.233, 45.164))) * 43758.5453);
	float cloud_occlude = 1.0 - clamp(orange + purple, 0.0, 0.75) * 0.55;
	col += vec3(0.82, 0.78, 0.9) * step(0.9968, s) * 0.32 * cloud_occlude;

	COLOR = col;
}
