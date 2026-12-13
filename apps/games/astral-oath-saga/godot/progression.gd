extends RefCounted
## PROPOSED v1. Stable IDs; opt-in roster data preserves legacy battles/tests.
const WEAPONS := {
	"iron_sword": {"name": "Kiếm sắt", "might": 0, "uses": 50},
	"silver_sword": {"name": "Kiếm bạc", "might": 2, "uses": 8},
	"hunter_bow": {"name": "Cung săn", "might": 0, "uses": 50},
	"war_bow": {"name": "Chiến cung", "might": 2, "uses": 8},
	"ash_staff": {"name": "Trượng tro", "might": 0, "uses": 50},
	"star_staff": {"name": "Trượng sao", "might": 2, "uses": 8}
}
const SKILLS := {
	"crescent": {"name": "Nguyệt trảm", "might": 4, "accuracy": 0, "crit": 0},
	"aim": {"name": "Thiện xạ", "might": 1, "accuracy": 20, "crit": 0},
	"starlight": {"name": "Tinh quang", "might": 3, "accuracy": 5, "crit": 0}
}
const PROFILES := {
	"aren": ["iron_sword", "silver_sword", "crescent"],
	"lia": ["hunter_bow", "war_bow", "aim"],
	"neri": ["ash_staff", "star_staff", "starlight"]
}
const LEVEL_CAP := 20
const XP_STEP := 100
const HEAL := 10

static func initialize(unit: Dictionary) -> void:
	var profile: Array = PROFILES.get(unit.get("id", ""), [])
	if profile.is_empty() or unit.get("side") != "player":
		return
	var inventory: Dictionary = {}
	for id in profile.slice(0, 2):
		inventory[id] = int(WEAPONS[id].uses)
	unit["progression"] = {"version": 1, "level": 1, "xp": 0,
		"weapons": inventory, "equipped": profile[0], "salves": 1,
		"skill": profile[2], "charges": 2}
	equip(unit, profile[0])

static func equip(unit: Dictionary, id: String) -> bool:
	var p: Dictionary = unit.get("progression", {})
	if p.is_empty() or not WEAPONS.has(id) or int(p.weapons.get(id, 0)) <= 0:
		return false
	p.equipped = id
	unit.uses = p.weapons[id]
	unit["might"] = WEAPONS[id].might
	return true

static func sync_uses(unit: Dictionary) -> void:
	var p: Dictionary = unit.get("progression", {})
	if not p.is_empty():
		p.weapons[p.equipped] = int(unit.uses)

static func can_skill(unit: Dictionary, id: String) -> bool:
	var p: Dictionary = unit.get("progression", {})
	return not p.is_empty() and SKILLS.has(id) and p.skill == id and int(p.charges) > 0

static func combat_projection(unit: Dictionary, id: String) -> Dictionary:
	var copy := unit.duplicate(true)
	if can_skill(unit, id):
		var s: Dictionary = SKILLS[id]
		copy["might"] = int(copy.get("might", 0)) + int(s.might)
		copy["accuracy"] = int(copy.get("accuracy", 0)) + int(s.accuracy)
		copy["crit"] = int(copy.get("crit", 0)) + int(s.crit)
	return copy

static func spend_skill(unit: Dictionary, id: String) -> void:
	if can_skill(unit, id):
		unit.progression.charges -= 1

static func use_salve(unit: Dictionary) -> bool:
	var p: Dictionary = unit.get("progression", {})
	if p.is_empty() or int(p.salves) <= 0 or int(unit.hp) <= 0 or int(unit.hp) >= int(unit.get("max_hp", unit.hp)):
		return false
	p.salves -= 1
	unit.hp = mini(int(unit.max_hp), int(unit.hp) + HEAL)
	return true

static func award(unit: Dictionary, amount: int) -> Dictionary:
	var p: Dictionary = unit.get("progression", {})
	if p.is_empty() or int(unit.hp) <= 0 or int(p.level) >= LEVEL_CAP or amount <= 0:
		return {}
	var before := int(p.level)
	p.xp += amount
	while int(p.xp) >= XP_STEP and int(p.level) < LEVEL_CAP:
		p.xp -= XP_STEP
		p.level += 1
		unit["max_hp"] = int(unit.get("max_hp", unit.hp)) + 2
		unit.hp = mini(int(unit.max_hp), int(unit.hp) + 2)
		unit["power"] = int(unit.get("power", 0)) + 1
		if int(p.level) % 2 == 0:
			unit["def"] = int(unit.get("def", 0)) + 1
	if int(p.level) == LEVEL_CAP:
		p.xp = 0
	return {"xp_gained": amount, "level_before": before, "level_after": int(p.level)}

static func event_xp(event: Dictionary) -> int:
	if not bool(event.hit):
		return 10
	return 20 + (45 if int(event.target_hp) == 0 else 0)
