shader_type spatial;

uniform bool reflet_actif = false;
uniform sampler2D image_reflet : filter_linear, repeat_disable;

varying vec3 monde;

void vertex() {
	monde = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float hasard(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float bruit(vec2 p) {
	vec2 cellule = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hasard(cellule), hasard(cellule + vec2(1, 0)), f.x),
		mix(hasard(cellule + vec2(0, 1)), hasard(cellule + vec2(1, 1)), f.x), f.y);
}

vec2 onde(vec2 p) {
	vec2 grille = p * 2.15;
	vec2 cellule = floor(grille);
	vec2 centre = vec2(hasard(cellule), hasard(cellule + 8.7)) * 0.25 + 0.375;
	vec2 rayon = fract(grille) - centre;
	float distance = length(rayon);
	float age = fract(TIME * 1.35 + hasard(cellule + 24.1));
	float front = distance - age * 0.34;
	float amplitude = sin(front * 155.0) * (1.0 - smoothstep(0.015, 0.12, abs(front)))
		* (1.0 - smoothstep(0.20, 0.36, distance)) * sin(age * PI);
	return rayon / max(distance, 0.001) * amplitude;
}

void fragment() {
	vec2 p = monde.xz;
	float grain = hasard(floor(p * 93.0)) - 0.5;
	grain *= 1.0 - smoothstep(0.012, 0.045, max(length(dFdx(p)), length(dFdy(p))));
	float humidite = bruit(p * vec2(1.4, 0.62)) * 0.72 + bruit(p * 3.8) * 0.28;
	float eau = smoothstep(0.32, 0.79, humidite);
	ALBEDO = (vec3(0.032, 0.037, 0.044) + grain * 0.022) * mix(1.0, 0.81, eau);
	ROUGHNESS = mix(0.48, 0.22, eau) + grain * 0.07;
	SPECULAR = mix(0.45, 0.68, eau);
	EMISSION = vec3(0.0010, 0.00125, 0.0016);

	if (reflet_actif) {
		vec2 centre = (p - vec2(-2.97, -7.54)) / vec2(1.37, 1.43);
		float bord = length(centre) + (bruit(p * 4.3) - 0.5) * 0.16 + (humidite - 0.5) * 0.28;
		float flaque = 1.0 - smoothstep(0.84, 1.0, bord);
		if (flaque > 0.0) {
			vec2 uv = vec2(SCREEN_UV.x, 1.0 - SCREEN_UV.y);
			uv += onde(p) * vec2(0.007, 0.012);
			uv.x += sin(p.y * 23.0 - TIME * 3.0) * 0.0015;
			vec2 flou = vec2(0.0028, 0.0038);
			vec3 reflet = texture(image_reflet, uv).rgb * 0.4;
			reflet += (texture(image_reflet, uv + flou).rgb + texture(image_reflet, uv - flou).rgb
				+ texture(image_reflet, uv + vec2(-flou.x, flou.y)).rgb
				+ texture(image_reflet, uv + vec2(flou.x, -flou.y)).rgb) * 0.15;
			float rasant = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
			ALBEDO *= mix(1.0, 0.46, flaque);
			ROUGHNESS = mix(ROUGHNESS, 0.10, flaque);
			EMISSION += flaque * mix(0.11, 0.63, rasant) * max(reflet - vec3(0.009), vec3(0.0));
		}
	}
}
