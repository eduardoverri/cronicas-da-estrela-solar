extends Node

signal party_updated
signal inventory_updated
signal flags_updated(key: String, value: Variant)
signal settings_changed
signal radio_changed(station_id: String)
signal objective_changed(obj_key: String)

const SAVE_SCHEMA_VERSION := 1
const DEFAULT_SAVE_PATH := "user://save_slot_1.json"
const SETTINGS_PATH := "user://settings.json"

var current_zone: String = "porto_alvorada"
var player_pos: Vector3 = Vector3(0.0, 0.0, 0.0)
var current_objective_key: String = "obj_talk_regulo"

var world_flags: Dictionary = {
	"has_solar_watch": false,
	"car_boarded_once": false,
	"car_stalled": false,
	"car_pushed_to_workshop": false,
	"sq1_started": false,
	"sq1_key_obtained": false,
	"sq1_completed": false,
	"scene2_sky_cracked": false,
	"viaduct_boss_defeated": false,
	"campfire_cooked": false,
	"campfire_oath_seen": false,
	"dawn_hook_seen": false,
}

var party_members: Dictionary = {}
var inventory: Dictionary = {}
var key_items: Array[String] = []
var unlocked_polaroids: Array[String] = []

var vehicle_state: Dictionary = {
	"mode": "MODO_ESTRADA",
	"radio_station": "estrada_solar",
	"classic_radio_unlocked": false,
}

var settings: Dictionary = {
	"master_vol": 0.85,
	"bgm_vol": 0.80,
	"sfx_vol": 0.85,
	"text_scale": 1.0,
	"locale": "pt_BR",
	"graphics_quality": "balanced",
	"combat_turbo": false,
}


func _ready() -> void:
	_ensure_input_actions()
	load_settings()
	reset_new_game()


func reset_new_game() -> void:
	current_zone = "porto_alvorada"
	player_pos = Vector3(0.0, 0.0, 4.0)
	current_objective_key = "obj_talk_regulo"
	world_flags = {
		"has_solar_watch": false,
		"car_boarded_once": false,
		"car_stalled": false,
		"car_pushed_to_workshop": false,
		"sq1_started": false,
		"sq1_key_obtained": false,
		"sq1_completed": false,
		"scene2_sky_cracked": false,
		"viaduct_boss_defeated": false,
		"campfire_cooked": false,
		"campfire_oath_seen": false,
		"dawn_hook_seen": false,
	}
	inventory = {
		"tonico_solar": 4,
		"biscoito_da_estrada": 3,
		"eter_de_cristal": 3,
	}
	key_items.clear()
	unlocked_polaroids.clear()
	vehicle_state = {
		"mode": "MODO_ESTRADA",
		"radio_station": "estrada_solar",
		"classic_radio_unlocked": false,
	}
	_init_party_from_db()
	party_updated.emit()
	inventory_updated.emit()
	objective_changed.emit(current_objective_key)


func _init_party_from_db() -> void:
	party_members.clear()
	var defaults := {
		"kael": {"name": "Kael", "max_hp": 165, "max_mp": 48, "atk": 28, "def": 18, "mag": 22, "spd": 22},
		"bram": {"name": "Bram", "max_hp": 220, "max_mp": 36, "atk": 26, "def": 28, "mag": 12, "spd": 15},
		"lina": {"name": "Lina", "max_hp": 140, "max_mp": 60, "atk": 18, "def": 15, "mag": 30, "spd": 19},
		"teo": {"name": "Téo", "max_hp": 148, "max_mp": 52, "atk": 22, "def": 16, "mag": 24, "spd": 26},
	}
	for mid in ["kael", "bram", "lina", "teo"]:
		var db_char := DataDB.get_character(mid)
		var base_stats: Dictionary = defaults[mid].duplicate(true)
		if not db_char.is_empty():
			var s: Dictionary = db_char.get("baseStats", {})
			base_stats["max_hp"] = int(s.get("hp", base_stats["max_hp"]))
			base_stats["max_mp"] = int(s.get("mp", base_stats["max_mp"]))
			base_stats["atk"] = int(s.get("atk", base_stats["atk"]))
			base_stats["def"] = int(s.get("def", base_stats["def"]))
			base_stats["mag"] = int(s.get("mag", base_stats["mag"]))
			base_stats["spd"] = int(s.get("spd", base_stats["spd"]))
			base_stats["name"] = str(db_char.get("name", base_stats["name"]))
		party_members[mid] = {
			"id": mid,
			"name": base_stats["name"],
			"base": {
				"max_hp": base_stats["max_hp"],
				"max_mp": base_stats["max_mp"],
				"atk": base_stats["atk"],
				"def": base_stats["def"],
				"mag": base_stats["mag"],
				"spd": base_stats["spd"],
			},
			"hp": base_stats["max_hp"],
			"mp": base_stats["max_mp"],
			"equipped_accessory": "",
			"food_buff_battles": 0,
			"modifiers": [],
		}


