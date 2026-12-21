extends RefCounted
## PROPOSED: pure forecast and exchange; caller owns RNG and commits result.
static func strike_preview(a: Dictionary, b: Dictionary, distance: int) -> Dictionary:
	var legal: bool = int(a.get("hp", 0)) > 0 and int(b.get("hp", 0)) > 0 and int(a.get("uses", 0)) > 0 and distance >= maxi(1, int(a.get("min_range", 1))) and distance <= int(a.get("max_range", 1))
	if not legal:
		return {"legal": false, "damage": 0, "hit": 0, "crit": 0}
	var defense_key: String = "res" if bool(a.get("magic", false)) else "def"
	var damage: int = maxi(0, int(a.get("power", 0)) + int(a.get("might", 0)) - int(b.get(defense_key, 0)) - int(b.get("terrain_guard", 0)))
	if b.has("ward"):
		damage = mini(damage,maxi(0,int(b.hp)-int(b.ward)))
	var hit: int = clampi(int(a.get("accuracy", 0)) + 2 * int(a.get("skill", 0)) - 2 * int(b.get("speed", 0)) - int(b.get("terrain_avoid", 0)), 0, 100)
	var crit: int = clampi(int(a.get("crit", 0)) + int(a.get("skill", 0)) / 2 - int(b.get("luck", 0)), 0, 100)
	return {"legal": true, "damage": damage, "hit": hit, "crit": crit}

static func forecast(a: Dictionary, b: Dictionary, distance: int) -> Dictionary:
	var first: Dictionary = strike_preview(a, b, distance)
	var counter: Dictionary = strike_preview(b, a, distance) if first.legal else {"legal": false, "damage": 0, "hit": 0, "crit": 0}
	return {"attack": first, "counter": counter}

static func _strike(a: Dictionary, b: Dictionary, distance: int, rng: RandomNumberGenerator) -> Dictionary:
	var preview: Dictionary = strike_preview(a, b, distance)
	if not preview.legal:
		return {}
	var hit: bool = rng.randi_range(0, 99) < int(preview.hit)
	var critical: bool = hit and rng.randi_range(0, 99) < int(preview.crit)
	var damage: int = int(preview.damage) * (3 if critical else 1) if hit else 0
	var actual: int = mini(maxi(0,int(b.hp)-int(b.get("ward",0))), damage)
	a["uses"] = int(a.uses) - 1
	b["hp"] = int(b.hp) - actual
	return {"hit": hit, "critical": critical, "damage": actual, "target_hp": b.hp, "uses_left": a.uses}

static func resolve(a: Dictionary, b: Dictionary, distance: int, rng: RandomNumberGenerator) -> Dictionary:
	var attacker: Dictionary = a.duplicate(true)
	var defender: Dictionary = b.duplicate(true)
	var events: Array[Dictionary] = []
	var first: Dictionary = _strike(attacker, defender, distance, rng)
	if not first.is_empty():
		first["side"] = "attacker"
		events.append(first)
		var second: Dictionary = _strike(defender, attacker, distance, rng)
		if not second.is_empty():
			second["side"] = "defender"
			events.append(second)
	return {"attacker": attacker, "defender": defender, "events": events}
