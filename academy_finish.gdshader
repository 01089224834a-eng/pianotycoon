shader_type spatial;

uniform vec4 tint : source_color = vec4(0.62,0.54,0.46,1.0);
uniform float roughness = 0.85;
uniform float texture_strength = 0.10;
varying vec3 local_position;

float grain(vec3 p){
	return fract(sin(dot(p,vec3(57.72,113.28,19.91))) * 19471.13);
}

void vertex(){
	local_position = VERTEX;
}

void fragment(){
	vec3 coarse = local_position*12.0;
	float uneven = sin(coarse.x*0.49+coarse.z)*cos(coarse.y*0.7-coarse.z*0.43);
	float aggregate = grain(floor(local_position*110.0));
	float antialias = 1.0-smoothstep(0.006,0.033,length(fwidth(local_position)));
	vec3 albedo = tint.rgb * (1.0+texture_strength*(uneven*0.24+(aggregate-0.5)*antialias*0.85));
	ALBEDO = albedo;
	ROUGHNESS = roughness;
	SPECULAR = 0.42;
}
