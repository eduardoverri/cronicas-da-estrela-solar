class_name HD2DMeshBuilder
extends RefCounted

const PPU := 32.0
const TERRAIN_SHADER_PATH := "res://shaders/hd2d_terrain_pbr.gdshader"

static var _mat_cache: Dictionary = {}


static func clear_cache() -> void:
	_mat_cache.clear()


static func get_terrain_material(mat_id: String, uv_scale: Vector2 = Vector2.ONE, wind_strength: float = 0.0) -> ShaderMaterial:
	var cache_key := "%s_%.2f_%.2f_%.3f" % [mat_id, uv_scale.x, uv_scale.y, wind_strength]
	if _mat_cache.has(cache_key):
		return _mat_cache[cache_key]

	var mat := ShaderMaterial.new()
	mat.shader = load(TERRAIN_SHADER_PATH) as Shader

	var base := "res://assets/textures/%s" % mat_id
	mat.set_shader_parameter("albedo_tex", _load_tex_safe(base + "_albedo.png", Color(0.65, 0.65, 0.65)))
	mat.set_shader_parameter("normal_tex", _load_tex_safe(base + "_normal.png", Color(0.5, 0.5, 1.0)))
	mat.set_shader_parameter("orm_tex", _load_tex_safe(base + "_orm.png", Color(1.0, 0.85, 0.0)))
	mat.set_shader_parameter("emission_tex", _load_tex_safe(base + "_emission.png", Color(0.0, 0.0, 0.0)))
	mat.set_shader_parameter("uv_scale", uv_scale)
	mat.set_shader_parameter("wind_strength", wind_strength)

	_mat_cache[cache_key] = mat
	return mat


static func create_pbr_box(size_m: Vector3, mat_id: String, tex_coverage_m: float = 2.0, tint: Color = Color.WHITE) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size_m
	var uv_x := maxf(1.0, size_m.x / tex_coverage_m)
	var uv_z := maxf(1.0, maxf(size_m.z, size_m.y) / tex_coverage_m)
	var mat := get_terrain_material(mat_id, Vector2(uv_x, uv_z))
	if tint != Color.WHITE:
		mat = mat.duplicate() as ShaderMaterial
		mat.set_shader_parameter("albedo_tint", tint)

	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	return mi


static func create_simple_pbr_box(size_m: Vector3, albedo: Color, roughness: float = 0.78, metallic: float = 0.0, emission: Color = Color.BLACK, emission_energy: float = 0.0) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size_m
	var mat := StandardMaterial3D.new()
	mat.albedo_color = albedo
	mat.roughness = roughness
	mat.metallic = metallic
	if emission_energy > 0.0:
		mat.emission_enabled = true
		mat.emission = emission
		mat.emission_energy_multiplier = emission_energy
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	return mi


static func build_photovoltaic_torii(height_m: float = 5.5, width_m: float = 6.5) -> Node3D:
	var root := Node3D.new()
	root.name = "PhotovoltaicTorii"

	var red_lacquer := Color(0.76, 0.16, 0.14)
	var dark_base := Color(0.16, 0.18, 0.22)
	var solar_panel := Color(0.10, 0.22, 0.42)
	var cyan_vein := Color(0.22, 0.75, 0.96)

	for side: float in [-1.0, 1.0]:
		var x: float = side * (width_m * 0.42)
		var base_ped := create_simple_pbr_box(Vector3(0.65, 0.55, 0.65), dark_base, 0.80, 0.2)
		base_ped.position = Vector3(x, 0.275, 0.0)
		root.add_child(base_ped)

		var col := create_simple_pbr_box(Vector3(0.42, height_m - 0.5, 0.42), red_lacquer, 0.48, 0.08)
		col.position = Vector3(x, height_m * 0.5, 0.0)
		root.add_child(col)

		var vein := create_simple_pbr_box(Vector3(0.44, height_m * 0.65, 0.08), cyan_vein, 0.3, 0.0, cyan_vein, 2.2)
		vein.position = Vector3(x, height_m * 0.48, 0.0)
		root.add_child(vein)

	# Kasagi (top beam) + Nuki (lower beam)
	var nuki := create_simple_pbr_box(Vector3(width_m * 0.96, 0.32, 0.34), red_lacquer, 0.48, 0.1)
	nuki.position = Vector3(0.0, height_m - 1.15, 0.0)
	root.add_child(nuki)

	var kasagi := create_simple_pbr_box(Vector3(width_m * 1.14, 0.45, 0.68), Color(0.78, 0.54, 0.22), 0.34, 0.95)
	kasagi.position = Vector3(0.0, height_m - 0.15, 0.0)
	root.add_child(kasagi)

	# Photovoltaic panels tilted on top
	for p_idx in 2:
		var panel := create_simple_pbr_box(Vector3(width_m * 0.48, 0.10, 0.95), solar_panel, 0.24, 0.65, cyan_vein, 0.6)
		panel.position = Vector3((-0.26 + float(p_idx) * 0.52) * width_m, height_m + 0.16, 0.0)
		panel.rotation_degrees = Vector3(12.0, 0.0, 0.0)
		root.add_child(panel)

	var plaque := create_simple_pbr_box(Vector3(0.65, 0.90, 0.16), Color(0.12, 0.16, 0.24), 0.4, 0.5, Color(0.98, 0.75, 0.15), 1.8)
	plaque.position = Vector3(0.0, height_m - 0.65, 0.0)
	root.add_child(plaque)

	return root


