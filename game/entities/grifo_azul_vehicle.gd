class_name GrifoAzulVehicle
extends CharacterBody3D

signal speed_changed(speed_kmh: float)
signal radio_toggled(station_id: String)

const MAX_SPEED_KMH := 220.0
const MIN_ROAD_X := -3.4
const MAX_ROAD_X := 3.4

var speed_kmh: float = 0.0
var driving_enabled: bool = false
var stalled: bool = false
var road_center_x: float = 0.0

var _chassis_root: Node3D
var _wheels: Array[MeshInstance3D] = []
var _exhaust_flames: Array[MeshInstance3D] = []
var _smoke_puffs: Array[MeshInstance3D] = []
var _crew_group: Node3D
var _headlight_l: MeshInstance3D
var _headlight_r: MeshInstance3D
var _smoke_timer: float = 0.0
var _flame_time: float = 0.0


func _ready() -> void:
	collision_layer = 4
	collision_mask = 2
	_setup_collision()
	_build_vehicle_mesh()
	set_crew_embarked(false)
	set_stalled(false)


func _setup_collision() -> void:
	if get_node_or_null("CollisionShape3D") == null:
		var col := CollisionShape3D.new()
		col.name = "CollisionShape3D"
		var box := BoxShape3D.new()
		box.size = Vector3(2.1, 1.15, 4.3)
		col.shape = box
		col.position = Vector3(0.0, 0.65, 0.0)
		add_child(col)


