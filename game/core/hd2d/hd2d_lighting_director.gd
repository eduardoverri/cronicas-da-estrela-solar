class_name HD2DLightingDirector
extends Node3D

const PRESETS := {
	"morning_alvorada": {
		"sky_top": Color(0.18, 0.56, 0.88),
		"sky_horizon": Color(0.68, 0.88, 0.96),
		"ground": Color(0.24, 0.34, 0.42),
		"sun_color": Color(1.0, 0.95, 0.82),
		"sun_energy": 1.35,
		"sun_rot": Vector3(-42.0, -32.0, 0.0),
		"ambient_energy": 0.55,
		"fog_enabled": true,
		"fog_density": 0.0045,
		"fog_albedo": Color(0.74, 0.88, 0.95),
	},
	"sky_cracked_attack": {
		"sky_top": Color(0.22, 0.24, 0.36),
		"sky_horizon": Color(0.45, 0.48, 0.58),
		"ground": Color(0.15, 0.16, 0.22),
		"sun_color": Color(0.78, 0.84, 0.96),
		"sun_energy": 0.95,
		"sun_rot": Vector3(-48.0, -24.0, 0.0),
		"ambient_energy": 0.42,
		"fog_enabled": true,
		"fog_density": 0.0085,
		"fog_albedo": Color(0.48, 0.52, 0.62),
	},
	"viaduct_afternoon": {
		"sky_top": Color(0.16, 0.50, 0.84),
		"sky_horizon": Color(0.86, 0.78, 0.64),
		"ground": Color(0.28, 0.26, 0.24),
		"sun_color": Color(1.0, 0.86, 0.66),
		"sun_energy": 1.45,
		"sun_rot": Vector3(-34.0, -45.0, 0.0),
		"ambient_energy": 0.52,
		"fog_enabled": true,
		"fog_density": 0.0055,
		"fog_albedo": Color(0.82, 0.80, 0.76),
	},
	"campfire_night": {
		"sky_top": Color(0.03, 0.06, 0.15),
		"sky_horizon": Color(0.09, 0.15, 0.30),
		"ground": Color(0.04, 0.06, 0.12),
		"sun_color": Color(0.55, 0.68, 0.96),
		"sun_energy": 0.32,
		"sun_rot": Vector3(-52.0, 28.0, 0.0),
		"ambient_energy": 0.26,
		"fog_enabled": true,
		"fog_density": 0.007,
		"fog_albedo": Color(0.10, 0.16, 0.32),
	},
	"dawn_mirante": {
		"sky_top": Color(0.22, 0.42, 0.74),
		"sky_horizon": Color(0.98, 0.66, 0.36),
		"ground": Color(0.28, 0.22, 0.20),
		"sun_color": Color(1.0, 0.78, 0.48),
		"sun_energy": 1.38,
		"sun_rot": Vector3(-18.0, -58.0, 0.0),
		"ambient_energy": 0.50,
		"fog_enabled": true,
		"fog_density": 0.006,
		"fog_albedo": Color(0.94, 0.72, 0.52),
	},
}

var world_environment: WorldEnvironment
var sun_light: DirectionalLight3D

var _env: Environment
var _sky_mat: ProceduralSkyMaterial
var _current_preset: String = "morning_alvorada"
var _base_sun_energy: float = 1.35
var _base_ambient_energy: float = 0.55
var _dimmer_active: bool = false
var _tween: Tween
var _dim_tween: Tween


func _ready() -> void:
	_ensure_rig()
	_connect_settings()
	apply_preset(_current_preset, 0.0)


func _ensure_rig() -> void:
	if world_environment != null:
		return

	_sky_mat = ProceduralSkyMaterial.new()
	var sky := Sky.new()
	sky.sky_material = _sky_mat

	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY
	_env.sky = sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	_env.ambient_light_sky_contribution = 0.75
	_env.tonemap_mode = Environment.TONE_MAPPER_AGX
	_env.tonemap_exposure = 1.0
	_env.adjustment_enabled = true
	_env.adjustment_saturation = 1.10
	_env.adjustment_contrast = 1.05

	_env.glow_enabled = true
	_env.glow_hdr_threshold = 1.15
	_env.glow_intensity = 0.65
	_env.glow_bloom = 0.15

	_env.volumetric_fog_enabled = true
	_env.volumetric_fog_density = 0.0045
	_env.volumetric_fog_emission_energy = 0.25

	world_environment = WorldEnvironment.new()
	world_environment.name = "WorldEnvironment"
	world_environment.environment = _env
	add_child(world_environment)

	sun_light = DirectionalLight3D.new()
	sun_light.name = "SunLight"
	sun_light.shadow_enabled = true
	sun_light.directional_shadow_max_distance = 55.0
	sun_light.shadow_bias = 0.03
	add_child(sun_light)

	_apply_graphics_quality()


