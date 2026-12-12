shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform vec4 shallow_color : source_color = vec4(0.12, 0.48, 0.57, 0.90);
uniform vec4 deep_color : source_color = vec4(0.025, 0.19, 0.30, 0.96);
uniform float wave_strength : hint_range(0.0, 0.18) = 0.045;
uniform float wave_speed : hint_range(0.1, 4.0) = 1.25;
uniform float ripple_scale : hint_range(4.0, 80.0) = 32.0;
uniform float foam_strength : hint_range(0.0, 1.0) = 0.28;

varying vec3 world_position;

void vertex() {
	float t = TIME * wave_speed;
	float wave_a = sin(VERTEX.x * 0.72 + t) * wave_strength;
	float wave_b = cos(VERTEX.z * 0.54 - t * 0.83) * wave_strength * 0.62;
	VERTEX.y += wave_a + wave_b;
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_position.xz;
	float t = TIME * wave_speed;
	float ripple_a = sin(p.x * ripple_scale * 0.10 + p.y * 0.04 + t * 1.8);
	float ripple_b = cos(p.y * ripple_scale * 0.085 - p.x * 0.055 - t * 1.35);
	float ripple = ripple_a * ripple_b;
	float crest = smoothstep(0.76, 0.98, ripple);
	float depth_mix = clamp(0.40 + ripple * 0.12, 0.0, 1.0);
	vec3 water_color = mix(shallow_color.rgb, deep_color.rgb, depth_mix);
	float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 3.0);
	ALBEDO = mix(water_color, vec3(0.58, 0.82, 0.84), crest * foam_strength + fresnel * 0.12);
	METALLIC = 0.10;
	ROUGHNESS = 0.16 + (1.0 - crest) * 0.08;
	ALPHA = mix(shallow_color.a, deep_color.a, depth_mix);
	EMISSION = vec3(0.015, 0.065, 0.075) * (0.5 + crest);
}