func get_stat(member_id: String, stat_name: String) -> int:
	if not party_members.has(member_id):
		return 0
	var m: Dictionary = party_members[member_id]
	var base_dict: Dictionary = m.get("base", {})
	var base_val := float(base_dict.get(stat_name, 0))
	var flat_sum := 0.0
	var pct_sum := 0.0
	for mod in m.get("modifiers", []):
		if mod is Dictionary and str(mod.get("stat", "")) == stat_name:
			if str(mod.get("kind", "flat")) == "flat":
				flat_sum += float(mod.get("value", 0.0))
			else:
				pct_sum += float(mod.get("value", 0.0))
	return maxi(1, int(round((base_val + flat_sum) * (1.0 + pct_sum))))


func equip_accessory(member_id: String, item_id: String) -> void:
	if not party_members.has(member_id):
		return
	unequip_accessory(member_id)
	var m: Dictionary = party_members[member_id]
	m["equipped_accessory"] = item_id
	var item_def := DataDB.get_item(item_id)
	var mods: Array = m.get("modifiers", [])
	if not item_def.is_empty() and item_def.get("statBonuses", {}) is Dictionary:
		var bonuses: Dictionary = item_def["statBonuses"]
		for sname in bonuses.keys():
			mods.append({
				"source": "equip_accessory",
				"stat": str(sname),
				"kind": "flat",
				"value": float(bonuses[sname]),
			})
	elif item_id == "luvas_da_oficina_real":
		mods.append({"source": "equip_accessory", "stat": "mag", "kind": "flat", "value": 6.0})
		mods.append({"source": "equip_accessory", "stat": "atk", "kind": "flat", "value": 3.0})
	m["modifiers"] = mods
	party_updated.emit()


func unequip_accessory(member_id: String) -> void:
	if not party_members.has(member_id):
		return
	var m: Dictionary = party_members[member_id]
	m["equipped_accessory"] = ""
	var filtered: Array = []
	for mod in m.get("modifiers", []):
		if mod is Dictionary and str(mod.get("source", "")) != "equip_accessory":
			filtered.append(mod)
	m["modifiers"] = filtered
	party_updated.emit()


func apply_campfire_recipe(recipe_id: String) -> void:
	var rec := DataDB.get_recipe(recipe_id)
	var hp_bonus := 25.0
	var def_pct := 0.15
	var duration := 5
	if not rec.is_empty():
		var buff: Dictionary = rec.get("buff", {})
		hp_bonus = float(buff.get("maxHpFlat", 25.0))
		def_pct = float(buff.get("defPct", 0.15))
		duration = int(buff.get("remainingBattles", 5))

	for mid in party_members.keys():
		var m: Dictionary = party_members[mid]
		var filtered: Array = []
		for mod in m.get("modifiers", []):
			if mod is Dictionary and str(mod.get("source", "")) != "campfire_food":
				filtered.append(mod)
		filtered.append({"source": "campfire_food", "stat": "max_hp", "kind": "flat", "value": hp_bonus})
		filtered.append({"source": "campfire_food", "stat": "def", "kind": "pct", "value": def_pct})
		m["modifiers"] = filtered
		m["food_buff_battles"] = duration
		m["hp"] = get_stat(mid, "max_hp")
		m["mp"] = get_stat(mid, "max_mp")
	set_flag("campfire_cooked", true)
	party_updated.emit()


func consume_battle_food_tick() -> void:
	var changed := false
	for mid in party_members.keys():
		var m: Dictionary = party_members[mid]
		var rem := int(m.get("food_buff_battles", 0))
		if rem > 0:
			rem -= 1
			m["food_buff_battles"] = rem
			if rem == 0:
				var filtered: Array = []
				for mod in m.get("modifiers", []):
					if mod is Dictionary and str(mod.get("source", "")) != "campfire_food":
						filtered.append(mod)
				m["modifiers"] = filtered
				m["hp"] = mini(int(m.get("hp", 1)), get_stat(mid, "max_hp"))
			changed = true
	if changed:
		party_updated.emit()


func heal_party_full() -> void:
	for mid in party_members.keys():
		var m: Dictionary = party_members[mid]
		m["hp"] = get_stat(mid, "max_hp")
		m["mp"] = get_stat(mid, "max_mp")
	party_updated.emit()


func set_flag(key: String, value: Variant) -> void:
	world_flags[key] = value
	flags_updated.emit(key, value)


func get_flag(key: String, default_val: Variant = false) -> Variant:
	return world_flags.get(key, default_val)


func set_objective(obj_key: String) -> void:
	current_objective_key = obj_key
	objective_changed.emit(obj_key)


func add_key_item(item_id: String) -> void:
	if not (item_id in key_items):
		key_items.append(item_id)
		inventory_updated.emit()


func has_key_item(item_id: String) -> bool:
	return item_id in key_items


func add_item(item_id: String, amount: int = 1) -> void:
	inventory[item_id] = maxi(0, int(inventory.get(item_id, 0)) + amount)
	inventory_updated.emit()


func consume_item(item_id: String, amount: int = 1) -> bool:
	var cur := int(inventory.get(item_id, 0))
	if cur < amount:
		return false
	inventory[item_id] = cur - amount
	inventory_updated.emit()
	return true


