shader_type spatial;

uniform vec4 dark_wood : source_color;
uniform vec4 light_wood : source_color;
uniform vec3 fiber_scale = vec3(2.0, 44.0, 36.0);
varying float plank_tone;
varying vec3 grain_position;

float hash(vec3 p) {
	return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453);
}

float noise3(vec3 p) {
	vec3 index = floor(p);
	vec3 blend = fract(p);
	blend = blend * blend * (3.0 - 2.0 * blend);
	float lo = mix(mix(hash(index), hash(index + vec3(1,0,0)), blend.x),
		mix(hash(index + vec3(0,1,0)), hash(index + vec3(1,1,0)), blend.x), blend.y);
	float hi = mix(mix(hash(index + vec3(0,0,1)), hash(index + vec3(1,0,1)), blend.x),
		mix(hash(index + vec3(0,1,1)), hash(index + vec3(1,1,1)), blend.x), blend.y);
	return mix(lo, hi, blend.z);
}

void vertex() {
	grain_position = VERTEX;
	plank_tone = (INSTANCE_CUSTOM.r - 0.5) * 0.24 * INSTANCE_CUSTOM.g;
}

void fragment() {
	vec3 fiber = grain_position * fiber_scale;
	float large_swirl = noise3(fiber * 0.19);
	float bands = sin((fiber.y + fiber.z) * 1.91 + 4.2 * large_swirl) * 0.5 + 0.5;
	float fine = noise3(fiber * 2.0);
	float grain = clamp(0.26 * bands + 0.39 * large_swirl + 0.30 * fine + plank_tone, 0.0, 1.0);
	ALBEDO = mix(dark_wood.rgb, light_wood.rgb, grain);
	ROUGHNESS = mix(0.48, 0.75, fine);
	SPECULAR = 0.41;
}
