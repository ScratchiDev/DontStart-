shader_type canvas_item;
render_mode unshaded;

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
	float averses = pluie(UV, 161.0, 8.0) * 0.33 + pluie(UV + 0.173, 87.0, 12.0) * 0.2;
	float vignette = smoothstep(0.19, 0.75, length(UV - 0.5)) * voile;
	COLOR = vec4(mix(vec3(0.009, 0.016, 0.023), vec3(0.54, 0.72, 0.83), averses * intensite * 2.4),
		vignette + averses * intensite);
}
