class_name ComboEvaluator
extends RefCounted

const MAX_SYNC := 100

var sync_gauge: int = 0


func reset(initial_sync: int = 0) -> void:
	sync_gauge = clampi(initial_sync, 0, MAX_SYNC)


func add_sync(amount: int) -> int:
	sync_gauge = clampi(sync_gauge + amount, 0, MAX_SYNC)
	return sync_gauge


func can_use_combo(combo_def: Dictionary, units_by_id: Dictionary) -> Dictionary:
	if combo_def.is_empty():
		return {"ok": false, "reason": "unknown_combo"}
	if not bool(combo_def.get("unlocked", false)):
		return {"ok": false, "reason": "combo_locked"}
	var sync_cost: int = int(combo_def.get("syncCost", 100))
	if sync_gauge < sync_cost:
		return {"ok": false, "reason": "insufficient_sync"}
	var mp_each: int = int(combo_def.get("mpCostEach", 0))
	var members: Array = combo_def.get("members", [])
	if members.is_empty():
		return {"ok": false, "reason": "no_members"}
	for mid_var in members:
		var mid: String = str(mid_var)
		if not units_by_id.has(mid):
			return {"ok": false, "reason": "missing_member"}
		var u: Dictionary = units_by_id[mid]
		if not bool(u.get("alive", false)):
			return {"ok": false, "reason": "member_ko"}
		if int(u.get("mp", 0)) < mp_each:
			return {"ok": false, "reason": "insufficient_mp"}
	return {"ok": true, "reason": ""}


func consume_combo_cost(combo_def: Dictionary, units_by_id: Dictionary) -> void:
	var sync_cost: int = int(combo_def.get("syncCost", 100))
	sync_gauge = maxi(0, sync_gauge - sync_cost)
	var mp_each: int = int(combo_def.get("mpCostEach", 0))
	for mid_var in combo_def.get("members", []):
		var mid: String = str(mid_var)
		if units_by_id.has(mid):
			var u: Dictionary = units_by_id[mid]
			u["mp"] = maxi(0, int(u.get("mp", 0)) - mp_each)


func get_available_combos(combo_list: Array, units_by_id: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for c_var in combo_list:
		if c_var is Dictionary:
			var c: Dictionary = c_var
			if bool(c.get("unlocked", false)):
				var check: Dictionary = can_use_combo(c, units_by_id)
				var copy: Dictionary = c.duplicate(true)
				copy["can_use"] = bool(check["ok"])
				copy["reason"] = str(check["reason"])
				out.append(copy)
	return out