static func build_arched_red_bridge(length_m: float = 8.0, width_m: float = 3.5) -> Node3D:
	var root := Node3D.new()
	root.name = "ArchedRedBridge"
	var segments := 6
	var seg_len := length_m / float(segments)
	for i in segments:
		var t := (float(i) + 0.5) / float(segments) - 0.5
		var arch_y := (0.25 - t * t) * 1.4
		var tilt := -t * 16.0
		var deck := create_pbr_box(Vector3(seg_len + 0.12, 0.28, width_m), "wood_workshop", 2.0)
		deck.position = Vector3(t * length_m, arch_y, 0.0)
		deck.rotation_degrees = Vector3(0.0, 0.0, tilt)
		root.add_child(deck)

		for side in [-1.0, 1.0]:
			var rail := create_simple_pbr_box(Vector3(seg_len + 0.08, 0.55, 0.16), Color(0.76, 0.18, 0.16), 0.55)
			rail.position = Vector3(t * length_m, arch_y + 0.42, side * (width_m * 0.46))
			rail.rotation_degrees = Vector3(0.0, 0.0, tilt)
			root.add_child(rail)
	return root


static func build_lighthouse_tower(height_m: float = 14.0) -> Node3D:
	var root := Node3D.new()
	root.name = "NeoEdoLighthouse"

	var base := create_pbr_box(Vector3(4.2, height_m * 0.45, 4.2), "cobble_alvorada", 2.0)
	base.position = Vector3(0.0, height_m * 0.225, 0.0)
	root.add_child(base)

	var mid := create_pbr_box(Vector3(3.1, height_m * 0.35, 3.1), "cobble_alvorada", 2.0)
	mid.position = Vector3(0.0, height_m * 0.625, 0.0)
	root.add_child(mid)

	var roof := create_simple_pbr_box(Vector3(4.6, 0.45, 4.6), Color(0.14, 0.32, 0.52), 0.35, 0.75)
	roof.position = Vector3(0.0, height_m * 0.82, 0.0)
	root.add_child(roof)

	var lantern := create_simple_pbr_box(Vector3(1.8, 1.6, 1.8), Color(0.98, 0.82, 0.32), 0.2, 0.1, Color(0.98, 0.82, 0.32), 3.4)
	lantern.position = Vector3(0.0, height_m * 0.90, 0.0)
	root.add_child(lantern)

	var spire := create_simple_pbr_box(Vector3(2.8, 0.55, 2.8), Color(0.78, 0.54, 0.22), 0.33, 1.0)
	spire.position = Vector3(0.0, height_m * 0.98, 0.0)
	root.add_child(spire)

	return root


