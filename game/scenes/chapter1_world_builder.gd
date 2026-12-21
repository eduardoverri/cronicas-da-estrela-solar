class_name Chapter1WorldBuilder
extends Node3D

var zone_anchors: Dictionary = {
	"porto_alvorada": Vector3(0.0, 0.0, 2.0),
	"car_alvorada": Vector3(4.2, 0.0, -4.5),
	"rodovia_start": Vector3(0.0, 0.0, -16.0),
	"rodovia_stall": Vector3(0.0, 0.0, -50.0),
	"oficina_dario": Vector3(0.0, 0.0, -76.0),
	"praia_rochedos_safe": Vector3(12.5, 0.0, -78.0),
	"praia_rochedos_grotto": Vector3(31.0, 0.0, -78.0),
	"viaduto_entry": Vector3(0.0, 0.0, -104.0),
	"viaduto_arena": Vector3(0.0, 0.0, -114.0),
	"mirante_costa": Vector3(0.0, 0.0, -152.0),
	"mirante_car_park": Vector3(-5.2, 0.0, -148.5),
	"dawn_road_start": Vector3(0.0, 0.0, -146.0),
}

var interactables: Dictionary = {}
var npc_rigs: Dictionary = {}
var imperial_ships: Array[Node3D] = []
var sky_scars: Node3D
var broken_bridge_segment: Node3D
var tide_water_plane: MeshInstance3D
var tide_hazard_area: Area3D
var confetti_particles: CPUParticles3D
var boss_blocker_rig: Node3D


func build_world() -> void:
	_build_sea_and_sky_scars()
	_build_porto_alvorada()
	_build_rodovia_costeira()
	_build_oficina_dario()
	_build_praia_dos_rochedos()
	_build_viaduto_costeiro()
	_build_mirante_e_horizonte_canion()
	_build_world_boundaries()


func _build_sea_and_sky_scars() -> void:
	# Vast coastal sea to the east
	var sea := MeshInstance3D.new()
	sea.name = "CoastalSea"
	var plane := PlaneMesh.new()
	plane.size = Vector2(220.0, 280.0)
	sea.mesh = plane
	sea.position = Vector3(85.0, -1.6, -80.0)

	var water_shader: Variant = load("res://shaders/hd2d_water.gdshader")
	if water_shader is Shader:
		var mat := ShaderMaterial.new()
		mat.shader = water_shader as Shader
		var foam_tex := HD2DMeshBuilder._load_tex_safe("res://assets/textures/water_foam_noise_albedo.png", Color(0.5, 0.5, 0.5))
		mat.set_shader_parameter("foam_noise_tex", foam_tex)
		sea.material_override = mat
	else:
		var std := StandardMaterial3D.new()
		std.albedo_color = Color(0.10, 0.45, 0.62, 0.88)
		std.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		sea.material_override = std
	add_child(sea)

	# Temporal sky scars (hidden until Scene 2 attack)
	sky_scars = Node3D.new()
	sky_scars.name = "SkyTemporalScars"
	sky_scars.visible = false
	for i in 5:
		var scar := HD2DMeshBuilder.create_simple_pbr_box(
			Vector3(3.2 + float(i) * 0.8, 0.14, 0.14),
			Color(0.65, 0.92, 1.0),
			0.1,
			0.0,
			Color(0.38, 0.85, 1.0),
			4.0
		)
		scar.position = Vector3(18.0 + float(i) * 6.5, 18.0 + float(i % 2) * 3.2, -35.0 + float(i) * 8.0)
		scar.rotation_degrees = Vector3(0.0, 0.0, 22.0 - float(i) * 9.0)
		sky_scars.add_child(scar)
	add_child(sky_scars)

	# Distant Imperial Airships (hidden until Scene 2)
	imperial_ships.clear()
	var ship_positions := [
		Vector3(24.0, 14.0, -18.0),
		Vector3(34.0, 16.5, -62.0),
		Vector3(22.0, 13.0, -124.0),
	]
	for idx in ship_positions.size():
		var ship := HD2DMeshBuilder.build_distant_imperial_ship(0.85 if idx > 0 else 1.1)
		ship.position = ship_positions[idx]
		ship.visible = false
		add_child(ship)
		imperial_ships.append(ship)


