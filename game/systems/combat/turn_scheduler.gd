class_name TurnScheduler
extends RefCounted

const BASE_ACTION_COST := 1000.0

var _units: Dictionary = {}
var _order: Array[String] = []


func clear() -> void:
	_units.clear()
	_order.clear()


func register_unit(unit_id: String, spd: int, is_ally: bool) -> void:
	var safe_spd: float = maxf(1.0, float(spd))
	var initial_av: float = BASE_ACTION_COST / safe_spd
	_units[unit_id] = {
		"id": unit_id,
		"spd": safe_spd,
		"av": initial_av,
		"is_ally": is_ally,
		"alive": true,
	}
	if not (unit_id in _order):
		_order.append(unit_id)


func set_unit_alive(unit_id: String, alive: bool) -> void:
	if _units.has(unit_id):
		var u: Dictionary = _units[unit_id]
		u["alive"] = alive
		if alive and float(u["av"]) <= 0.0:
			u["av"] = BASE_ACTION_COST / float(u["spd"])


func push_back_target(target_id: String, amount: float) -> bool:
	if not _units.has(target_id):
		return false
	var u: Dictionary = _units[target_id]
	if not bool(u["alive"]):
		return false
	u["av"] = float(u["av"]) + maxf(0.0, amount)
	return true


func get_unit_av(unit_id: String) -> float:
	if not _units.has(unit_id):
		return 0.0
	return float((_units[unit_id] as Dictionary).get("av", 0.0))


func advance_to_next() -> String:
	var next_id: String = _find_lowest_av_id(_units)
	if next_id.is_empty():
		return ""
	var min_av: float = float((_units[next_id] as Dictionary)["av"])
	for uid in _order:
		var u: Dictionary = _units[uid]
		if bool(u["alive"]):
			u["av"] = maxf(0.0, float(u["av"]) - min_av)
	var actor: Dictionary = _units[next_id]
	actor["av"] = BASE_ACTION_COST / float(actor["spd"])
	return next_id


func peek_timeline(
	count: int = 6,
	preview_actor_id: String = "",
	preview_actor_delay: float = 0.0,
	preview_target_id: String = "",
	preview_target_pushback: float = 0.0
) -> Array[Dictionary]:
	var sim: Dictionary = {}
	for uid in _order:
		sim[uid] = (_units[uid] as Dictionary).duplicate()

	if not preview_actor_id.is_empty() and sim.has(preview_actor_id):
		var pa: Dictionary = sim[preview_actor_id]
		if bool(pa["alive"]):
			pa["av"] = float(pa["av"]) + maxf(0.0, preview_actor_delay)

	if not preview_target_id.is_empty() and sim.has(preview_target_id):
		var pt: Dictionary = sim[preview_target_id]
		if bool(pt["alive"]):
			pt["av"] = float(pt["av"]) + maxf(0.0, preview_target_pushback)

	var timeline: Array[Dictionary] = []
	for _i in range(count):
		var next_id: String = _find_lowest_av_id(sim)
		if next_id.is_empty():
			break
		var min_av: float = float((sim[next_id] as Dictionary)["av"])
		for uid in _order:
			var su: Dictionary = sim[uid]
			if bool(su["alive"]):
				su["av"] = maxf(0.0, float(su["av"]) - min_av)
		var acting: Dictionary = sim[next_id]
		timeline.append({
			"id": next_id,
			"is_ally": bool(acting["is_ally"]),
		})
		acting["av"] = BASE_ACTION_COST / float(acting["spd"])
	return timeline


func _find_lowest_av_id(pool: Dictionary) -> String:
	var best_id: String = ""
	var best_av: float = 1e12
	for uid in _order:
		if not pool.has(uid):
			continue
		var u: Dictionary = pool[uid]
		if not bool(u["alive"]):
			continue
		var av: float = float(u["av"])
		if av < best_av:
			best_av = av
			best_id = uid
	return best_id
