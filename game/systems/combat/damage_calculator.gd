class_name DamageCalculator
extends RefCounted

const DEFENSE_K := 60.0
const CRIT_CHANCE := 0.05
const CRIT_MULTIPLIER := 1.5


static func calculate_damage(
	attacker: Dictionary,
	defender: Dictionary,
	power: float,
	element: String,
	is_magic: bool,
	rng: RandomNumberGenerator,
	bypass_frontal_armor: bool = false
) -> Dictionary:
	var atk_stat: float = float(attacker.get("mag", 10) if is_magic else attacker.get("atk", 10))
	if bool(attacker.get("atk_boosted", false)):
		atk_stat *= 1.25

	var def_stat: float = float(defender.get("def", 10))
	var armor_shredded: bool = bool(defender.get("armor_shredded", false))
	if armor_shredded:
		def_stat *= 0.6

	var ratio: float = DEFENSE_K / (DEFENSE_K + maxf(0.0, def_stat))
	var raw_dmg: float = atk_stat * maxf(0.1, power) * ratio

	var weaknesses: Dictionary = defender.get("weaknesses", {})
	var elem_mult: float = 1.0
	if not element.is_empty() and weaknesses.has(element):
		elem_mult = float(weaknesses[element])
	raw_dmg *= elem_mult

	var frontal_mitigation: float = float(defender.get("frontalArmorMitigation", 1.0))
	var frontal_blocked: bool = false
	if not bypass_frontal_armor and not armor_shredded and frontal_mitigation < 1.0:
		raw_dmg *= frontal_mitigation
		frontal_blocked = true

	var is_guarding: bool = bool(defender.get("is_guarding", false))
	if is_guarding:
		raw_dmg *= 0.5

	var is_crit: bool = false
	if rng != null:
		var variance: float = rng.randf_range(0.95, 1.05)
		raw_dmg *= variance
		if rng.randf() < CRIT_CHANCE:
			is_crit = true
			raw_dmg *= CRIT_MULTIPLIER

	var final_dmg: int = maxi(1, int(round(raw_dmg)))
	return {
		"damage": final_dmg,
		"is_weakness": elem_mult > 1.05,
		"is_crit": is_crit,
		"is_guarding": is_guarding,
		"frontal_blocked": frontal_blocked,
		"element_multiplier": elem_mult,
	}


static func calculate_heal(power: float, mag_stat: int, is_flat_item: bool = false) -> int:
	if is_flat_item:
		return maxi(1, int(round(power)))
	return maxi(1, int(round(power + float(mag_stat) * 0.65)))