func _build_porto_alvorada() -> void:
	var zone := Node3D.new()
	zone.name = "Zone_PortoAlvorada"
	add_child(zone)

	# Main cobblestone plaza
	var plaza := HD2DMeshBuilder.create_pbr_box(Vector3(24.0, 1.0, 24.0), "cobble_alvorada", 2.0)
	plaza.position = Vector3(0.0, -0.5, 0.0)
	zone.add_child(plaza)
	_add_static_floor_collider(zone, Vector3(24.0, 1.0, 24.0), Vector3(0.0, -0.5, 0.0))

	# Two Photovoltaic Torii gates (framing plaza behind Régulo & road exit)
	var torii_south := HD2DMeshBuilder.build_photovoltaic_torii(5.5, 6.8)
	torii_south.position = Vector3(0.0, 0.0, -5.2)
	zone.add_child(torii_south)

	var torii_north := HD2DMeshBuilder.build_photovoltaic_torii(5.5, 6.8)
	torii_north.position = Vector3(0.0, 0.0, -10.5)
	zone.add_child(torii_north)

	# Arched red bridge on the left + waterfall
	var bridge := HD2DMeshBuilder.build_arched_red_bridge(8.0, 3.2)
	bridge.position = Vector3(-13.5, 0.2, -1.0)
	zone.add_child(bridge)
	broken_bridge_segment = bridge

	var waterfall := HD2DMeshBuilder.build_waterfall(3.6, 8.0)
	waterfall.position = Vector3(-16.0, -0.5, -8.5)
	waterfall.rotation_degrees.y = 35.0
	zone.add_child(waterfall)

	# Neo-Edo Lighthouse on east peninsula
	var lighthouse := HD2DMeshBuilder.build_lighthouse_tower(14.0)
	lighthouse.position = Vector3(17.0, -0.4, -7.5)
	zone.add_child(lighthouse)

	# Flowering cherry/solarpunk trees
	for tpos in [Vector3(-9.5, 0.0, 6.0), Vector3(9.5, 0.0, 6.0), Vector3(-9.5, 0.0, -8.0)]:
		var tree := HD2DMeshBuilder.build_flowering_tree(4.4)
		tree.position = tpos
		zone.add_child(tree)

	# Golden Festival Confetti
	confetti_particles = CPUParticles3D.new()
	confetti_particles.name = "FestivalConfetti"
	confetti_particles.position = Vector3(0.0, 6.5, 0.0)
	confetti_particles.amount = 36
	confetti_particles.lifetime = 3.2
	confetti_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	confetti_particles.emission_box_extents = Vector3(8.0, 0.5, 8.0)
	confetti_particles.gravity = Vector3(0.4, -1.6, 0.0)
	confetti_particles.scale_amount_min = 0.08
	confetti_particles.scale_amount_max = 0.16
	var pmesh := QuadMesh.new()
	pmesh.size = Vector2(0.18, 0.12)
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.98, 0.78, 0.22)
	pmat.emission_enabled = true
	pmat.emission = Color(0.98, 0.75, 0.14)
	pmat.emission_energy_multiplier = 1.4
	pmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	pmesh.material = pmat
	confetti_particles.mesh = pmesh
	zone.add_child(confetti_particles)

	# King Régulo NPC + Interactable
	var regulo := _spawn_npc_rig("regulo", Vector3(-1.8, 0.0, -0.5), Vector2(1.0, 0.2))
	zone.add_child(regulo)
	npc_rigs["regulo"] = regulo
	_add_interactable(zone, "npc_regulo", Vector3(-1.8, 0.0, -0.5), "prompt_talk_regulo", "Falar com Rei Régulo")

	# Grifo Azul boarding trigger in Alvorada
	_add_interactable(zone, "board_grifo_alvorada", Vector3(4.2, 0.0, -4.5), "prompt_board_car", "Embarcar no Grifo Azul")


