shader_type spatial;
render_mode diffuse_burley;

uniform vec2 origen_region;
varying vec3 punto;

void vertex() {
	punto = VERTEX + vec3(origen_region.x, 0.0, origen_region.y);
}

float grano(vec3 celda) {
	vec3 fracciones = fract(celda * 0.1031);
	fracciones += dot(fracciones, fracciones.yzx + 33.33);
	return fract((fracciones.x + fracciones.y) * fracciones.z);
}

void fragment() {
	float pixel = grano(floor(punto * 4.0));
	float parche = grano(floor(punto * 0.8));
	ALBEDO = COLOR.rgb * (0.86 + parche * 0.17 + pixel * 0.11);
	ROUGHNESS = 0.94;
}
