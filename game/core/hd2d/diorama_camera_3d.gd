class_name DioramaCamera3D
extends Node3D

enum CameraMode {
	MODE_DIORAMA = 0,
	MODE_TOP_GEAR_CHASE = 1,
}

const DIORAMA_FOV := 28.0
const DIORAMA_DISTANCE := 18.0
const DIORAMA_PITCH_EXPLORE := 32.0
const DIORAMA_PITCH_COMBAT := 26.0
const DIORAMA_MAX_AZIMUTH := 30.0

const CHASE_FOV := 38.0
const CHASE_HEIGHT := 2.35
const CHASE_DISTANCE := 6.2
const CHASE_LOOK_AHEAD := 12.0

var camera: Camera3D
var _cam_attrs: CameraAttributesPractical

var _mode: int = CameraMode.MODE_DIORAMA
var _follow_target: Node3D
var _combat_active: bool = false
var _combat_center: Vector3 = Vector3.ZERO
var _azimuth_deg: float = 0.0
var _combo_cut_timer: float = 0.0
var _combo_focus_pos: Vector3 = Vector3.ZERO

var _current_pos: Vector3 = Vector3(0.0, 9.5, 15.0)
var _current_look: Vector3 = Vector3.ZERO
var _current_fov: float = DIORAMA_FOV

var _trauma: float = 0.0
var _noise_time: float = 0.0


func _ready() -> void:
	_ensure_camera()


func _ensure_camera() -> void:
	if camera != null:
		return
	camera = Camera3D.new()
	camera.name = "Camera3D"
	camera.fov = DIORAMA_FOV
	camera.near = 0.25
	camera.far = 350.0
	camera.current = true

	_cam_attrs = CameraAttributesPractical.new()
	_cam_attrs.dof_blur_far_enabled = true
	_cam_attrs.dof_blur_far_distance = 24.0
	_cam_attrs.dof_blur_far_transition = 12.0
	_cam_attrs.dof_blur_near_enabled = true
	_cam_attrs.dof_blur_near_distance = 9.0
	_cam_attrs.dof_blur_near_transition = 5.0
	_cam_attrs.dof_blur_amount = 0.10
	camera.attributes = _cam_attrs

	add_child(camera)


func get_camera() -> Camera3D:
	_ensure_camera()
	return camera


func set_follow_target(node: Node3D) -> void:
	_follow_target = node


func set_camera_mode(mode: int, instant: bool = false) -> void:
	_mode = mode
	_ensure_camera()
	if _mode == CameraMode.MODE_TOP_GEAR_CHASE:
		_cam_attrs.dof_blur_far_enabled = false
		_cam_attrs.dof_blur_near_enabled = false
	else:
		_cam_attrs.dof_blur_far_enabled = true
		_cam_attrs.dof_blur_near_enabled = true

	if instant:
		var target_tf := _compute_desired_pose()
		_current_pos = target_tf[0]
		_current_look = target_tf[1]
		_current_fov = target_tf[2]
		_apply_camera_transform()


func focus_combat_arena(center: Vector3, azimuth_deg: float = 0.0) -> void:
	_combat_active = true
	_combat_center = center
	_azimuth_deg = clampf(azimuth_deg, -DIORAMA_MAX_AZIMUTH, DIORAMA_MAX_AZIMUTH)


func clear_combat_focus() -> void:
	_combat_active = false
	_azimuth_deg = 0.0


func play_combo_camera_cut(attacker_pos: Vector3, target_pos: Vector3) -> void:
	_combo_focus_pos = attacker_pos.lerp(target_pos, 0.55)
	_combo_cut_timer = 1.15
	var dir := target_pos - attacker_pos
	if dir.length_squared() > 0.01:
		var raw_az := rad_to_deg(atan2(dir.x, dir.z)) * 0.35
		_azimuth_deg = clampf(raw_az, -DIORAMA_MAX_AZIMUTH, DIORAMA_MAX_AZIMUTH)