func _build_rodovia_costeira() -> void:
	var zone := Node3D.new()
	zone.name = "Zone_RodoviaCosteira"
	add_child(zone)

	# 56m coastal highway from z = -12 to z = -68
	var road := HD2DMeshBuilder.create_pbr_box(Vector3(9.0, 1.0, 56.0), "asphalt_solar", 2.0)
	road.position = Vector3(0.0, -0.5, -40.0)
	zone.add_child(road)
	_add_static_floor_collider(zone, Vector3(9.0, 1.0, 56.0), Vector3(0.0, -0.5, -40.0))

	# Aerobronze guardrails
	for side in [-1.0, 1.0]:
		var rail := HD2DMeshBuilder.create_pbr_box(Vector3(0.28, 0.65, 56.0), "aerobronze_trim", 2.0)
		rail.position = Vector3(side * 4.35, 0.32, -40.0)
		zone.add_child(rail)

	# Torii arches & coastal cliffs along the road
	for z_pos in [-24.0, -44.0]:
		var t := HD2DMeshBuilder.build_photovoltaic_torii(5.2, 8.2)
		t.position = Vector3(0.0, 0.0, z_pos)
		zone.add_child(t)

	var cliff_wall := HD2DMeshBuilder.create_pbr_box(Vector3(6.0, 7.0, 56.0), "cliff_rubro", 2.0)
	cliff_wall.position = Vector3(-8.0, 2.5, -40.0)
	zone.add_child(cliff_wall)


func _build_oficina_dario() -> void:
	var zone := Node3D.new()
	zone.name = "Zone_OficinaDario"
	add_child(zone)

	var ground := HD2DMeshBuilder.create_pbr_box(Vector3(22.0, 1.0, 22.0), "cobble_alvorada", 2.0)
	ground.position = Vector3(0.0, -0.5, -79.0)
	zone.add_child(ground)
	_add_static_floor_collider(zone, Vector3(22.0, 1.0, 22.0), Vector3(0.0, -0.5, -79.0))

	var workshop := HD2DMeshBuilder.build_open_workshop(7.2, 5.8)
	workshop.position = Vector3(-4.8, 0.0, -79.0)
	zone.add_child(workshop)

	# Mestre Dario NPC
	var dario := _spawn_npc_rig("dario", Vector3(-3.2, 0.0, -77.5), Vector2(1.0, 0.4))
	zone.add_child(dario)
	npc_rigs["dario"] = dario
	_add_interactable(zone, "npc_dario", Vector3(-3.2, 0.0, -77.5), "prompt_talk_dario", "Falar com Mestre Dario")

	# SQ1 Locked Iron Chest inside workshop
	var chest := HD2DMeshBuilder.create_simple_pbr_box(Vector3(0.95, 0.65, 0.62), Color(0.24, 0.28, 0.34), 0.45, 0.85, Color(0.22, 0.74, 0.97), 0.65)
	chest.position = Vector3(-6.8, 0.45, -80.2)
	zone.add_child(chest)
	_add_interactable(zone, "sq1_locked_chest", Vector3(-6.8, 0.0, -80.2), "prompt_examine_chest", "Examinar Baú Trancado")

	# Grifo Azul boarding trigger at workshop (for Scene 3 drive)
	_add_interactable(zone, "board_grifo_workshop", Vector3(3.2, 0.0, -78.0), "prompt_board_car", "Seguir para o Viaduto")


