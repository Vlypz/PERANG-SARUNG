shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D grass_albedo : source_color, filter_linear_mipmap;
uniform sampler2D grass_normal : hint_normal, filter_linear_mipmap;
uniform sampler2D grass_roughness : filter_linear_mipmap;
uniform vec3 wind_direction = vec3(0.92, 0.0, 0.38);
uniform float wind_strength : hint_range(0.0, 0.5) = 0.12;
uniform float wind_speed : hint_range(0.0, 5.0) = 1.35;
uniform vec3 player_position = vec3(10000.0, 0.0, 10000.0);
uniform float footstep_strength : hint_range(0.0, 1.0) = 0.0;
uniform float footstep_radius : hint_range(0.2, 4.0) = 1.55;
void vertex() {
 vec3 world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
 float height_weight = UV.y * UV.y;
 float phase = TIME * wind_speed + dot(world_position.xz, wind_direction.xz) * 0.23 + float(INSTANCE_ID) * 0.17;
 float gust = sin(phase) * wind_strength + sin(phase * 0.43 + 1.4) * wind_strength * 0.34;
 vec2 away = world_position.xz - player_position.xz;
 float distance_to_player = length(away);
 float step_falloff = 1.0 - smoothstep(0.0, footstep_radius, distance_to_player);
 vec2 step_direction = normalize(away + vec2(0.0001, 0.0001));
 float step_bend = step_falloff * footstep_strength * 0.34;
 VERTEX.xz += (wind_direction.xz * gust + step_direction * step_bend) * height_weight;
}
void fragment() {
 vec2 uv = vec2(UV.x * 0.12, UV.y);
 ALBEDO = texture(grass_albedo, uv).rgb * vec3(0.50, 0.86, 0.44);
 NORMAL_MAP = texture(grass_normal, uv).rgb;
 ROUGHNESS = texture(grass_roughness, uv).r;
}