func _connect_settings() -> void:
	var gs := get_node_or_null("/root/GameState")
	if gs != null and gs.has_signal("settings_changed"):
		if not gs.settings_changed.is_connected(_apply_graphics_quality):
			gs.settings_changed.connect(_apply_graphics_quality)


func _apply_graphics_quality() -> void:
	if _env == null:
		return
	var quality := "balanced"
	if is_inside_tree():
		var gs := get_node_or_null("/root/GameState")
		if gs != null and "settings" in gs and gs.settings is Dictionary:
			quality = str(gs.settings.get("graphics_quality", "balanced"))
	_env.sdfgi_enabled = (quality == "high")


func apply_preset(preset_name: String, duration: float = 0.8) -> void:
	_ensure_rig()
	var data: Dictionary = PRESETS.get(preset_name, PRESETS["morning_alvorada"])
	_current_preset = preset_name
	_base_sun_energy = float(data["sun_energy"])
	_base_ambient_energy = float(data["ambient_energy"])

	var target_sun_e := _base_sun_energy * (0.48 if _dimmer_active else 1.0)
	var target_amb_e := _base_ambient_energy * (0.48 if _dimmer_active else 1.0)

	if duration <= 0.01 or not is_inside_tree():
		_sky_mat.sky_top_color = data["sky_top"]
		_sky_mat.sky_horizon_color = data["sky_horizon"]
		_sky_mat.ground_bottom_color = data["ground"]
		_sky_mat.ground_horizon_color = data["sky_horizon"]
		sun_light.light_color = data["sun_color"]
		sun_light.light_energy = target_sun_e
		sun_light.rotation_degrees = data["sun_rot"]
		_env.ambient_light_energy = target_amb_e
		_env.volumetric_fog_enabled = bool(data["fog_enabled"])
		_env.volumetric_fog_density = float(data["fog_density"])
		_env.volumetric_fog_albedo = data["fog_albedo"]
		return

	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(_sky_mat, "sky_top_color", data["sky_top"], duration)
	_tween.tween_property(_sky_mat, "sky_horizon_color", data["sky_horizon"], duration)
	_tween.tween_property(_sky_mat, "ground_bottom_color", data["ground"], duration)
	_tween.tween_property(_sky_mat, "ground_horizon_color", data["sky_horizon"], duration)
	_tween.tween_property(sun_light, "light_color", data["sun_color"], duration)
	_tween.tween_property(sun_light, "light_energy", target_sun_e, duration)
	_tween.tween_property(sun_light, "rotation_degrees", data["sun_rot"], duration)
	_tween.tween_property(_env, "ambient_light_energy", target_amb_e, duration)
	_tween.tween_property(_env, "volumetric_fog_density", float(data["fog_density"]), duration)
	_tween.tween_property(_env, "volumetric_fog_albedo", data["fog_albedo"], duration)


func set_battle_dimmer(active: bool, duration: float = 0.25) -> void:
	_ensure_rig()
	_dimmer_active = active
	var factor := 0.48 if active else 1.0
	var target_sun := _base_sun_energy * factor
	var target_amb := _base_ambient_energy * factor

	if duration <= 0.01 or not is_inside_tree():
		sun_light.light_energy = target_sun
		_env.ambient_light_energy = target_amb
		return

	if _dim_tween != null and _dim_tween.is_valid():
		_dim_tween.kill()
	_dim_tween = create_tween().set_parallel(true)
	_dim_tween.tween_property(sun_light, "light_energy", target_sun, duration)
	_dim_tween.tween_property(_env, "ambient_light_energy", target_amb, duration)


func get_sun_direction() -> Vector3:
	if sun_light == null:
		return Vector3(0.45, -0.8, 0.4).normalized()
	return -sun_light.global_transform.basis.z.normalized()
