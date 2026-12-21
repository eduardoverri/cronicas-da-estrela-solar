class_name PlayerPartyController
extends CharacterBody3D

signal focused_interactable_changed(interactable: Interactable3D)
signal moved_distance(meters: float)

const MOVE_SPEED := 6.4
const GRAVITY := 22.0
const BREADCRUMB_STEP := 0.18
const MAX_BREADCRUMBS := 160
const FOLLOWER_DISTANCES := [1.25, 2.40, 3.55]

var leader_rig: Node3D
var follower_rigs: Array[Node3D] = []
var follower_ids: Array[String] = ["bram", "lina", "teo"]

var _breadcrumbs: Array[Vector3] = []
var _cutscene_locked: bool = false
var _input_enabled: bool = true
var _focused_interactable: Interactable3D = null
var _interact_scanner: Area3D
var _facing: Vector2 = Vector2(0.0, 1.0)
var _last_trail_pos: Vector3 = Vector3.ZERO
var _followers_visible: bool = true


func _ready() -> void:
	collision_layer = 1
	collision_mask = 2
	_setup_collision()
	_build_party_rigs()
	_setup_interact_scanner()
	reset_trail(global_position)


func _setup_collision() -> void:
	if get_node_or_null("CollisionShape3D") == null:
		var col := CollisionShape3D.new()
		col.name = "CollisionShape3D"
		var cap := CapsuleShape3D.new()
		cap.radius = 0.35
		cap.height = 1.4
		col.shape = cap
		col.position = Vector3(0.0, 0.7, 0.0)
		add_child(col)


func _setup_interact_scanner() -> void:
	_interact_scanner = Area3D.new()
	_interact_scanner.name = "InteractScanner"
	_interact_scanner.collision_layer = 0
	_interact_scanner.collision_mask = 8
	_interact_scanner.monitoring = true
	_interact_scanner.monitorable = false
	var col := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 2.6
	col.shape = sph
	_interact_scanner.add_child(col)
	add_child(_interact_scanner)


func _build_party_rigs() -> void:
	leader_rig = _spawn_rig("kael", "KaelRig")
	add_child(leader_rig)

	follower_rigs.clear()
	for i in follower_ids.size():
		var fid := follower_ids[i]
		var rig := _spawn_rig(fid, fid.capitalize() + "Rig")
		rig.top_level = true
		add_child(rig)
		follower_rigs.append(rig)


func _spawn_rig(char_id: String, node_name: String) -> Node3D:
	var rig_path := "res://core/hd2d/hd2d_character_rig.gd"
	if ResourceLoader.exists(rig_path) or FileAccess.file_exists(rig_path):
		var script_res: Variant = load(rig_path)
		if script_res is GDScript:
			var inst: Node3D = (script_res as GDScript).new()
			inst.name = node_name
			if inst.has_method("setup"):
				inst.setup(char_id, 64)
			return inst
	# Fallback visual placeholder if HD2DCharacterRig is not yet present
	var fallback := Node3D.new()
	fallback.name = node_name
	var mesh_inst := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.28
	cap.height = 1.3
	mesh_inst.mesh = cap
	mesh_inst.position = Vector3(0.0, 0.7, 0.0)
	fallback.add_child(mesh_inst)
	return fallback


func reset_trail(origin: Vector3) -> void:
	_breadcrumbs.clear()
	_last_trail_pos = origin
	for i in 36:
		_breadcrumbs.append(origin - Vector3(0.0, 0.0, float(i) * BREADCRUMB_STEP))
	_update_followers(1.0, true)


func set_cutscene_locked(locked: bool) -> void:
	_cutscene_locked = locked
	if locked:
		velocity = Vector3.ZERO
		_play_rig_state(leader_rig, "idle")
		for f in follower_rigs:
			_play_rig_state(f, "idle")


func set_input_enabled(enabled: bool) -> void:
	_input_enabled = enabled


func set_followers_visible(vis: bool) -> void:
	_followers_visible = vis
	for f in follower_rigs:
		if is_instance_valid(f):
			f.visible = vis


func set_party_visible(vis: bool) -> void:
	visible = vis
	if is_instance_valid(leader_rig):
		leader_rig.visible = vis
	set_followers_visible(vis)


func set_campfire_poses(campfire_pos: Vector3) -> void:
	set_cutscene_locked(true)
	set_party_visible(true)
	# Match mockup 09: Lina left, Téo by pot, Bram & Kael on log right
	global_position = campfire_pos + Vector3(1.85, 0.0, 0.45)
	_set_rig_facing(leader_rig, Vector2(-1.0, 0.2))
	_play_rig_state(leader_rig, "sit")

	if follower_rigs.size() >= 3:
		# Bram sitting next to Kael on log
		follower_rigs[0].global_position = campfire_pos + Vector3(1.15, 0.0, -0.35)
		_set_rig_facing(follower_rigs[0], Vector2(-1.0, 0.4))
		_play_rig_state(follower_rigs[0], "sit")
		# Lina kneeling left with camera
		follower_rigs[1].global_position = campfire_pos + Vector3(-1.55, 0.0, 0.75)
		_set_rig_facing(follower_rigs[1], Vector2(1.0, -0.2))
		_play_rig_state(follower_rigs[1], "sit")
		# Téo tending the stew pot
		follower_rigs[2].global_position = campfire_pos + Vector3(-0.95, 0.0, -0.55)
		_set_rig_facing(follower_rigs[2], Vector2(0.8, 0.5))
		_play_rig_state(follower_rigs[2], "sit")


