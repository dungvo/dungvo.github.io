extends RefCounted
## PROPOSED: pure between-map shop. Caller commits returned state once.
const Progress = preload("res://progression.gd")
const SALVE_PRICE := 25
const SALVE_CAP := 5
const REPAIR_PRICE := 3

static func quote(unit: Dictionary, gold: int, action: String, item: String) -> Dictionary:
	var p: Dictionary = unit.get("progression", {})
	if gold < 0 or p.is_empty() or unit.get("side") != "player" or int(unit.get("hp", 0)) <= 0:
		return {}
	var cost := 0
	var quantity := 0
	if action == "buy" and item == "salve":
		if int(p.salves) < 0 or int(p.salves) >= SALVE_CAP:
			return {}
		cost = SALVE_PRICE
		quantity = 1
	elif action == "repair" and Progress.WEAPONS.has(item) and p.weapons.has(item):
		var current := int(p.weapons[item])
		var maximum := int(Progress.WEAPONS[item].uses)
		if current < 0 or current >= maximum:
			return {}
		quantity = maximum - current
		cost = quantity * REPAIR_PRICE
	else:
		return {}
	return {"action": action, "item": item, "cost": cost, "quantity": quantity, "affordable": gold >= cost}

static func transact(unit: Dictionary, gold: int, action: String, item: String) -> Dictionary:
	var q := quote(unit, gold, action, item)
	if q.is_empty() or not q.affordable:
		return {}
	var next := unit.duplicate(true)
	if action == "buy":
		next.progression.salves += 1
	else:
		next.progression.weapons[item] += int(q.quantity)
		if next.progression.equipped == item:
			next.uses = next.progression.weapons[item]
	return {"unit": next, "gold": gold - int(q.cost), "receipt": q}
