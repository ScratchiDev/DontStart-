shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform float intensite : hint_range(0.0, 1.0) = 0.0;
uniform float voile : hint_range(0.0, 1.0) = 0.27;

float pluie(vec2 uv, float densite, float vitesse) {
	uv.x += uv.y * 0.15;
	vec2 p = uv * vec2(densite, 6.0);
	float hasard = fract(sin(floor(p.x) * 64.872) * 1943.74);
	p.y -= TIME * (vitesse + hasard * 2.0) + hasard * 17.0;
	vec2 f = fract(p);
	return (1.0 - smoothstep(0.008, 0.115, abs(f.x - 0.5)))
		* smoothstep(0.84, 1.0, f.y) * step(0.34, hasard);
}

void fragment() {
	float averses = pluie(UV, 161.0, 8.0) * 0.15 + pluie(UV + 0.173, 87.0, 12.0) * 0.24;
	float gouttes = averses * intensite;
	float vignette = smoothstep(0.19, 0.75, length(UV - 0.5)) * voile;
	COLOR = vec4(vec3(0.32, 0.42, 0.50) * gouttes, gouttes + vignette * (1.0 - gouttes));
}