func _build_vehicle_mesh() -> void:
	_chassis_root = Node3D.new()
	_chassis_root.name = "ChassisRoot"
	add_child(_chassis_root)

	# Materials: Cobalt blue body, golden aerobronze trim, tan interior, dark tires
	var cobalt_mat := StandardMaterial3D.new()
	cobalt_mat.albedo_color = Color(0.118, 0.251, 0.686) # #1E40AF
	cobalt_mat.metallic = 0.55
	cobalt_mat.roughness = 0.28

	var bronze_mat := StandardMaterial3D.new()
	bronze_mat.albedo_color = Color(0.851, 0.467, 0.024) # #D97706
	bronze_mat.metallic = 0.92
	bronze_mat.roughness = 0.30

	var leather_mat := StandardMaterial3D.new()
	leather_mat.albedo_color = Color(0.573, 0.251, 0.055) # #92400E
	leather_mat.roughness = 0.78

	var glass_mat := StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.22, 0.74, 0.97, 0.55)
	glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_mat.roughness = 0.12

	var tire_mat := StandardMaterial3D.new()
	tire_mat.albedo_color = Color(0.09, 0.10, 0.12)
	tire_mat.roughness = 0.85

	# Lower body chassis (Phase 1 Road Mode — NO side wings!)
	_add_box("LowerHull", Vector3(2.05, 0.42, 4.2), Vector3(0.0, 0.44, 0.0), cobalt_mat)
	# Front hood (sloped look)
	_add_box("FrontHood", Vector3(1.90, 0.28, 1.55), Vector3(0.0, 0.68, -1.25), cobalt_mat)
	# Rear deck & subtle road spoiler
	_add_box("RearDeck", Vector3(1.96, 0.32, 1.10), Vector3(0.0, 0.72, 1.48), cobalt_mat)
	_add_box("RoadSpoiler", Vector3(1.88, 0.08, 0.28), Vector3(0.0, 0.98, 1.92), cobalt_mat)
	_add_box("SpoilerStrutL", Vector3(0.08, 0.18, 0.16), Vector3(-0.65, 0.90, 1.90), bronze_mat)
	_add_box("SpoilerStrutR", Vector3(0.08, 0.18, 0.16), Vector3(0.65, 0.90, 1.90), bronze_mat)

	# Aerobronze golden trim strips (front splitter, side skirts, rear diffuser)
	_add_box("FrontTrim", Vector3(2.08, 0.10, 0.24), Vector3(0.0, 0.24, -2.05), bronze_mat)
	_add_box("SideTrimL", Vector3(0.08, 0.10, 3.8), Vector3(-1.03, 0.28, 0.0), bronze_mat)
	_add_box("SideTrimR", Vector3(0.08, 0.10, 3.8), Vector3(1.03, 0.28, 0.0), bronze_mat)
	_add_box("RearTrim", Vector3(2.02, 0.14, 0.16), Vector3(0.0, 0.28, 2.08), bronze_mat)

	# Convertible open cabin tub & 4 tan seats
	_add_box("CabinFloor", Vector3(1.68, 0.10, 1.75), Vector3(0.0, 0.42, 0.15), leather_mat)
	var seat_positions := [
		Vector3(-0.42, 0.56, -0.15), # Front-left (Kael)
		Vector3(0.42, 0.56, -0.15),  # Front-right (Bram)
		Vector3(-0.42, 0.58, 0.58),  # Rear-left (Lina)
		Vector3(0.42, 0.58, 0.58),   # Rear-right (Téo)
	]
	for sp in seat_positions:
		_add_box("Seat", Vector3(0.50, 0.28, 0.40), sp, leather_mat)

	# Windshield frame + glass
	_add_box("WindshieldFrame", Vector3(1.86, 0.06, 0.08), Vector3(0.0, 1.15, -0.58), bronze_mat)
	var ws := _add_box("WindshieldGlass", Vector3(1.76, 0.42, 0.04), Vector3(0.0, 0.96, -0.55), glass_mat)
	ws.rotation_degrees.x = -24.0

	# Dual crystal headlights
	var hl_mat := StandardMaterial3D.new()
	hl_mat.albedo_color = Color(0.85, 0.95, 1.0)
	hl_mat.emission_enabled = true
	hl_mat.emission = Color(0.22, 0.74, 0.97)
	hl_mat.emission_energy_multiplier = 2.2
	_headlight_l = _add_box("HeadlightL", Vector3(0.32, 0.14, 0.10), Vector3(-0.66, 0.55, -2.08), hl_mat)
	_headlight_r = _add_box("HeadlightR", Vector3(0.32, 0.14, 0.10), Vector3(0.66, 0.55, -2.08), hl_mat)

	# Tail lights
	var tl_mat := StandardMaterial3D.new()
	tl_mat.albedo_color = Color(0.95, 0.35, 0.15)
	tl_mat.emission_enabled = true
	tl_mat.emission = Color(0.96, 0.62, 0.05)
	tl_mat.emission_energy_multiplier = 1.8
	_add_box("TaillightL", Vector3(0.42, 0.12, 0.08), Vector3(-0.68, 0.66, 2.08), tl_mat)
	_add_box("TaillightR", Vector3(0.42, 0.12, 0.08), Vector3(0.68, 0.66, 2.08), tl_mat)

	# 4 Wheels
	var wheel_offsets := [
		Vector3(-0.98, 0.34, -1.32),
		Vector3(0.98, 0.34, -1.32),
		Vector3(-0.98, 0.34, 1.32),
		Vector3(0.98, 0.34, 1.32),
	]
	_wheels.clear()
	for i in wheel_offsets.size():
		var w := MeshInstance3D.new()
		w.name = "Wheel_%d" % i
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.34
		cyl.bottom_radius = 0.34
		cyl.height = 0.24
		w.mesh = cyl
		w.rotation_degrees.z = 90.0
		w.position = wheel_offsets[i]
		w.material_override = tire_mat
		var rim := MeshInstance3D.new()
		var rim_cyl := CylinderMesh.new()
		rim_cyl.top_radius = 0.20
		rim_cyl.bottom_radius = 0.20
		rim_cyl.height = 0.26
		rim.mesh = rim_cyl
		rim.material_override = bronze_mat
		w.add_child(rim)
		_chassis_root.add_child(w)
		_wheels.append(w)

	# Twin solar exhaust flames
	var flame_mat := StandardMaterial3D.new()
	flame_mat.albedo_color = Color(0.98, 0.75, 0.14)
	flame_mat.emission_enabled = true
	flame_mat.emission = Color(0.98, 0.65, 0.12)
	flame_mat.emission_energy_multiplier = 3.0
	_exhaust_flames.clear()
	for x_off in [-0.52, 0.52]:
		var fl := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.02
		cone.bottom_radius = 0.11
		cone.height = 0.55
		fl.mesh = cone
		fl.rotation_degrees.x = 90.0
		fl.position = Vector3(x_off, 0.30, 2.38)
		fl.material_override = flame_mat
		fl.visible = false
		_chassis_root.add_child(fl)
		_exhaust_flames.append(fl)

	# Crew busts (visible when embarked)
	_crew_group = Node3D.new()
	_crew_group.name = "CrewBusts"
	_chassis_root.add_child(_crew_group)
	var crew_defs := [
		{"pos": Vector3(-0.42, 0.74, -0.15), "shirt": Color(0.15, 0.25, 0.55), "hair": Color(0.08, 0.12, 0.22)}, # Kael
		{"pos": Vector3(0.42, 0.78, -0.15), "shirt": Color(0.35, 0.32, 0.28), "hair": Color(0.18, 0.12, 0.08)},  # Bram
		{"pos": Vector3(-0.42, 0.72, 0.58), "shirt": Color(0.75, 0.55, 0.28), "hair": Color(0.45, 0.22, 0.10)},  # Lina
		{"pos": Vector3(0.42, 0.75, 0.58), "shirt": Color(0.12, 0.45, 0.48), "hair": Color(0.08, 0.10, 0.12)},   # Téo
	]
	for cd in crew_defs:
		var torso := MeshInstance3D.new()
		var t_box := BoxMesh.new()
		t_box.size = Vector3(0.28, 0.22, 0.20)
		torso.mesh = t_box
		torso.position = cd["pos"]
		var sm := StandardMaterial3D.new()
		sm.albedo_color = cd["shirt"]
		torso.material_override = sm
		_crew_group.add_child(torso)

		var head := MeshInstance3D.new()
		var h_sph := SphereMesh.new()
		h_sph.radius = 0.13
		h_sph.height = 0.24
		head.mesh = h_sph
		head.position = cd["pos"] + Vector3(0.0, 0.18, 0.0)
		var hm := StandardMaterial3D.new()
		hm.albedo_color = cd["hair"]
		head.material_override = hm
		_crew_group.add_child(head)

	# Smoke puffs for stall
	var smoke_mat := StandardMaterial3D.new()
	smoke_mat.albedo_color = Color(0.45, 0.65, 0.85, 0.65)
	smoke_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_smoke_puffs.clear()
	for i in 4:
		var puff := MeshInstance3D.new()
		var sph := SphereMesh.new()
		sph.radius = 0.22 + float(i) * 0.05
		sph.height = sph.radius * 2.0
		puff.mesh = sph
		puff.position = Vector3(0.0, 0.9 + float(i) * 0.35, -1.5)
		puff.material_override = smoke_mat
		puff.visible = false
		_chassis_root.add_child(puff)
		_smoke_puffs.append(puff)


