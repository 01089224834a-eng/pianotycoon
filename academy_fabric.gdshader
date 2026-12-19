shader_type spatial;

uniform vec4 base_tint : source_color = vec4(0.32,0.29,0.25,1.0);
uniform vec4 accent_tint : source_color = vec4(0.52,0.33,0.29,1.0);
uniform vec4 thread_tint : source_color = vec4(0.72,0.55,0.37,1.0);
uniform vec2 half_extent = vec2(1.52,2.52);
uniform bool ornamental = true;
uniform float weave_strength = 0.17;
uniform float weave_scale = 360.0;
varying vec3 surface_position;

float band(float value,float center,float width){
	float softness = max(fwidth(value),0.002);
	return 1.0-smoothstep(width,width+softness,abs(value-center));
}

void vertex() {
	surface_position = VERTEX;
}

void fragment() {
	vec2 p = surface_position.xz * weave_scale;
	float thread = cos(p.x) * sin(p.y);
	float stitch = sign(cos(p.x * 0.5)) * sign(sin(p.y * 0.5));
	float softened = mix(thread * 0.70 + stitch * 0.30,0.0,smoothstep(0.6,2.2,length(fwidth(p))));
	float patch = sin(surface_position.x*2.0 + surface_position.z*3.0)*0.025;
	vec3 fabric = base_tint.rgb;
	if (ornamental) {
		vec2 position = surface_position.xz;
		vec2 normalized_position = position/half_extent;
		vec2 edge_distance = half_extent-abs(position);
		float edge = min(edge_distance.x,edge_distance.y);
		float stripe = band(edge,0.05,0.012)+band(edge,0.23,0.009)+band(edge,0.272,0.010);
		float dark_border = smoothstep(0.0,0.045,edge)*(1.0-smoothstep(0.26,0.286,edge));
		fabric = mix(fabric,accent_tint.rgb,dark_border*0.82);
		float diamond = abs(normalized_position.x)*1.08+abs(normalized_position.y)*0.73;
		float medallion = band(diamond,0.55,0.013)+band(diamond,0.48,0.009)+band(diamond,0.27,0.009);
		float inner_field = 1.0-smoothstep(0.47,0.56,diamond);
		fabric = mix(fabric,accent_tint.rgb,inner_field*0.42);
		vec2 flower = fract(position/0.47+0.5)-0.5;
		float flower_angle = atan(flower.y,flower.x+0.0001);
		float flower_edge = 0.13+0.047*cos(flower_angle*4.0);
		float petal = band(length(flower),flower_edge,0.024);
		float field = smoothstep(0.31,0.40,edge);
		float frame_vine = band(edge,0.137+sin(max(abs(position.x),abs(position.y))*20.0)*0.033,0.012);
		fabric = mix(fabric,thread_tint.rgb,clamp((stripe+frame_vine)*0.65+medallion*field*0.51+petal*field*0.31,0.0,1.0));
	}
	ALBEDO = fabric * (1.0 + softened*weave_strength + patch);
	ROUGHNESS = 0.92;
	SPECULAR = 0.25;
}
