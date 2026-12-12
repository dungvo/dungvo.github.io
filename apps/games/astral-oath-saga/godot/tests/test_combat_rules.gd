extends SceneTree
const Rules = preload("res://combat_rules.gd")
var failures: int = 0
func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)
func _initialize() -> void:
	var a: Dictionary = {"hp": 20, "uses": 5, "power": 8, "might": 4, "accuracy": 100, "skill": 0, "crit": 0, "min_range": 1, "max_range": 1, "def": 3}
	var b: Dictionary = a.duplicate(true)
	b["def"] = 5
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var before: int = rng.state
	var p: Dictionary = Rules.forecast(a, b, 1)
	check(p.attack.damage == 7, "physical damage")
	check(p.counter.legal, "counter in range")
	check(rng.state == before, "forecast no RNG")
	var r: Dictionary = Rules.resolve(a, b, 1, rng)
	check(r.events.size() == 2, "two strikes")
	check(r.defender.hp == 13 and r.attacker.hp == 11, "HP resolution")
	check(a.hp == 20 and a.uses == 5, "input immutable")
	check(r.attacker.uses == 4 and r.defender.uses == 4, "durability")
	rng.seed = 42
	check(Rules.resolve(a, b, 1, rng) == r, "seed replay")
	b["hp"] = 1
	check(Rules.resolve(a, b, 1, rng).events.size() == 1, "no dead counter")
	b["hp"] = 20
	a["max_range"] = 2
	check(Rules.resolve(a, b, 2, rng).events.size() == 1, "no out of range counter")
	a["uses"] = 0
	before = rng.state
	check(Rules.resolve(a, b, 1, rng).events.is_empty() and rng.state == before, "broken weapon no exchange")
	a["uses"] = 5
	a["accuracy"] = 0
	r = Rules.resolve(a, b, 1, rng)
	check(not r.events[0].hit and r.attacker.uses == 4, "miss consumes use")
	a["accuracy"] = 100
	a["crit"] = 100
	check(Rules.resolve(a, b, 1, rng).events[0].damage == 20, "critical capped by HP")
	a["magic"] = true
	b["res"] = 2
	b["terrain_guard"] = 1
	check(Rules.forecast(a, b, 1).attack.damage == 9, "magic resistance and terrain")
	print("Combat checks: 14; failures: ", failures)
	quit(1 if failures else 0)