func _build_praia_dos_rochedos() -> void:
	var zone := Node3D.new()
	zone.name = "Zone_PraiaDosRochedos"
	add_child(zone)

	# Sand trail from workshop east (+X) toward reef grotto
	var beach := HD2DMeshBuilder.create_pbr_box(Vector3(28.0, 0.9, 14.0), "sand_beach", 2.0)
	beach.position = Vector3(24.0, -0.55, -78.0)
	zone.add_child(beach)
	_add_static_floor_collider(zone, Vector3(28.0, 0.9, 14.0), Vector3(24.0, -0.55, -78.0))

	# Stepping-stone reefs
	for rx in [16.5, 20.5, 24.5, 28.5]:
		var reef := HD2DMeshBuilder.create_pbr_box(Vector3(2.2, 0.45, 3.6), "cliff_rubro", 2.0)
		reef.position = Vector3(rx, -0.1, -78.0)
		zone.add_child(reef)

	# Dynamic tide water plane
	tide_water_plane = MeshInstance3D.new()
	tide_water_plane.name = "TideWaterPlane"
	var pmesh := PlaneMesh.new()
	pmesh.size = Vector2(16.0, 12.0)
	tide_water_plane.mesh = pmesh
	tide_water_plane.position = Vector3(22.5, -0.35, -78.0)
	var water_shader: Variant = load("res://shaders/hd2d_water.gdshader")
	if water_shader is Shader:
		var mat := ShaderMaterial.new()
		mat.shader = water_shader as Shader
		var foam_tex := HD2DMeshBuilder._load_tex_safe("res://assets/textures/water_foam_noise_albedo.png", Color(0.5, 0.5, 0.5))
		mat.set_shader_parameter("foam_noise_tex", foam_tex)
		tide_water_plane.material_override = mat
	zone.add_child(tide_water_plane)

	# Hazard Area3D over the stepping reefs
	tide_hazard_area = Area3D.new()
	tide_hazard_area.name = "TideHazardArea"
	tide_hazard_area.collision_layer = 0
	tide_hazard_area.collision_mask = 1
	tide_hazard_area.position = Vector3(22.5, 0.5, -78.0)
	var hcol := CollisionShape3D.new()
	var hbox := BoxShape3D.new()
	hbox.size = Vector3(13.0, 2.0, 8.0)
	hcol.shape = hbox
	tide_hazard_area.add_child(hcol)
	zone.add_child(tide_hazard_area)

	# 3 Armored Crabs at grotto
	var leader_crab := _spawn_npc_rig("caranguejo_blindado_lider", Vector3(32.5, 0.0, -78.0), Vector2(-1.0, 0.0))
	leader_crab.scale = Vector3.ONE * 1.25
	zone.add_child(leader_crab)
	npc_rigs["sq1_crab_leader"] = leader_crab
	_add_interactable(zone, "sq1_crabs_trigger", Vector3(31.5, 0.0, -78.0), "prompt_confront_crabs", "Enfrentar Caranguejos-Blindados")


func _build_viaduto_costeiro() -> void:
	var zone := Node3D.new()
	zone.name = "Zone_ViadutoCosteiro"
	add_child(zone)

	var deck := HD2DMeshBuilder.create_pbr_box(Vector3(10.0, 1.0, 48.0), "asphalt_solar", 2.0)
	deck.position = Vector3(0.0, -0.5, -114.0)
	zone.add_child(deck)
	_add_static_floor_collider(zone, Vector3(10.0, 1.0, 48.0), Vector3(0.0, -0.5, -114.0))

	for side in [-1.0, 1.0]:
		var rail := HD2DMeshBuilder.create_pbr_box(Vector3(0.32, 0.72, 48.0), "aerobronze_trim", 2.0)
		rail.position = Vector3(side * 4.8, 0.36, -114.0)
		zone.add_child(rail)

	for z_arch in [-98.0, -114.0, -130.0]:
		var arch := HD2DMeshBuilder.build_coastal_viaduct_arch(10.0, 6.0)
		arch.position = Vector3(0.0, -6.5, z_arch)
		arch.rotation_degrees.y = 90.0
		zone.add_child(arch)

	# Blindado Imperial MK-I blocking viaduct
	boss_blocker_rig = _spawn_npc_rig("blindado_imperial_mk1", Vector3(0.0, 0.0, -118.0), Vector2(0.0, 1.0), 96)
	zone.add_child(boss_blocker_rig)
	npc_rigs["boss_mk1"] = boss_blocker_rig
	_add_interactable(zone, "boss_viaduct_mk1", Vector3(0.0, 0.0, -116.5), "prompt_boss_viaduct", "Enfrentar Blindado Imperial MK-I")