func add_trauma(amount: float) -> void:
	_trauma = clampf(_trauma + amount, 0.0, 1.0)


func _process(delta: float) -> void:
	_ensure_camera()
	_noise_time += delta * 28.0
	if _combo_cut_timer > 0.0:
		_combo_cut_timer = maxf(0.0, _combo_cut_timer - delta)

	var desired := _compute_desired_pose()
	var desired_pos: Vector3 = desired[0]
	var desired_look: Vector3 = desired[1]
	var desired_fov: float = desired[2]

	var rate := 8.5 if _mode == CameraMode.MODE_TOP_GEAR_CHASE else 6.5
	var t := 1.0 - exp(-rate * delta)

	_current_pos = _current_pos.lerp(desired_pos, t)
	_current_look = _current_look.lerp(desired_look, t)
	_current_fov = lerpf(_current_fov, desired_fov, t)

	if _trauma > 0.0:
		_trauma = maxf(0.0, _trauma - delta * 1.8)

	_apply_camera_transform()


func _compute_desired_pose() -> Array:
	if _mode == CameraMode.MODE_TOP_GEAR_CHASE:
		var target_pos := Vector3.ZERO
		var forward := Vector3.FORWARD
		if _follow_target != null and is_instance_valid(_follow_target):
			target_pos = _follow_target.global_position
			forward = -_follow_target.global_transform.basis.z.normalized()
		var pos := target_pos - forward * CHASE_DISTANCE + Vector3(0.0, CHASE_HEIGHT, 0.0)
		var look := target_pos + forward * CHASE_LOOK_AHEAD + Vector3(0.0, 0.85, 0.0)
		return [pos, look, CHASE_FOV]

	# MODE_DIORAMA
	var anchor := Vector3.ZERO
	if _combo_cut_timer > 0.0:
		anchor = _combo_focus_pos
	elif _combat_active:
		anchor = _combat_center
	elif _follow_target != null and is_instance_valid(_follow_target):
		anchor = _follow_target.global_position + Vector3(0.0, 0.8, 0.0)

	var pitch_deg := DIORAMA_PITCH_COMBAT if (_combat_active or _combo_cut_timer > 0.0) else DIORAMA_PITCH_EXPLORE
	var dist := DIORAMA_DISTANCE * (0.76 if _combo_cut_timer > 0.0 else 1.0)
	var pitch_rad := deg_to_rad(pitch_deg)
	var az_rad := deg_to_rad(clampf(_azimuth_deg, -DIORAMA_MAX_AZIMUTH, DIORAMA_MAX_AZIMUTH))

	var horiz := cos(pitch_rad) * dist
	var vert := sin(pitch_rad) * dist
	var offset := Vector3(sin(az_rad) * horiz, vert, cos(az_rad) * horiz)
	return [anchor + offset, anchor, DIORAMA_FOV]


func _apply_camera_transform() -> void:
	var shake := Vector3.ZERO
	if _trauma > 0.001:
		var mag := _trauma * _trauma * 0.42
		shake = Vector3(
			sin(_noise_time * 1.7) * mag,
			cos(_noise_time * 2.3) * mag * 0.85,
			sin(_noise_time * 1.1) * mag * 0.4
		)

	var cam_pos := _current_pos + shake
	var look_target := _current_look + shake * 0.35
	if cam_pos.distance_squared_to(look_target) > 0.001:
		camera.look_at_from_position(cam_pos, look_target, Vector3.UP)
	camera.fov = _current_fov

	if _mode == CameraMode.MODE_DIORAMA and _cam_attrs != null:
		var focus_dist := cam_pos.distance_to(look_target)
		_cam_attrs.dof_blur_near_distance = maxf(2.0, focus_dist - 6.5)
		_cam_attrs.dof_blur_far_distance = focus_dist + 7.5
