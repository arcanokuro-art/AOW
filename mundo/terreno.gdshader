shader_type spatial;
render_mode diffuse_burley;

uniform vec2 origen_region;
varying vec3 punto;

void vertex() {
	punto = VERTEX + vec3(origen_region.x, 0.0, origen_region.y);
}

float tono(vec2 celda) {
	vec3 p = fract(vec3(celda.xyx) * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float manchas(vec2 posicion) {
	vec2 celda = floor(posicion);
	vec2 mezcla = fract(posicion);
	mezcla = mezcla * mezcla * (3.0 - 2.0 * mezcla);
	return mix(
		mix(tono(celda), tono(celda + vec2(1, 0)), mezcla.x),
		mix(tono(celda + vec2(0, 1)), tono(celda + vec2(1, 1)), mezcla.x),
		mezcla.y
	);
}

void fragment() {
	float pincelada = manchas(punto.xz * vec2(0.63, 1.15));
	float mota = tono(floor(punto.xz * 12.0));
	ALBEDO = COLOR.rgb * (0.89 + 0.18 * pincelada + 0.045 * mota);
	ROUGHNESS = 0.94;
}