func _build_mirante_e_horizonte_canion() -> void:
	var zone := Node3D.new()
	zone.name = "Zone_MiranteDaCosta"
	add_child(zone)

	var overlook := HD2DMeshBuilder.create_pbr_box(Vector3(24.0, 1.0, 30.0), "grass_coastal", 2.0)
	overlook.position = Vector3(0.0, -0.5, -153.0)
	zone.add_child(overlook)
	_add_static_floor_collider(zone, Vector3(24.0, 1.0, 30.0), Vector3(0.0, -0.5, -153.0))

	# Marco da Estrada (Campfire + pot + stone lantern + OmniLight3D)
	var marco := HD2DMeshBuilder.build_marco_da_estrada()
	marco.position = Vector3(0.0, 0.0, -152.0)
	zone.add_child(marco)
	_add_interactable(zone, "campfire_marco", Vector3(0.0, 0.0, -152.0), "prompt_campfire", "Acampar no Marco da Estrada")

	# Distant Cânion Vento Rubro horizon mesas (for Chapter 2 hook!)
	for mpos in [Vector3(-18.0, 4.0, -198.0), Vector3(16.0, 5.5, -206.0), Vector3(0.0, 3.0, -225.0)]:
		var mesa := HD2DMeshBuilder.create_pbr_box(Vector3(14.0, 12.0, 12.0), "cliff_rubro", 2.0)
		mesa.position = mpos
		zone.add_child(mesa)

	var dawn_road := HD2DMeshBuilder.create_pbr_box(Vector3(8.5, 0.8, 55.0), "asphalt_solar", 2.0)
	dawn_road.position = Vector3(0.0, -0.4, -195.0)
	zone.add_child(dawn_road)


func _build_world_boundaries() -> void:
	# Invisible walls preventing falling off the coastal world
	var walls := [
		[Vector3(1.0, 6.0, 26.0), Vector3(-12.5, 3.0, 0.0)],
		[Vector3(1.0, 6.0, 26.0), Vector3(12.5, 3.0, 0.0)],
		[Vector3(26.0, 6.0, 1.0), Vector3(0.0, 3.0, 12.5)],
		[Vector3(1.0, 6.0, 60.0), Vector3(-5.0, 3.0, -40.0)],
		[Vector3(1.0, 6.0, 60.0), Vector3(5.0, 3.0, -40.0)],
		[Vector3(1.0, 6.0, 50.0), Vector3(-5.2, 3.0, -114.0)],
		[Vector3(1.0, 6.0, 50.0), Vector3(5.2, 3.0, -114.0)],
		[Vector3(26.0, 6.0, 1.0), Vector3(0.0, 3.0, -168.5)],
	]
	var body := StaticBody3D.new()
	body.name = "WorldBoundaries"
	body.collision_layer = 2
	body.collision_mask = 0
	for w in walls:
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = w[0]
		col.shape = box
		col.position = w[1]
		body.add_child(col)
	add_child(body)


func _add_static_floor_collider(parent: Node3D, sz: Vector3, pos: Vector3) -> void:
	var sb := StaticBody3D.new()
	sb.collision_layer = 2
	sb.collision_mask = 0
	sb.position = pos
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = sz
	col.shape = box
	sb.add_child(col)
	parent.add_child(sb)


func _spawn_npc_rig(sprite_id: String, pos: Vector3, facing: Vector2, cell_px: int = 64) -> Node3D:
	var rig_path := "res://core/hd2d/hd2d_character_rig.gd"
	if ResourceLoader.exists(rig_path) or FileAccess.file_exists(rig_path):
		var sc: Variant = load(rig_path)
		if sc is GDScript:
			var rig: Node3D = (sc as GDScript).new()
			rig.name = "NPC_" + sprite_id
			rig.position = pos
			if rig.has_method("setup"):
				rig.setup(sprite_id, cell_px)
			if rig.has_method("set_facing"):
				rig.set_facing(facing)
			return rig
	var fallback := Node3D.new()
	fallback.position = pos
	return fallback


func _add_interactable(parent: Node3D, id: String, pos: Vector3, prompt_key: String, fallback: String) -> Interactable3D:
	var inter := Interactable3D.new()
	inter.name = "Interactable_" + id
	inter.interact_id = id
	inter.prompt_key = prompt_key
	inter.prompt_fallback = fallback
	inter.position = pos
	parent.add_child(inter)
	interactables[id] = inter
	return inter


func set_scene2_attack_visuals(active: bool) -> void:
	if is_instance_valid(sky_scars):
		sky_scars.visible = active
	for ship in imperial_ships:
		if is_instance_valid(ship):
			ship.visible = active
	if is_instance_valid(broken_bridge_segment) and active:
		broken_bridge_segment.rotation_degrees.z = -18.0
		broken_bridge_segment.position.y = -1.2
