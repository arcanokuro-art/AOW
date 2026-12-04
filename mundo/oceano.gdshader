shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx, fog_disabled;

uniform vec2 origen;
varying vec3 posicion;

void vertex() {
	posicion = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 absoluto = posicion.xz + origen;
	if (length(absoluto) < 49988.0) {
		discard;
	}
	float lejos = smoothstep(55.0, 3600.0, length(posicion - CAMERA_POSITION_WORLD));
	float onda = sin(absoluto.x * 0.13 + absoluto.y * 0.08 + TIME * 1.35);
	onda *= sin(absoluto.y * 0.18 - absoluto.x * 0.075 - TIME * 0.92);
	vec3 agua = vec3(0.13, 0.48, 0.61) * (1.0 + onda * 0.035);
	ALBEDO = mix(agua, vec3(0.60, 0.75, 0.80), lejos);
	ROUGHNESS = 0.47 + lejos * 0.45;
}
