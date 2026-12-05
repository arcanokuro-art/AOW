shader_type spatial;
render_mode specular_disabled;

uniform sampler2D ilustracion : source_color, filter_linear_mipmap, repeat_disable;

void fragment() {
	vec3 arte = texture(ilustracion, UV).rgb;
	// Textile folds and facial lines are part of the illustration.
	// Keep them visible in shadow; let the scene supply the rest of the light.
	float borde = smoothstep(0.87, 0.997, 1.0 - max(0.0, dot(normalize(VIEW), normalize(NORMAL))));
	ALBEDO = arte * mix(0.94, 0.82, borde);
	EMISSION = arte * vec3(0.23, 0.24, 0.27);
	ROUGHNESS = 1.0;
}

void light() {
	float n = dot(normalize(NORMAL), normalize(LIGHT));
	float claridad = 0.18 * smoothstep(-0.28, 0.06, n) + 0.34 * smoothstep(0.32, 0.62, n);
	DIFFUSE_LIGHT += claridad * LIGHT_COLOR * ATTENUATION / PI;
}
