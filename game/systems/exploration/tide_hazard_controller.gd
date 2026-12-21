class_name TideHazardController
extends Node

signal tide_state_changed(state_name: String, water_y: float)
signal player_pushed_back_safely

enum TideState { LOW_TIDE, RISING_WARNING, HIGH_TIDE, RECEDING }

var current_state: TideState = TideState.LOW_TIDE
var active: bool = false

var _water_node: Node3D
var _hazard_area: Area3D
var _safe_anchor: Vector3 = Vector3.ZERO
var _party: PlayerPartyController
var _base_water_y: float = -0.35
var _high_water_y: float = 0.22
var _timer: float = 0.0


func setup(water_node: Node3D, hazard_area: Area3D, safe_anchor: Vector3, party: PlayerPartyController) -> void:
	_water_node = water_node
	_hazard_area = hazard_area
	_safe_anchor = safe_anchor
	_party = party
	current_state = TideState.LOW_TIDE
	_timer = 0.0
	active = true
	if is_instance_valid(_water_node):
		_water_node.position.y = _base_water_y


func set_active(enabled: bool) -> void:
	active = enabled


func _process(delta: float) -> void:
	if not active:
		return
	_timer += delta
	var target_y := _base_water_y

	match current_state:
		TideState.LOW_TIDE:
			target_y = _base_water_y
			if _timer >= 2.8:
				current_state = TideState.RISING_WARNING
				_timer = 0.0
				tide_state_changed.emit("RISING_WARNING", target_y)
		TideState.RISING_WARNING:
			target_y = lerpf(_base_water_y, _high_water_y * 0.35, clampf(_timer / 1.2, 0.0, 1.0))
			if _timer >= 1.2:
				current_state = TideState.HIGH_TIDE
				_timer = 0.0
				if AudioManager != null:
					AudioManager.play_sfx("water_splash", 0.05)
				tide_state_changed.emit("HIGH_TIDE", _high_water_y)
		TideState.HIGH_TIDE:
			target_y = _high_water_y
			_check_player_in_tide()
			if _timer >= 1.8:
				current_state = TideState.RECEDING
				_timer = 0.0
				tide_state_changed.emit("RECEDING", target_y)
		TideState.RECEDING:
			target_y = lerpf(_high_water_y, _base_water_y, clampf(_timer / 0.8, 0.0, 1.0))
			if _timer >= 0.8:
				current_state = TideState.LOW_TIDE
				_timer = 0.0
				tide_state_changed.emit("LOW_TIDE", _base_water_y)

	if is_instance_valid(_water_node):
		_water_node.position.y = lerpf(_water_node.position.y, target_y, clampf(delta * 6.0, 0.0, 1.0))


func _check_player_in_tide() -> void:
	if not is_instance_valid(_hazard_area) or not is_instance_valid(_party) or not _party.visible:
		return
	if _hazard_area.overlaps_body(_party):
		# Gentle non-punitive retreat to safe reef anchor
		_party.global_position = _safe_anchor
		_party.reset_trail(_safe_anchor)
		if AudioManager != null:
			AudioManager.play_sfx("water_splash", 0.08)
		player_pushed_back_safely.emit()
