shader_type spatial;
render_mode cull_back, depth_draw_opaque;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D emission_tex : source_color, hint_default_black, filter_linear_mipmap, repeat_enable;

uniform vec4 albedo_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec2 uv_scale = vec2(1.0, 1.0);
uniform vec2 uv_offset = vec2(0.0, 0.0);
uniform float emission_energy : hint_range(0.0, 12.0) = 2.5;
uniform float normal_strength : hint_range(0.0, 2.0) = 1.0;

uniform float wind_strength : hint_range(0.0, 0.5) = 0.0;
uniform float wind_speed : hint_range(0.0, 10.0) = 2.2;
uniform float foreground_dither : hint_range(0.0, 1.0) = 0.0;

vec2 compute_anti_shimmer_uv(sampler2D tex, vec2 uv) {
	vec2 tex_size = vec2(textureSize(tex, 0));
	vec2 q = uv * tex_size - 0.5;
	vec2 i = floor(q);
	vec2 f = q - i;
	vec2 w = max(fwidth(q), vec2(0.0001));
	vec2 f_aa = clamp((f - 0.5) / w + 0.5, 0.0, 1.0);
	return (i + f_aa + 0.5) / tex_size;
}

float bayer4x4(ivec2 pos) {
	int x = pos.x & 3;
	int y = pos.y & 3;
	int idx = x + y * 4;
	const float m[16] = float[16](
		0.0 / 16.0, 8.0 / 16.0, 2.0 / 16.0, 10.0 / 16.0,
		12.0 / 16.0, 4.0 / 16.0, 14.0 / 16.0, 6.0 / 16.0,
		3.0 / 16.0, 11.0 / 16.0, 1.0 / 16.0, 9.0 / 16.0,
		15.0 / 16.0, 7.0 / 16.0, 13.0 / 16.0, 5.0 / 16.0
	);
	return m[idx];
}

void vertex() {
	if (wind_strength > 0.0001 && COLOR.r > 0.001) {
		float phase = TIME * wind_speed + VERTEX.x * 1.3 + VERTEX.z * 1.7 + VERTEX.y * 0.8;
		VERTEX.x += sin(phase) * wind_strength * COLOR.r;
		VERTEX.z += cos(phase * 0.83) * wind_strength * 0.5 * COLOR.r;
	}
}

void fragment() {
	if (foreground_dither > 0.001) {
		float threshold = bayer4x4(ivec2(FRAGCOORD.xy));
		if (foreground_dither > threshold) {
			discard;
		}
	}

	vec2 uv = UV * uv_scale + uv_offset;
	vec2 duv_x = dFdx(uv);
	vec2 duv_y = dFdy(uv);
	vec2 aa_uv = compute_anti_shimmer_uv(albedo_tex, uv);

	vec4 albedo = textureGrad(albedo_tex, aa_uv, duv_x, duv_y) * albedo_tint;
	vec3 nrm = textureGrad(normal_tex, aa_uv, duv_x, duv_y).rgb;
	vec3 orm = textureGrad(orm_tex, aa_uv, duv_x, duv_y).rgb;
	vec3 emi = textureGrad(emission_tex, aa_uv, duv_x, duv_y).rgb;

	ALBEDO = albedo.rgb;
	NORMAL_MAP = nrm;
	NORMAL_MAP_DEPTH = normal_strength;
	AO = orm.r;
	ROUGHNESS = clamp(orm.g, 0.04, 1.0);
	METALLIC = clamp(orm.b, 0.0, 1.0);
	EMISSION = emi * emission_energy;
}
