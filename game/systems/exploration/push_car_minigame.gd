class_name PushCarMinigame
extends Node

signal progress_updated(progress_01: float, momentum_01: float, bark_line: Dictionary)
signal minigame_completed

var _active: bool = false
var _vehicle: GrifoAzulVehicle
var _party: PlayerPartyController
var _start_z: float = 0.0
var _goal_z: float = -24.0
var _progress: float = 0.0
var _momentum: float = 0.0
var _barks: Array = []
var _next_bark_idx: int = 0
var _bark_thresholds: Array[float] = [0.15, 0.45, 0.75]


func start_minigame(vehicle: GrifoAzulVehicle, party: PlayerPartyController, start_z: float, goal_z: float) -> void:
	_vehicle = vehicle
	_party = party
	_start_z = start_z
	_goal_z = goal_z
	_progress = 0.0
	_momentum = 0.15
	_next_bark_idx = 0
	_active = true

	if DataDB != null:
		_barks = DataDB.get_dialogue("scene1_push_barks")
	if _vehicle != null:
		_vehicle.set_driving_enabled(false)
		_vehicle.set_stalled(true)
	if _party != null:
		_party.set_push_poses(_vehicle.global_position)

	var first_bark: Dictionary = _barks[0] if not _barks.is_empty() else {"speaker": "Bram", "text": "Menos bronca e mais braço!"}
	_next_bark_idx = 1 if _barks.size() > 1 else 0
	progress_updated.emit(0.0, _momentum, first_bark)


func stop_minigame() -> void:
	_active = false


func _process(delta: float) -> void:
	if not _active:
		return

	if Input.is_action_just_pressed("interact"):
		_momentum = minf(1.0, _momentum + 0.28)
		if AudioManager != null:
			AudioManager.play_sfx("push_car", 0.06)

	_momentum = maxf(0.0, _momentum - 0.32 * delta)
	if _momentum > 0.06:
		_progress = minf(1.0, _progress + _momentum * 0.20 * delta)

	var cur_z := lerpf(_start_z, _goal_z, _progress)
	if is_instance_valid(_vehicle):
		_vehicle.global_position.z = cur_z
	if is_instance_valid(_party):
		_party.set_push_poses(_vehicle.global_position)

	var emitted_bark: Dictionary = {}
	if _next_bark_idx < _barks.size() and _next_bark_idx < _bark_thresholds.size():
		if _progress >= _bark_thresholds[_next_bark_idx]:
			emitted_bark = _barks[_next_bark_idx]
			_next_bark_idx += 1

	progress_updated.emit(_progress, _momentum, emitted_bark)

	if _progress >= 1.0:
		_active = false
		if is_instance_valid(_vehicle):
			_vehicle.set_stalled(false)
		if is_instance_valid(_party):
			_party.set_cutscene_locked(false)
		minigame_completed.emit()
