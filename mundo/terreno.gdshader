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
	vec3 color = COLOR.rgb;
	float radio = length(punto.xz);
	float plaza = 1.0 - smoothstep(62.0, 65.0, max(abs(punto.x), abs(punto.z)));
	vec2 calle = abs(mod(punto.xz + 24.0, 48.0) - 24.0);
	float avenida = 1.0 - smoothstep(8.5, 10.0, min(abs(punto.x), abs(punto.z)));
	float adoquin = 1.0 - smoothstep(3.4, 4.3, min(calle.x, calle.y));
	float recinto = 1.0 - smoothstep(1493.0, 1508.0, radio);
	float piedra = recinto * max(plaza, max(avenida, adoquin));
	vec2 junta = abs(fract(vec2(punto.x + floor(punto.z / 0.72) * 0.36, punto.z) / 0.72) - 0.5);
	float bordes = smoothstep(0.41, 0.48, max(junta.x, junta.y));
	float distancia = length(VERTEX);
	bordes *= 1.0 - smoothstep(22.0, 110.0, distancia);
	vec3 adoquin_color = mix(vec3(0.41, 0.36, 0.32), vec3(0.56, 0.49, 0.41), plaza);
	color = mix(color, adoquin_color * (1.0 - 0.18 * bordes), piedra);
	ALBEDO = color * (0.89 + 0.18 * pincelada + 0.045 * mota);
	ROUGHNESS = 0.94;
}
