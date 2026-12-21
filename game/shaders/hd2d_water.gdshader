shader_type spatial;
render_mode cull_back, depth_draw_opaque;

uniform sampler2D foam_noise_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 shallow_color : source_color = vec4(0.08, 0.72, 0.65, 0.78);
uniform vec4 deep_color : source_color = vec4(0.05, 0.36, 0.48, 0.88);
uniform vec4 foam_color : source_color = vec4(0.88, 0.96, 0.96, 0.95);
uniform vec2 uv_scale = vec2(8.0, 8.0);
uniform float wave_speed : hint_range(0.0, 2.0) = 0.25;
uniform float wave_height : hint_range(0.0, 0.2) = 0.04;
uniform float foam_threshold : hint_range(0.1, 0.95) = 0.55;

void vertex() {
	float t = TIME * wave_speed * 6.0;
	VERTEX.y += sin(VERTEX.x * 0.7 + t) * wave_height + cos(VERTEX.z * 0.9 - t * 0.8) * wave_height * 0.6;
}

void fragment() {
	vec2 uv1 = UV * uv_scale + vec2(TIME * wave_speed * 0.35, TIME * wave_speed * 0.20);
	vec2 uv2 = UV * (uv_scale * 1.35) - vec2(TIME * wave_speed * 0.22, TIME * wave_speed * 0.31);

	float n1 = texture(foam_noise_tex, uv1).r;
	float n2 = texture(foam_noise_tex, uv2).r;
	float foam_mask = (n1 + n2) * 0.5;
	float foam = step(foam_threshold, foam_mask);

	float depth_mix = clamp(sin(UV.y * 3.14159) * 0.5 + n1 * 0.35, 0.0, 1.0);
	vec3 water_col = mix(shallow_color.rgb, deep_color.rgb, depth_mix);
	vec3 final_col = mix(water_col, foam_color.rgb, foam);

	ALBEDO = final_col;
	ALPHA = mix(shallow_color.a, foam_color.a, foam);
	ROUGHNESS = mix(0.18, 0.65, foam);
	METALLIC = 0.05;
	EMISSION = foam_color.rgb * foam * 0.12;
}
