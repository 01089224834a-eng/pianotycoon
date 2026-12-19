shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;

void vertex() {
	VERTEX += NORMAL * 0.018;
}

void fragment() {
	ALBEDO = vec3(0.94,0.72,0.37);
	EMISSION = ALBEDO * 0.24;
}
