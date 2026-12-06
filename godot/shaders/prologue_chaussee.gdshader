shader_type spatial;

varying vec3 monde;

void vertex() {
	monde = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = monde.xz;
	float grain = fract(sin(dot(floor(p * 41.0), vec2(28.6, 47.1))) * 1942.14);
	float eau = smoothstep(0.54, 0.78, sin(p.x * 4.4 + cos(p.y * 0.38)) * sin(p.y * 1.24 + p.x));
	ALBEDO = mix(vec3(0.033, 0.046, 0.057) + grain * 0.015, vec3(0.022, 0.032, 0.040), eau);
	ROUGHNESS = mix(0.39 + grain * 0.18, 0.125, eau);
	SPECULAR = 0.64;
}
