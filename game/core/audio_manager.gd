extends Node

const SFX_POOL_SIZE := 10

var _bgm_a: AudioStreamPlayer
var _bgm_b: AudioStreamPlayer
var _active_bgm_is_a: bool = true
var _current_bgm_id: String = ""
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_cursor: int = 0
var _stream_cache: Dictionary = {}
var _bgm_tween: Tween
var _duck_tween: Tween


func _ready() -> void:
	_setup_buses()
	_bgm_a = AudioStreamPlayer.new()
	_bgm_a.bus = "BGM"
	add_child(_bgm_a)

	_bgm_b = AudioStreamPlayer.new()
	_bgm_b.bus = "BGM"
	add_child(_bgm_b)

	for i in SFX_POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_sfx_pool.append(p)

	if GameState != null:
		GameState.settings_changed.connect(_apply_volumes_from_settings)
		_apply_volumes_from_settings()


func _exit_tree() -> void:
	_stream_cache.clear()


func _setup_buses() -> void:
	if AudioServer.get_bus_index("BGM") == -1:
		var idx := AudioServer.bus_count
		AudioServer.add_bus(idx)
		AudioServer.set_bus_name(idx, "BGM")
		AudioServer.set_bus_send(idx, "Master")
	if AudioServer.get_bus_index("SFX") == -1:
		var idx := AudioServer.bus_count
		AudioServer.add_bus(idx)
		AudioServer.set_bus_name(idx, "SFX")
		AudioServer.set_bus_send(idx, "Master")


func _apply_volumes_from_settings() -> void:
	if GameState == null:
		return
	_set_bus_linear("Master", float(GameState.settings.get("master_vol", 0.85)))
	_set_bus_linear("BGM", float(GameState.settings.get("bgm_vol", 0.80)))
	_set_bus_linear("SFX", float(GameState.settings.get("sfx_vol", 0.85)))


func _set_bus_linear(bus_name: String, linear_val: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	var clamped := clampf(linear_val, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, clamped <= 0.001)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(clamped, 0.0001)))


func play_bgm(track_id: String, fade_sec: float = 0.6) -> void:
	if track_id.is_empty():
		stop_bgm(fade_sec)
		return
	if track_id == _current_bgm_id:
		return
	_current_bgm_id = track_id

	var stream := _get_or_load_audio(track_id, true)
	if stream == null:
		return

	var incoming := _bgm_b if _active_bgm_is_a else _bgm_a
	var outgoing := _bgm_a if _active_bgm_is_a else _bgm_b
	_active_bgm_is_a = not _active_bgm_is_a

	incoming.stream = stream
	incoming.volume_db = -40.0
	incoming.play()

	if is_instance_valid(_bgm_tween):
		_bgm_tween.kill()
	if DisplayServer.get_name() == "headless" or fade_sec <= 0.05:
		incoming.volume_db = 0.0
		outgoing.stop()
		return

	_bgm_tween = create_tween()
	_bgm_tween.set_parallel(true)
	_bgm_tween.tween_property(incoming, "volume_db", 0.0, fade_sec)
	if outgoing.playing:
		_bgm_tween.tween_property(outgoing, "volume_db", -40.0, fade_sec)
		_bgm_tween.chain().tween_callback(outgoing.stop)


func stop_bgm(fade_sec: float = 0.5) -> void:
	_current_bgm_id = ""
	if is_instance_valid(_bgm_tween):
		_bgm_tween.kill()
	if DisplayServer.get_name() == "headless" or fade_sec <= 0.05:
		_bgm_a.stop()
		_bgm_b.stop()
		return
	_bgm_tween = create_tween()
	_bgm_tween.set_parallel(true)
	if _bgm_a.playing:
		_bgm_tween.tween_property(_bgm_a, "volume_db", -40.0, fade_sec)
	if _bgm_b.playing:
		_bgm_tween.tween_property(_bgm_b, "volume_db", -40.0, fade_sec)
	_bgm_tween.chain().tween_callback(func() -> void:
		_bgm_a.stop()
		_bgm_b.stop()
	)


func play_battle_stinger_and_bgm(bgm_id: String) -> void:
	play_sfx("battle_stinger", 0.0)
	duck_bgm(0.45, -10.0)
	play_bgm(bgm_id, 0.55)


func duck_bgm(duration_sec: float = 0.4, duck_db: float = -8.0) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var active := _bgm_a if _active_bgm_is_a else _bgm_b
	if not active.playing:
		return
	if is_instance_valid(_duck_tween):
		_duck_tween.kill()
	_duck_tween = create_tween()
	_duck_tween.tween_property(active, "volume_db", duck_db, 0.08)
	_duck_tween.tween_property(active, "volume_db", 0.0, duration_sec)


func play_sfx(sfx_id: String, pitch_jitter: float = 0.04) -> void:
	if sfx_id.is_empty():
		return
	var full_id := sfx_id if sfx_id.begins_with("sfx_") else ("sfx_" + sfx_id)
	var stream := _get_or_load_audio(full_id, false)
	if stream == null:
		return
	var player := _sfx_pool[_sfx_cursor]
	_sfx_cursor = (_sfx_cursor + 1) % SFX_POOL_SIZE
	player.stream = stream
	player.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter) if pitch_jitter > 0.0 else 1.0
	player.play()


func _get_or_load_audio(audio_id: String, is_bgm: bool) -> AudioStream:
	if _stream_cache.has(audio_id):
		return _stream_cache[audio_id]
	var res_path := "res://assets/audio/%s.wav" % audio_id
	var stream: AudioStream = null
	if ResourceLoader.exists(res_path):
		stream = load(res_path) as AudioStream
	elif FileAccess.file_exists(res_path):
		stream = _load_wav_direct(res_path, is_bgm)
	if stream == null:
		stream = _build_fallback_wav(is_bgm)
	if stream is AudioStreamWAV and is_bgm:
		(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	_stream_cache[audio_id] = stream
	return stream


func _load_wav_direct(res_path: String, is_bgm: bool) -> AudioStreamWAV:
	var f := FileAccess.open(res_path, FileAccess.READ)
	if f == null:
		return null
	var bytes := f.get_buffer(f.get_length())
	f.close()
	if bytes.size() <= 44:
		return null
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	wav.stereo = false
	wav.data = bytes.slice(44)
	if is_bgm:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = wav.data.size() / 2
	return wav


func _build_fallback_wav(is_bgm: bool) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	wav.stereo = false
	var samples := 2205 if not is_bgm else 22050
	var buf := PackedByteArray()
	buf.resize(samples * 2)
	var freq := 440.0 if not is_bgm else 220.0
	for i in samples:
		var t := float(i) / 22050.0
		var env := 1.0 - (float(i) / float(samples)) if not is_bgm else 0.15
		var s := int(clampf(sin(TAU * freq * t) * 0.2 * env, -1.0, 1.0) * 32767.0)
		buf.encode_s16(i * 2, s)
	wav.data = buf
	if is_bgm:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = samples
	return wav