static func build_coastal_viaduct_arch(span_m: float = 10.0, height_m: float = 6.5) -> Node3D:
	var root := Node3D.new()
	root.name = "CoastalViaductArch"

	for side in [-1.0, 1.0]:
		var pillar := create_pbr_box(Vector3(1.4, height_m, 1.8), "cliff_rubro", 2.0)
		pillar.position = Vector3(side * (span_m * 0.44), height_m * 0.5, 0.0)
		root.add_child(pillar)

	var deck := create_pbr_box(Vector3(span_m, 0.75, 2.4), "asphalt_solar", 2.0)
	deck.position = Vector3(0.0, height_m, 0.0)
	root.add_child(deck)

	var trim := create_pbr_box(Vector3(span_m, 0.25, 2.55), "aerobronze_trim", 2.0)
	trim.position = Vector3(0.0, height_m - 0.35, 0.0)
	root.add_child(trim)

	return root


static func build_flowering_tree(height_m: float = 4.5, blossom_color: Color = Color(0.98, 0.72, 0.78)) -> Node3D:
	var root := Node3D.new()
	root.name = "FloweringTree"

	var trunk := create_pbr_box(Vector3(0.65, height_m * 0.58, 0.65), "wood_workshop", 2.0)
	trunk.position = Vector3(0.0, height_m * 0.29, 0.0)
	root.add_child(trunk)

	var canopy_mat := get_terrain_material("grass_coastal", Vector2(2.0, 2.0), 0.14).duplicate() as ShaderMaterial
	canopy_mat.set_shader_parameter("albedo_tint", blossom_color)

	var canopy := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = height_m * 0.38
	sphere.height = height_m * 0.62
	sphere.radial_segments = 8
	sphere.rings = 5
	canopy.mesh = sphere
	canopy.material_override = canopy_mat
	canopy.position = Vector3(0.0, height_m * 0.72, 0.0)
	root.add_child(canopy)

	return root


static func build_waterfall(width_m: float = 3.5, height_m: float = 7.0) -> Node3D:
	var root := Node3D.new()
	root.name = "Waterfall"

	var mesh := QuadMesh.new()
	mesh.size = Vector2(width_m, height_m)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/hd2d_water.gdshader") as Shader
	mat.set_shader_parameter("foam_noise_tex", _load_tex_safe("res://assets/textures/water_foam_noise_albedo.png", Color(0.6, 0.6, 0.6)))
	mat.set_shader_parameter("wave_speed", 0.95)
	mat.set_shader_parameter("foam_threshold", 0.45)

	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = Vector3(0.0, height_m * 0.5, 0.0)
	root.add_child(mi)
	return root


static func build_open_workshop(width_m: float = 7.0, depth_m: float = 5.5) -> Node3D:
	var root := Node3D.new()
	root.name = "DarioOpenWorkshop"

	var floor_slab := create_pbr_box(Vector3(width_m, 0.25, depth_m), "cobble_alvorada", 2.0)
	floor_slab.position = Vector3(0.0, 0.125, 0.0)
	root.add_child(floor_slab)

	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var post := create_pbr_box(Vector3(0.32, 3.4, 0.32), "wood_workshop", 2.0)
			post.position = Vector3(sx * (width_m * 0.44), 1.7, sz * (depth_m * 0.42))
			root.add_child(post)

	var roof := create_pbr_box(Vector3(width_m + 0.8, 0.35, depth_m + 0.8), "wood_workshop", 2.0)
	roof.position = Vector3(0.0, 3.55, 0.0)
	roof.rotation_degrees = Vector3(6.0, 0.0, 0.0)
	root.add_child(roof)

	var solar_trim := create_simple_pbr_box(Vector3(width_m * 0.75, 0.12, 1.4), Color(0.12, 0.26, 0.48), 0.25, 0.7, Color(0.22, 0.75, 0.96), 0.5)
	solar_trim.position = Vector3(0.0, 3.82, -0.4)
	solar_trim.rotation_degrees = Vector3(6.0, 0.0, 0.0)
	root.add_child(solar_trim)

	var workbench := create_pbr_box(Vector3(2.4, 0.9, 0.95), "aerobronze_trim", 2.0)
	workbench.position = Vector3(-1.4, 0.55, -1.2)
	root.add_child(workbench)

	return root


