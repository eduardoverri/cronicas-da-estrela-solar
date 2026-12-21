class_name HD2DCharacterRig
extends Node3D

const PIXEL_SIZE := 0.03125 # 32 PPU (1.0 / 32.0)
const SHADER_PATH := "res://shaders/hd2d_sprite.gdshader"

@export var sprite_id: String = ""
@export var cell_size_px: int = 64
@export var billboard_y: bool = true

var sprite_visual: MeshInstance3D
var sprite_shadow_caster: MeshInstance3D
var contact_blob: MeshInstance3D

var _mat_visual: ShaderMaterial
var _mat_shadow: ShaderMaterial
var _current_state: String = "idle"
var _anim_timer: float = 0.0
var _anim_fps: float = 12.0
var _frame_index: int = 0
var _flip_h: bool = false
var _hit_flash_timer: float = 0.0
var _hit_flash_duration: float = 0.14
var _light_dir: Vector3 = Vector3(0.45, -0.8, 0.4).normalized()

const STATE_FRAMES := {
	"idle": [0, 1],
	"walk": [2, 3],
	"run": [2, 3],
	"attack": [4],
	"special": [5],
	"sit": [5],
	"hurt": [4],
	"victory": [5],
}


func _ready() -> void:
	_ensure_nodes()
	if not sprite_id.is_empty():
		setup(sprite_id, cell_size_px)


func _ensure_nodes() -> void:
	if sprite_visual != null:
		return

	var quad_size := float(cell_size_px) * PIXEL_SIZE
	var quad := QuadMesh.new()
	quad.size = Vector2(quad_size, quad_size)

	var shader := load(SHADER_PATH) as Shader
	_mat_visual = ShaderMaterial.new()
	_mat_visual.shader = shader
	_mat_visual.set_shader_parameter("hframes", 6)
	_mat_visual.set_shader_parameter("vframes", 1)

	_mat_shadow = ShaderMaterial.new()
	_mat_shadow.shader = shader
	_mat_shadow.set_shader_parameter("hframes", 6)
	_mat_shadow.set_shader_parameter("vframes", 1)

	sprite_visual = MeshInstance3D.new()
	sprite_visual.name = "SpriteVisual"
	sprite_visual.mesh = quad
	sprite_visual.material_override = _mat_visual
	sprite_visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sprite_visual.position = Vector3(0.0, quad_size * 0.5, 0.0)
	add_child(sprite_visual)

	sprite_shadow_caster = MeshInstance3D.new()
	sprite_shadow_caster.name = "SpriteShadowCaster"
	sprite_shadow_caster.mesh = quad
	sprite_shadow_caster.material_override = _mat_shadow
	sprite_shadow_caster.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	sprite_shadow_caster.position = Vector3(0.0, quad_size * 0.5, 0.0)
	add_child(sprite_shadow_caster)

	contact_blob = MeshInstance3D.new()
	contact_blob.name = "ContactBlob"
	var blob_mesh := QuadMesh.new()
	var blob_w := quad_size * 0.52
	blob_mesh.size = Vector2(blob_w, blob_w * 0.65)
	contact_blob.mesh = blob_mesh
	contact_blob.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	contact_blob.position = Vector3(0.0, 0.015, 0.0)
	contact_blob.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var blob_mat := StandardMaterial3D.new()
	blob_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	blob_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	blob_mat.albedo_color = Color(0.05, 0.07, 0.14, 0.30)
	blob_mat.albedo_texture = _create_contact_blob_texture()
	contact_blob.material_override = blob_mat
	add_child(contact_blob)

	set_light_direction(_light_dir)


func setup(p_sprite_id: String, p_cell_size_px: int = 64) -> void:
	sprite_id = _resolve_sprite_id(p_sprite_id)
	cell_size_px = p_cell_size_px
	_ensure_nodes()

	var quad_size := float(cell_size_px) * PIXEL_SIZE
	var quad := sprite_visual.mesh as QuadMesh
	quad.size = Vector2(quad_size, quad_size)
	sprite_visual.position = Vector3(0.0, quad_size * 0.5, 0.0)
	sprite_shadow_caster.position = Vector3(0.0, quad_size * 0.5, 0.0)
	var blob_quad := contact_blob.mesh as QuadMesh
	var blob_w := quad_size * 0.52
	blob_quad.size = Vector2(blob_w, blob_w * 0.65)

	var base_path := "res://assets/sprites/%s_sheet" % sprite_id
	var albedo_tex := _load_texture_safe(base_path + ".png", Color(0.75, 0.78, 0.85, 1.0))
	var normal_tex := _load_texture_safe(base_path + "_normal.png", Color(0.5, 0.5, 1.0, 1.0))
	var emission_tex := _load_texture_safe(base_path + "_emission.png", Color(0.0, 0.0, 0.0, 1.0))

	for mat in [_mat_visual, _mat_shadow]:
		mat.set_shader_parameter("albedo_tex", albedo_tex)
		mat.set_shader_parameter("normal_tex", normal_tex)
		mat.set_shader_parameter("emission_tex", emission_tex)


