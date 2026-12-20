extends RefCounted
## PROPOSED v1. Stable IDs; opt-in roster data preserves legacy battles/tests.
const WEAPONS := {
	"iron_sword": {"name": "Kiếm sắt", "might": 0, "uses": 50},
	"silver_sword": {"name": "Kiếm bạc", "might": 2, "uses": 8},
	"hunter_bow": {"name": "Cung săn", "might": 0, "uses": 50},
	"war_bow": {"name": "Chiến cung", "might": 2, "uses": 8},
	"ash_staff": {"name": "Trượng tro", "might": 0, "uses": 50},
	"star_staff": {"name": "Trượng sao", "might": 2, "uses": 8},
	"pike": {"name":"Thương sắt", "might":0, "uses":50},
	"pike_rare": {"name":"Thái Dương", "might":3, "uses":8},
	"pearl": {"name":"Ngọc tím", "might":0, "uses":50},
	"pearl_rare": {"name":"Tâm Tinh", "might":3, "uses":8},
	"lance": {"name":"Kỵ thương", "might":0, "uses":50},
	"lance_rare": {"name":"Lam Kỵ", "might":3, "uses":8},
	"hammer": {"name":"Búa rèn", "might":0, "uses":50},
	"hammer_rare": {"name":"Địa Chấn", "might":3, "uses":8},
	"glaive": {"name":"Thương lá", "might":0, "uses":50},
	"glaive_rare": {"name":"Vũ Phong", "might":3, "uses":8},
	"daggers": {"name":"Song đao", "might":0, "uses":50},
	"daggers_rare": {"name":"Huyết Nha", "might":3, "uses":8},
	"frost": {"name":"Đũa băng", "might":0, "uses":50},
	"frost_rare": {"name":"Tuyết Tinh", "might":3, "uses":8},
	"flask": {"name":"Hỏa dược", "might":0, "uses":50},
	"flask_rare": {"name":"Lục Diệm", "might":3, "uses":8}
}
const SKILLS := {
	"crescent": {"name": "Nguyệt trảm", "might": 4, "accuracy": 0, "crit": 0},
	"aim": {"name": "Thiện xạ", "might": 1, "accuracy": 20, "crit": 0},
	"starlight": {"name": "Tinh quang", "might": 3, "accuracy": 5, "crit": 0},
	"pierce": {"name":"Xuyên Nhật", "might":3, "accuracy":12, "crit":4},
	"nebula": {"name":"Sao rơi", "might":4, "accuracy":10, "crit":0},
	"charge": {"name":"Xung phong", "might":5, "accuracy":0, "crit":0},
	"quake": {"name":"Chấn địa", "might":6, "accuracy":-8, "crit":0},
	"gust": {"name":"Phong dực", "might":3, "accuracy":10, "crit":5},
	"flurry": {"name":"Liên kích", "might":2, "accuracy":8, "crit":22},
	"blizzard": {"name":"Bão tuyết", "might":4, "accuracy":6, "crit":2},
	"ember": {"name":"Hỏa vũ", "might":3, "accuracy":15, "crit":5}
}
const PROFILES := {
	"ilyra": ["ash_staff","star_staff","starlight"],
	"maerin": ["iron_sword","silver_sword","crescent"],
	"taro": ["iron_sword","silver_sword","crescent"],
	"mira": ["ash_staff","star_staff","starlight"],
	"archer": ["hunter_bow", "war_bow", "aim"],
	"aren": ["iron_sword", "silver_sword", "crescent"],
	"lia": ["hunter_bow", "war_bow", "aim"],
	"neri": ["ash_staff", "star_staff", "starlight"],
	"bay_maerin": ["pike","pike_rare","pierce"],
	"bay_ilyra": ["pearl","pearl_rare","nebula"],
	"bay_rian": ["lance","lance_rare","charge"],
	"bay_borin": ["hammer","hammer_rare","quake"],
	"bay_lyra": ["glaive","glaive_rare","gust"],
	"bay_kiet": ["daggers","daggers_rare","flurry"],
	"bay_ysa": ["frost","frost_rare","blizzard"],
	"bay_sol": ["flask","flask_rare","ember"]
}
const PASSIVES := {
	"aren": {"name": "Kiên định", "description": "HP còn ≤50%: Thủ +2"},
	"lia": {"name": "Mắt ưng", "description": "Tỷ lệ trúng +10"},
	"neri": {"name": "Dược thuật", "description": "Thuốc hồi thêm 4 HP"}
}
const LOOT := {
	"sera": {"gold": 80, "salves": 1},
	"vark": {"gold": 150, "salves": 1},
	"sentinel": {"gold": 25, "salves": 0},
	"guard": {"gold": 30, "salves": 1},
	"archer": {"gold": 40, "salves": 0},
	"boss": {"gold": 100, "salves": 0}
}
const LEVEL_CAP := 20
const XP_STEP := 100
const HEAL := 10