static func build_marco_da_estrada() -> Node3D:
	var root := Node3D.new()
	root.name = "MarcoDaEstrada"

	# 4.0 m x 4.0 m runic stone circle (128x128 at 32 PPU)
	var disc := CylinderMesh.new()
	disc.top_radius = 2.0
	disc.bottom_radius = 2.15
	disc.height = 0.22
	disc.radial_segments = 16
	var slab := MeshInstance3D.new()
	slab.mesh = disc
	slab.material_override = get_terrain_material("marco_stone", Vector2.ONE)
	slab.position = Vector3(0.0, 0.11, 0.0)
	root.add_child(slab)

	# Tripod legs + iron pot
	for i in 3:
		var angle := deg_to_rad(float(i) * 120.0)
		var leg := create_simple_pbr_box(Vector3(0.07, 1.45, 0.07), Color(0.22, 0.20, 0.18), 0.65, 0.7)
		leg.position = Vector3(cos(angle) * 0.26, 0.72, sin(angle) * 0.26)
		leg.rotation = Vector3(sin(angle) * 0.28, 0.0, -cos(angle) * 0.28)
		root.add_child(leg)

	var pot := MeshInstance3D.new()
	var pot_mesh := CylinderMesh.new()
	pot_mesh.top_radius = 0.26
	pot_mesh.bottom_radius = 0.22
	pot_mesh.height = 0.28
	pot.mesh = pot_mesh
	var pot_mat := StandardMaterial3D.new()
	pot_mat.albedo_color = Color(0.16, 0.16, 0.18)
	pot_mat.roughness = 0.55
	pot_mat.metallic = 0.85
	pot.material_override = pot_mat
	pot.position = Vector3(0.0, 0.68, 0.0)
	root.add_child(pot)

	# Stone lantern nearby
	var lantern_post := create_pbr_box(Vector3(0.28, 1.15, 0.28), "wood_workshop", 2.0)
	lantern_post.position = Vector3(-1.35, 0.68, 0.95)
	root.add_child(lantern_post)

	var lantern_glow := create_simple_pbr_box(Vector3(0.34, 0.34, 0.34), Color(0.98, 0.68, 0.20), 0.3, 0.0, Color(0.98, 0.62, 0.15), 2.8)
	lantern_glow.position = Vector3(-1.35, 1.38, 0.95)
	root.add_child(lantern_glow)

	# Warm campfire OmniLight3D (1 shadowed OmniLight3D allowed in budget)
	var fire_light := OmniLight3D.new()
	fire_light.name = "CampfireLight"
	fire_light.light_color = Color(1.0, 0.64, 0.26)
	fire_light.light_energy = 2.6
	fire_light.omni_range = 9.5
	fire_light.shadow_enabled = true
	fire_light.position = Vector3(0.0, 0.52, 0.0)
	root.add_child(fire_light)

	return root


static func build_distant_imperial_ship(scale_factor: float = 1.0) -> Node3D:
	var root := Node3D.new()
	root.name = "ImperialAirship"

	var hull := create_pbr_box(Vector3(12.0, 2.8, 3.6) * scale_factor, "imperial_steel", 2.0)
	root.add_child(hull)

	var bridge := create_pbr_box(Vector3(3.4, 2.0, 2.4) * scale_factor, "imperial_steel", 2.0)
	bridge.position = Vector3(-2.5, 2.2, 0.0) * scale_factor
	root.add_child(bridge)

	var visor := create_simple_pbr_box(Vector3(0.4, 0.35, 2.5) * scale_factor, Color(0.94, 0.26, 0.26), 0.2, 0.0, Color(0.94, 0.26, 0.26), 3.0)
	visor.position = Vector3(-0.7, 2.3, 0.0) * scale_factor
	root.add_child(visor)

	return root


static func _load_tex_safe(res_path: String, fallback_color: Color) -> Texture2D:
	if ResourceLoader.exists(res_path):
		var res := load(res_path)
		if res is Texture2D:
			return res
	var abs_path := ProjectSettings.globalize_path(res_path)
	if FileAccess.file_exists(abs_path):
		var img := Image.load_from_file(abs_path)
		if img != null and not img.is_empty():
			return ImageTexture.create_from_image(img)
	var fallback := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	fallback.fill(fallback_color)
	return ImageTexture.create_from_image(fallback)