func unlock_polaroid(photo_id: String) -> void:
	if not (photo_id in unlocked_polaroids):
		unlocked_polaroids.append(photo_id)


func cycle_radio() -> String:
	var cur := str(vehicle_state.get("radio_station", "estrada_solar"))
	var classic_ok := bool(vehicle_state.get("classic_radio_unlocked", false))
	var next_station := "off"
	if cur == "estrada_solar":
		next_station = "radio_cristal_classico" if classic_ok else "off"
	elif cur == "radio_cristal_classico":
		next_station = "off"
	else:
		next_station = "estrada_solar"
	vehicle_state["radio_station"] = next_station
	radio_changed.emit(next_station)
	return next_station


func update_setting(key: String, value: Variant) -> void:
	settings[key] = value
	if key == "locale":
		DataDB.set_locale(str(value))
	save_settings()
	settings_changed.emit()


func save_settings() -> void:
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(settings, "\t"))
		f.close()


func load_settings() -> void:
	if FileAccess.file_exists(SETTINGS_PATH):
		var f := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			f.close()
			if parsed is Dictionary:
				for k in parsed.keys():
					settings[k] = parsed[k]
	DataDB.set_locale(str(settings.get("locale", "pt_BR")))


func has_save(path: String = DEFAULT_SAVE_PATH) -> bool:
	return FileAccess.file_exists(path)


func save_to_slot(path: String = DEFAULT_SAVE_PATH) -> bool:
	var payload := {
		"saveSchemaVersion": SAVE_SCHEMA_VERSION,
		"timestamp": Time.get_datetime_string_from_system(true),
		"current_zone": current_zone,
		"current_objective_key": current_objective_key,
		"player_pos": [player_pos.x, player_pos.y, player_pos.z],
		"world_flags": world_flags.duplicate(true),
		"party_members": party_members.duplicate(true),
		"inventory": inventory.duplicate(true),
		"key_items": key_items.duplicate(),
		"unlocked_polaroids": unlocked_polaroids.duplicate(),
		"vehicle_state": vehicle_state.duplicate(true),
	}
	var tmp_path := path + ".tmp"
	var f := FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(payload, "\t"))
	f.close()
	var err := DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp_path), ProjectSettings.globalize_path(path))
	if err != OK:
		var f2 := FileAccess.open(path, FileAccess.WRITE)
		if f2 == null:
			return false
		f2.store_string(JSON.stringify(payload, "\t"))
		f2.close()
	return true


func load_from_slot(path: String = DEFAULT_SAVE_PATH) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary):
		return false
	var data: Dictionary = parsed
	if int(data.get("saveSchemaVersion", 0)) != SAVE_SCHEMA_VERSION:
		return false

	current_zone = str(data.get("current_zone", "mirante_da_costa"))
	current_objective_key = str(data.get("current_objective_key", "obj_campfire"))
	var pos_arr: Variant = data.get("player_pos", [0.0, 0.0, 0.0])
	if pos_arr is Array and pos_arr.size() >= 3:
		player_pos = Vector3(float(pos_arr[0]), float(pos_arr[1]), float(pos_arr[2]))
	if data.get("world_flags", {}) is Dictionary:
		world_flags = (data["world_flags"] as Dictionary).duplicate(true)
	if data.get("party_members", {}) is Dictionary:
		party_members = (data["party_members"] as Dictionary).duplicate(true)
	if data.get("inventory", {}) is Dictionary:
		inventory = (data["inventory"] as Dictionary).duplicate(true)
	key_items.clear()
	for ki in data.get("key_items", []):
		key_items.append(str(ki))
	unlocked_polaroids.clear()
	for p in data.get("unlocked_polaroids", []):
		unlocked_polaroids.append(str(p))
	if data.get("vehicle_state", {}) is Dictionary:
		vehicle_state = (data["vehicle_state"] as Dictionary).duplicate(true)

	party_updated.emit()
	inventory_updated.emit()
	objective_changed.emit(current_objective_key)
	return true


func _ensure_input_actions() -> void:
	var bindings := {
		"move_up": [KEY_W, KEY_UP],
		"move_down": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"interact": [KEY_E, KEY_ENTER, KEY_SPACE],
		"cancel": [KEY_ESCAPE, KEY_BACKSPACE],
		"radio_toggle": [KEY_R],
		"turbo_toggle": [KEY_T],
		"camera_toggle": [KEY_C],
		"pause": [KEY_ESCAPE],
		"quick_1": [KEY_1, KEY_F1],
		"quick_2": [KEY_2, KEY_F2],
		"quick_3": [KEY_3, KEY_F3],
		"quick_4": [KEY_4, KEY_F4],
		"quick_5": [KEY_5, KEY_F5],
		"quick_6": [KEY_6, KEY_F6],
		"quick_7": [KEY_7, KEY_F7],
		"quick_8": [KEY_8, KEY_F8],
	}
	for action_name in bindings.keys():
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		if InputMap.action_get_events(action_name).is_empty():
			for kc in bindings[action_name]:
				var ev := InputEventKey.new()
				ev.physical_keycode = kc
				InputMap.action_add_event(action_name, ev)
