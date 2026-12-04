shader_type spatial;
render_mode specular_disabled, cull_back;

uniform vec4 color_base : source_color;
uniform bool detalle_rostro = false;
uniform bool piel = false;

void fragment() {
	// Tinta suave de silueta, sin duplicar mallas ni oscurecer iris y reflejos.
	float vista = max(0.0, dot(normalize(NORMAL), normalize(VIEW)));
	float tinta = smoothstep(0.82, 0.99, 1.0 - vista);
	vec3 base = color_base.rgb * (piel ? 0.89 : 1.0);
	ALBEDO = detalle_rostro ? base : mix(base, base * vec3(0.55, 0.60, 0.74), tinta * 0.54);
	ROUGHNESS = 1.0;
}

void light() {
	float angulo = dot(normalize(NORMAL), normalize(LIGHT));
	float media = smoothstep(-0.14, 0.15, angulo);
	float luz = smoothstep(0.35, 0.59, angulo);
	float lambert = max(0.0, angulo);
	float tono = media * 0.20 + luz * 0.41 + lambert * 0.32;
	if (piel) {
		tono = media * 0.19 + luz * 0.16 + lambert * 0.47;
	}
	if (detalle_rostro) {
		tono = mix(tono, 0.18 + lambert * 0.52, 0.65);
	}
	DIFFUSE_LIGHT += tono * ATTENUATION * LIGHT_COLOR / PI;
}
