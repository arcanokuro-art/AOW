shader_type spatial;
render_mode specular_disabled;

uniform sampler2D ilustracion : source_color, filter_linear_mipmap, repeat_disable;
// 0 = cloth, 1 = skin, 2 = hair.
uniform int zona = 0;

void fragment() {
	vec3 arte = texture(ilustracion, UV).rgb;
	float borde = smoothstep(0.90, 0.998, 1.0 - max(0.0, dot(normalize(VIEW), normalize(NORMAL))));
	ALBEDO = arte * mix(0.94, 0.80, borde);
	EMISSION = arte * vec3(0.23, 0.24, 0.27);
	if (zona == 1) {
		// The expression and feature values stay readable while the camera or sun rotates.
		ALBEDO = arte * 0.81;
		EMISSION = arte * vec3(0.34, 0.31, 0.30);
	} else if (zona == 2) {
		EMISSION = arte * vec3(0.24, 0.25, 0.30);
	}
	ROUGHNESS = 1.0;
}

void light() {
	float n = dot(normalize(NORMAL), normalize(LIGHT));
	float claridad = 0.18 * smoothstep(-0.27, 0.09, n) + 0.35 * smoothstep(0.31, 0.60, n);
	float atenuacion = ATTENUATION;
	if (zona == 1) {
		claridad = 0.23 * smoothstep(-0.32, 0.25, n) + 0.17 * smoothstep(0.18, 0.65, n);
		// Retain scene shadows but avoid heavy jaggies from the edge of each bang.
		atenuacion = mix(ATTENUATION, smoothstep(-0.12, 0.45, n), 0.40);
	} else if (zona == 2) {
		claridad = 0.20 * smoothstep(-0.14, 0.17, n) + 0.52 * smoothstep(0.36, 0.63, n);
	}
	DIFFUSE_LIGHT += claridad * LIGHT_COLOR * atenuacion / PI;
}