func _add_box(node_name: String, sz: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var box := BoxMesh.new()
	box.size = sz
	mi.mesh = box
	mi.position = pos
	mi.material_override = mat
	_chassis_root.add_child(mi)
	return mi


func set_crew_embarked(embarked: bool) -> void:
	if is_instance_valid(_crew_group):
		_crew_group.visible = embarked


func set_driving_enabled(enabled: bool) -> void:
	driving_enabled = enabled
	set_crew_embarked(enabled)
	if not enabled:
		speed_kmh = 0.0
		velocity = Vector3.ZERO
		for fl in _exhaust_flames:
			fl.visible = false
		speed_changed.emit(0.0)


func set_stalled(is_stalled: bool) -> void:
	stalled = is_stalled
	for p in _smoke_puffs:
		p.visible = is_stalled


func _physics_process(delta: float) -> void:
	if stalled:
		_smoke_timer += delta
		for i in _smoke_puffs.size():
			var p := _smoke_puffs[i]
			var phase := fmod(_smoke_timer * 1.4 + float(i) * 0.25, 1.0)
			p.position = Vector3(sin(_smoke_timer * 2.0 + float(i)) * 0.22, 0.85 + phase * 1.4, -1.45)
			p.scale = Vector3.ONE * (0.5 + phase * 0.9)

	if not driving_enabled:
		return

	var throttle := Input.get_axis("move_down", "move_up")
	var steer := Input.get_axis("move_left", "move_right")

	if throttle > 0.1:
		speed_kmh = minf(MAX_SPEED_KMH, speed_kmh + 95.0 * delta)
	elif throttle < -0.1:
		speed_kmh = maxf(0.0, speed_kmh - 140.0 * delta)
	else:
		# Gentle cruise deceleration
		speed_kmh = maxf(0.0, speed_kmh - 32.0 * delta)

	var world_speed := (speed_kmh / 3.6) * 0.55
	velocity.z = -world_speed
	velocity.x = steer * (4.5 + world_speed * 0.12)
	velocity.y = 0.0
	move_and_slide()

	# Keep within highway guardrails
	global_position.x = clampf(global_position.x, road_center_x + MIN_ROAD_X, road_center_x + MAX_ROAD_X)
	_chassis_root.rotation.z = lerpf(_chassis_root.rotation.z, -steer * 0.045, delta * 8.0)

	# Spin wheels & pulse solar exhaust flames
	for w in _wheels:
		w.rotate_x(-world_speed * delta * 2.8)
	_flame_time += delta * 24.0
	var show_flame := speed_kmh > 15.0
	for fl in _exhaust_flames:
		fl.visible = show_flame
		if show_flame:
			var s := (0.6 + (speed_kmh / MAX_SPEED_KMH) * 0.9) * (0.88 + sin(_flame_time) * 0.12)
			fl.scale = Vector3(1.0, s, 1.0)

	speed_changed.emit(speed_kmh)


func _process(_delta: float) -> void:
	if not driving_enabled:
		return
	if Input.is_action_just_pressed("radio_toggle"):
		var station := GameState.cycle_radio()
		radio_toggled.emit(station)
		if AudioManager != null:
			AudioManager.play_sfx("ui_click")
			if station == "off":
				AudioManager.stop_bgm(0.4)
			elif station == "radio_cristal_classico":
				AudioManager.play_bgm("bgm_radio_cristal_classico", 0.5)
			else:
				AudioManager.play_bgm("bgm_estrada_solar", 0.5)
