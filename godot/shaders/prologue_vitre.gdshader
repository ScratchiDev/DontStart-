shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

uniform float traces = 0.0;
uniform float intensite : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec2 uv = UV;
	float colonne = floor(uv.x * 86.0);
	float hasard = fract(sin(colonne * 46.31) * 1458.72);
	float bord = abs(fract(uv.x * 86.0) - 0.5);
	float chute = fract(uv.y * 2.1 - TIME * (0.42 + hasard * 0.71) + hasard * 14.0);
	float trait = (1.0 - smoothstep(0.04, 0.22, bord)) * smoothstep(0.74, 0.99, chute);
	float buee = smoothstep(0.20, 0.51, abs(uv.y - 0.5)) * 0.17;
	float empreinte = 0.0;
	if (traces > 0.0) {
		vec2 p = (uv - vec2(0.53, 0.57)) * vec2(1.7, 1.0);
		empreinte = 1.0 - smoothstep(0.044, 0.058, length(p - vec2(0.0, 0.038)));
		for (int i = 0; i < 4; i++) {
			vec2 doigt = p - vec2(float(i) * 0.025 - 0.04, -0.032 + abs(float(i) - 1.5) * 0.013);
			empreinte = max(empreinte, 1.0 - smoothstep(0.009, 0.015, length(doigt * vec2(1.0, 0.43))));
		}
	}
	ALBEDO = mix(vec3(0.21, 0.32, 0.40), vec3(0.67, 0.83, 0.95), clamp(trait + empreinte, 0.0, 1.0));
	ALPHA = (0.035 + buee + trait * 0.26 + empreinte * traces * 0.27) * intensite;
}
