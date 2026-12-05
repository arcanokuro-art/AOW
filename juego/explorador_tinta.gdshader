shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;

uniform vec4 color_tinta : source_color = vec4(0.12, 0.10, 0.15, 1.0);
uniform float grosor = 0.001;

void vertex() {
	VERTEX += normalize(NORMAL) * grosor;
}

void fragment() {
	ALBEDO = color_tinta.rgb;
}