func set_push_poses(car_pos: Vector3) -> void:
	set_cutscene_locked(true)
	set_party_visible(true)
	global_position = car_pos + Vector3(-0.55, 0.0, 2.35)
	_set_rig_facing(leader_rig, Vector2(0.0, -1.0))
	_play_rig_state(leader_rig, "push")

	var offsets := [
		Vector3(0.55, 0.0, 2.35),
		Vector3(-1.05, 0.0, 1.55),
		Vector3(1.05, 0.0, 1.55),
	]
	for i in mini(follower_rigs.size(), offsets.size()):
		follower_rigs[i].global_position = car_pos + offsets[i]
		_set_rig_facing(follower_rigs[i], Vector2(0.0, -1.0))
		_play_rig_state(follower_rigs[i], "push")


func set_all_idle(facing_dir: Vector2 = Vector2(0.0, 1.0)) -> void:
	_facing = facing_dir
	_set_rig_facing(leader_rig, facing_dir)
	_play_rig_state(leader_rig, "idle")
	for f in follower_rigs:
		_set_rig_facing(f, facing_dir)
		_play_rig_state(f, "idle")


func _physics_process(delta: float) -> void:
	if not visible:
		return

	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0.0

	if not _cutscene_locked and _input_enabled:
		var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
		if dir.length() > 0.1:
			var move_vec := Vector3(dir.x, 0.0, dir.y).normalized()
			velocity.x = move_vec.x * MOVE_SPEED
			velocity.z = move_vec.z * MOVE_SPEED
			_facing = Vector2(move_vec.x, move_vec.z)
			_set_rig_facing(leader_rig, _facing)
			_play_rig_state(leader_rig, "walk")
		else:
			velocity.x = move_toward(velocity.x, 0.0, MOVE_SPEED * 10.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, MOVE_SPEED * 10.0 * delta)
			_play_rig_state(leader_rig, "idle")

		move_and_slide()
		var flat_dist := Vector2(global_position.x - _last_trail_pos.x, global_position.z - _last_trail_pos.z).length()
		if flat_dist >= BREADCRUMB_STEP:
			_breadcrumbs.push_front(global_position)
			if _breadcrumbs.size() > MAX_BREADCRUMBS:
				_breadcrumbs.pop_back()
			_last_trail_pos = global_position
			moved_distance.emit(flat_dist)

		_update_followers(delta, false)
		_scan_interactables()
	else:
		if not _cutscene_locked:
			move_and_slide()
		_clear_focus()


func _process(_delta: float) -> void:
	if _cutscene_locked or not _input_enabled or not visible:
		return
	if Input.is_action_just_pressed("interact") and is_instance_valid(_focused_interactable):
		_focused_interactable.trigger()


func _update_followers(delta: float, snap: bool) -> void:
	if not _followers_visible or _breadcrumbs.is_empty():
		return
	for i in follower_rigs.size():
		var rig := follower_rigs[i]
		if not is_instance_valid(rig):
			continue
		var target_pos := _sample_breadcrumb(FOLLOWER_DISTANCES[i])
		if snap:
			rig.global_position = target_pos
			_play_rig_state(rig, "idle")
		else:
			var diff := target_pos - rig.global_position
			diff.y = 0.0
			var dist := diff.length()
			if dist > 0.08:
				rig.global_position = rig.global_position.lerp(target_pos, clampf(delta * 8.5, 0.0, 1.0))
				_set_rig_facing(rig, Vector2(diff.x, diff.z).normalized())
				_play_rig_state(rig, "walk")
			else:
				_play_rig_state(rig, "idle")


func _sample_breadcrumb(dist_back: float) -> Vector3:
	if _breadcrumbs.is_empty():
		return global_position
	var accum := 0.0
	var prev := global_position
	for pt in _breadcrumbs:
		var seg := prev.distance_to(pt)
		if accum + seg >= dist_back and seg > 0.001:
			var t := (dist_back - accum) / seg
			return prev.lerp(pt, t)
		accum += seg
		prev = pt
	return _breadcrumbs[_breadcrumbs.size() - 1]


func _scan_interactables() -> void:
	if not is_instance_valid(_interact_scanner):
		return
	var best: Interactable3D = null
	var best_dist := INF
	for area in _interact_scanner.get_overlapping_areas():
		if area is Interactable3D and (area as Interactable3D).enabled:
			var d := global_position.distance_squared_to(area.global_position)
			if d < best_dist:
				best_dist = d
				best = area as Interactable3D
	if best != _focused_interactable:
		if is_instance_valid(_focused_interactable):
			_focused_interactable.set_focused(false)
		_focused_interactable = best
		if is_instance_valid(_focused_interactable):
			_focused_interactable.set_focused(true)
		focused_interactable_changed.emit(_focused_interactable)


func _clear_focus() -> void:
	if is_instance_valid(_focused_interactable):
		_focused_interactable.set_focused(false)
		_focused_interactable = null
		focused_interactable_changed.emit(null)


func _play_rig_state(rig: Node3D, state_name: String) -> void:
	if is_instance_valid(rig) and rig.has_method("play_state"):
		rig.play_state(state_name)


func _set_rig_facing(rig: Node3D, dir: Vector2) -> void:
	if is_instance_valid(rig) and rig.has_method("set_facing"):
		rig.set_facing(dir)