func play_state(state_name: String) -> void:
	if _current_state == state_name:
		return
	_current_state = state_name
	_anim_timer = 0.0
	match state_name:
		"walk", "run":
			_anim_fps = 14.0
		"attack", "special":
			_anim_fps = 15.0
		_:
			_anim_fps = 12.0
	_update_frame_from_state(0)


func set_facing(facing: Variant) -> void:
	var flip := _flip_h
	if facing is bool:
		flip = facing
	elif facing is float or facing is int:
		flip = float(facing) < 0.0
	elif facing is Vector3:
		if absf(facing.x) > 0.01:
			flip = facing.x < 0.0
	elif facing is Vector2:
		if absf(facing.x) > 0.01:
			flip = facing.x < 0.0

	if flip != _flip_h:
		_flip_h = flip
		if _mat_visual != null:
			_mat_visual.set_shader_parameter("flip_h", _flip_h)
		if _mat_shadow != null:
			_mat_shadow.set_shader_parameter("flip_h", _flip_h)


func trigger_hit_flash(duration: float = 0.14) -> void:
	_hit_flash_duration = maxf(0.04, duration)
	_hit_flash_timer = _hit_flash_duration
	if _mat_visual != null:
		_mat_visual.set_shader_parameter("hit_flash", 1.0)


func set_light_direction(light_dir: Vector3) -> void:
	_light_dir = light_dir.normalized()
	if sprite_shadow_caster == null:
		return
	var yaw := atan2(_light_dir.x, _light_dir.z)
	if sprite_shadow_caster.is_inside_tree():
		sprite_shadow_caster.global_rotation = Vector3(0.0, yaw, 0.0)
	else:
		sprite_shadow_caster.rotation = Vector3(0.0, yaw, 0.0)


func set_tint(color: Color) -> void:
	if _mat_visual != null:
		_mat_visual.set_shader_parameter("tint_color", color)


func _process(delta: float) -> void:
	if _mat_visual == null:
		return

	# Stepped 12-15 FPS animation
	var frames: Array = STATE_FRAMES.get(_current_state, [0, 1])
	if frames.size() > 1:
		_anim_timer += delta * _anim_fps
		var step_idx := int(floor(_anim_timer)) % frames.size()
		_update_frame_from_state(step_idx)

	# Hit flash decay
	if _hit_flash_timer > 0.0:
		_hit_flash_timer = maxf(0.0, _hit_flash_timer - delta)
		_mat_visual.set_shader_parameter("hit_flash", _hit_flash_timer / _hit_flash_duration)

	# Y-billboard visual quad toward active camera
	if billboard_y and sprite_visual != null:
		var cam := get_viewport().get_camera_3d() if get_viewport() != null else null
		if cam != null:
			var to_cam := cam.global_position - sprite_visual.global_position
			to_cam.y = 0.0
			if to_cam.length_squared() > 0.0001:
				var yaw := atan2(to_cam.x, to_cam.z)
				sprite_visual.global_rotation = Vector3(0.0, yaw, 0.0)


func _update_frame_from_state(step_idx: int) -> void:
	var frames: Array = STATE_FRAMES.get(_current_state, [0])
	var target_frame := int(frames[clampi(step_idx, 0, frames.size() - 1)])
	if target_frame != _frame_index:
		_frame_index = target_frame
		if _mat_visual != null:
			_mat_visual.set_shader_parameter("frame_index", _frame_index)
		if _mat_shadow != null:
			_mat_shadow.set_shader_parameter("frame_index", _frame_index)


func _resolve_sprite_id(raw_id: String) -> String:
	match raw_id:
		"regulo":
			return "rei_regulo"
		"dario":
			return "mestre_dario"
		"nyx":
			return "capita_nyx"
		"caranguejo_blindado_lider":
			return "caranguejo_blindado"
		"blindado_imperial_mk1":
			return "blindado_mk1"
		_:
			return raw_id


func _load_texture_safe(res_path: String, fallback_color: Color) -> Texture2D:
	if ResourceLoader.exists(res_path):
		var res := load(res_path)
		if res is Texture2D:
			return res
	var abs_path := ProjectSettings.globalize_path(res_path)
	if FileAccess.file_exists(abs_path):
		var img := Image.load_from_file(abs_path)
		if img != null and not img.is_empty():
			return ImageTexture.create_from_image(img)
	var fallback := Image.create(6, 1, false, Image.FORMAT_RGBA8)
	fallback.fill(fallback_color)
	return ImageTexture.create_from_image(fallback)


func _create_contact_blob_texture() -> Texture2D:
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	var center := Vector2(15.5, 15.5)
	for y in 32:
		for x in 32:
			var d := Vector2(x, y).distance_to(center) / 15.0
			var a := clampf(1.0 - d * d, 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	return ImageTexture.create_from_image(img)
