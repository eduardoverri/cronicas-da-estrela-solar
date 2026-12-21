shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_disable;
uniform sampler2D emission_tex : source_color, hint_default_black, filter_linear_mipmap, repeat_disable;

uniform int hframes : hint_range(1, 32) = 6;
uniform int vframes : hint_range(1, 32) = 1;
uniform int frame_index : hint_range(0, 63) = 0;
uniform bool flip_h = false;

uniform vec4 tint_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float emission_energy : hint_range(0.0, 12.0) = 2.8;
uniform float hit_flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 hit_flash_color : source_color = vec4(1.0, 0.96, 0.88, 1.0);
uniform float wrap_amount : hint_range(0.0, 1.0) = 0.35;
uniform vec3 rim_color : source_color = vec3(1.0, 0.92, 0.72);
uniform float rim_power : hint_range(0.5, 8.0) = 3.0;
uniform float rim_strength : hint_range(0.0, 2.0) = 0.35;

vec2 compute_anti_shimmer_uv(sampler2D tex, vec2 uv) {
	vec2 tex_size = vec2(textureSize(tex, 0));
	vec2 q = uv * tex_size - 0.5;
	vec2 i = floor(q);
	vec2 f = q - i;
	vec2 w = max(fwidth(q), vec2(0.0001));
	vec2 f_aa = clamp((f - 0.5) / w + 0.5, 0.0, 1.0);
	return (i + f_aa + 0.5) / tex_size;
}

void fragment() {
	float hf = float(max(hframes, 1));
	float vf = float(max(vframes, 1));
	float col = mod(float(frame_index), hf);
	float row = floor(float(frame_index) / hf);

	vec2 local_uv = UV;
	if (flip_h) {
		local_uv.x = 1.0 - local_uv.x;
	}
	vec2 cell_size = vec2(1.0 / hf, 1.0 / vf);
	vec2 atlas_uv = (vec2(col, row) + local_uv) * cell_size;

	vec2 duv_x = dFdx(atlas_uv);
	vec2 duv_y = dFdy(atlas_uv);
	vec2 aa_uv = compute_anti_shimmer_uv(albedo_tex, atlas_uv);

	vec4 albedo = textureGrad(albedo_tex, aa_uv, duv_x, duv_y) * tint_color;
	vec3 nrm = textureGrad(normal_tex, aa_uv, duv_x, duv_y).rgb;
	vec3 emi = textureGrad(emission_tex, aa_uv, duv_x, duv_y).rgb;

	ALBEDO = mix(albedo.rgb, hit_flash_color.rgb, hit_flash);
	ALPHA = albedo.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	NORMAL_MAP = nrm;
	ROUGHNESS = 0.85;
	METALLIC = 0.0;
	EMISSION = emi * emission_energy + hit_flash_color.rgb * (hit_flash * 2.2);
}

void light() {
	float ndotl = dot(NORMAL, LIGHT);
	float wrap = clamp((ndotl + wrap_amount) / (1.0 + wrap_amount), 0.0, 1.0);
	DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * ATTENUATION * wrap;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power) * rim_strength;
	DIFFUSE_LIGHT += rim_color * LIGHT_COLOR * ATTENUATION * rim * wrap;
}