static func initialize(unit: Dictionary) -> void:
	var profile: Array = PROFILES.get(unit.get("loadout", unit.get("id", "")), [])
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

static func passive_active(unit: Dictionary) -> bool:
	var p: Dictionary = unit.get("progression", {})
	return int(p.get("level", 0)) >= 2 and PASSIVES.has(unit.get("id", "")) and int(unit.get("hp", 0)) > 0

static func combat_projection(unit: Dictionary, id: String) -> Dictionary:
	var copy := unit.duplicate(true)
	# Boss desperation is visible in both the forecast and the exchange.
	if unit.get("boss",false) and int(unit.hp) * 2 <= int(unit.max_hp):
		copy.power += 3
	# Evaluate passive at exchange start, identically for preview and resolve.
	if passive_active(unit):
		match unit.id:
			"aren":
				if int(unit.hp) * 2 <= int(unit.get("max_hp", unit.hp)):
					copy["def"] = int(copy.get("def", 0)) + 2
			"lia":
				copy["accuracy"] = int(copy.get("accuracy", 0)) + 10
	if can_skill(unit, id):
		var s: Dictionary = skill_stats(unit,id)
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
	unit.hp = mini(int(unit.max_hp), int(unit.hp) + heal_amount(unit))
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

static func heal_amount(unit: Dictionary) -> int:
	return HEAL + (4 if passive_active(unit) and unit.get("id") == "neri" else 0)

static func grant_loot(killer: Dictionary, defeated: Dictionary) -> Dictionary:
	var p: Dictionary = killer.get("progression", {})
	if p.is_empty() or killer.get("side") != "player" or int(killer.hp) <= 0:
		return {}
	if defeated.get("side") != "enemy" or int(defeated.hp) > 0:
		return {}
	# Map adapter explicitly enables these drops; generic battles opt out.
	var loot_id: String = defeated.get("loot_id", "")
	if not LOOT.has(loot_id):
		return {}
	var reward: Dictionary = LOOT[loot_id].duplicate(true)
	p.salves += int(reward.salves)
	return reward

static func battle_passive(unit: Dictionary) -> String:
	if not passive_active(unit):
		return ""
	if unit.id == "aren" and int(unit.hp) * 2 <= int(unit.get("max_hp", unit.hp)):
		return "aren"
	if unit.id == "lia":
		return "lia"
	return ""

# PROPOSED, one shared seal for the rescue in chapter one.
const CLASSES := {
	"taro": ["Thiết Vệ", 2, 4, 7],
	"mira": ["Nguyệt Sư", 5, 1, 4],
	"aren": ["Tinh Kiếm Sĩ", 3, 2, 5],
	"lia": ["Ưng Kỵ", 3, 1, 4],
	"neri": ["Tinh Sứ", 4, 1, 6],
	"archer": ["Du Kích", 4, 1, 4]
}

static func promote(u: Dictionary) -> bool:
	var p: Dictionary = u.get("progression", {})
	if p.get("level", 0) < 2 or p.has("job") or not CLASSES.has(u.id):
		return false
	var job: Array = CLASSES[u.id]
	p.job = job[0]
	u.power += job[1]
	u.def += job[2]
	u.max_hp += job[3]
	u.hp += job[3]
	p.charges += 1
	return true

static func skill_stats(unit: Dictionary, id: String) -> Dictionary:
	var s: Dictionary = SKILLS[id].duplicate()
	if unit.get("progression",{}).has("job"):
		s.name += " II"
		s.might += 2
		s.accuracy += 10
	return s
