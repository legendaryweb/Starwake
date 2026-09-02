shader_type sky;

void sky() {
	vec3 d = normalize(EYEDIR);
	vec3 col = vec3(0.04, 0.025, 0.035);

	// Teal / emerald LEFT
	vec3 teal_dir = normalize(vec3(-0.62, 0.22, -0.42));
	float teal = pow(max(dot(d, teal_dir), 0.0), 1.7);
	col += vec3(0.05, 0.72, 0.62) * teal * 0.72;
	col += vec3(0.02, 0.45, 0.28) * pow(teal, 3.2) * 0.4;

	// Fiery amber / orange RIGHT corridor
	vec3 amb_dir = normalize(vec3(0.66, 0.26, -0.32));
	float amb = pow(max(dot(d, amb_dir), 0.0), 1.55);
	col += vec3(0.95, 0.38, 0.08) * amb * 0.7;
	col += vec3(0.7, 0.12, 0.04) * pow(amb, 3.4) * 0.35;

	float mottle = 0.55 + 0.45 * sin(d.x * 5.5 + d.z * 4.0) * sin(d.y * 7.5 + d.x * 2.8);
	col *= 0.82 + 0.28 * mottle;
	col += vec3(0.08, 0.04, 0.03) * smoothstep(0.4, 0.0, abs(d.y));

	// Warm sun, upper right — blooms through dust
	vec3 sun_dir = normalize(vec3(0.55, 0.50, 0.28));
	float sun = pow(max(dot(d, sun_dir), 0.0), 280.0);
	float haze = pow(max(dot(d, sun_dir), 0.0), 7.0);
	col += vec3(1.0, 0.78, 0.42) * sun * 14.0;
	col += vec3(1.0, 0.48, 0.12) * haze * 0.85;

	float n = fract(sin(dot(floor(d * 220.0), vec3(12.9898, 78.233, 45.164))) * 43758.5453);
	float tw = 0.65 + 0.35 * sin(TIME * (1.1 + n * 5.0) + n * 40.0);
	col += vec3(1.0, 0.9, 0.75) * step(0.9972, n) * tw * 0.7;

	COLOR = col;
}
