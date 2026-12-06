shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

uniform float traces = 0.0;
uniform float decalage_bus = 0.0;
uniform int zones_allumees = 4;
uniform vec4 z_luminaires;

varying vec3 position_monde;
varying vec3 normale_monde;

void vertex() {
	position_monde = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	normale_monde = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

float luminaires(vec3 vue, vec3 normale) {
	vec3 rayon = reflect(-vue, normale);
	float t = (2.57 - position_monde.y) / max(rayon.y, 0.001);
	vec3 plafond = position_monde + rayon * t;
	float bande = 1.0 - smoothstep(0.028, 0.12, abs(abs(plafond.x) - 0.82));
	float allume = 0.0;
	for (int i = 0; i < 4; i++) {
		if (i >= 4 - zones_allumees) {
			float z = abs(plafond.z - decalage_bus - z_luminaires[i]);
			allume = max(allume, 1.0 - smoothstep(0.61, 0.82, z));
		}
	}
	return bande * allume * smoothstep(0.02, 0.12, rayon.y);
}

void fragment() {
	vec2 uv = UV;
	float colonne = floor(uv.x * 86.0);
	float hasard = fract(sin(colonne * 46.31) * 1458.72);
	float bord = abs(fract(uv.x * 86.0) - 0.5);
	float chute = fract(uv.y * 2.1 - TIME * (0.42 + hasard * 0.71) + hasard * 14.0);
	float trait = (1.0 - smoothstep(0.035, 0.18, bord)) * smoothstep(0.83, 0.99, chute);
	trait *= step(0.33, hasard);
	float buee = smoothstep(0.20, 0.51, abs(uv.y - 0.5));
	float empreinte = 0.0;
	if (traces > 0.0) {
		vec2 p = (uv - vec2(0.53, 0.57)) * vec2(1.7, 1.0);
		empreinte = 1.0 - smoothstep(0.044, 0.058, length(p - vec2(0.0, 0.038)));
		for (int i = 0; i < 4; i++) {
			vec2 doigt = p - vec2(float(i) * 0.025 - 0.04, -0.032 + abs(float(i) - 1.5) * 0.013);
			empreinte = max(empreinte, 1.0 - smoothstep(0.009, 0.015, length(doigt * vec2(1.0, 0.43))));
		}
	}
	vec3 vue = normalize(CAMERA_POSITION_WORLD - position_monde);
	vec3 normale = normalize(normale_monde);
	float rasant = pow(1.0 - abs(dot(vue, normale)), 3.0);
	float reflet = 0.0;
	if (zones_allumees > 0 && abs(CAMERA_POSITION_WORLD.x) < 1.36
		&& abs(CAMERA_POSITION_WORLD.z - decalage_bus) < 4.92) {
		reflet = luminaires(vue, normale) * mix(0.45, 1.0, rasant);
	}
	float courant = float(zones_allumees) * 0.25;
	float lueur = clamp(reflet + trait * (0.10 + 0.22 * courant) + empreinte * traces * 0.62, 0.0, 1.0);
	ALBEDO = mix(vec3(0.008, 0.014, 0.021), vec3(0.32, 0.49, 0.65), lueur);
	ALPHA = 0.065 + buee * 0.065 + rasant * 0.10 + trait * 0.12
		+ empreinte * traces * 0.29 + reflet * 0.29;
}
