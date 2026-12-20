extends RefCounted
const SIZE := Vector2i(40,30)
const PATH := "res://coastal.json"
static var cached: Dictionary = {}
static func read() -> Dictionary:
	if cached.is_empty(): cached = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	return cached
static func cell(a: Array) -> Vector2i:
	return Vector2i(a[0],a[1])
static func shore(y: int) -> int:
	return 4 + int(2.0 * sin(y * .21))
static func kind(c: Vector2i) -> String:
	if c.x < shore(c.y):
		return "sea"
	if c.x == shore(c.y):
		return "sand"
	if c.x == 33:
		return "bridge" if c.y in [8,9,15,16,23] else "river"
	if c.y in [14,15] or (c.y in [13,16] and c.x<20) or (c.x in [9,13,15,19,24,30] and c.y in range(9,21)):
		return "road"
	if c.x > 20 and (c.x * 7 + c.y * 11) % 13 < 4 or c.y < 7 or c.y > 24:
		return "forest"
	return "grass"
static func terrain() -> Dictionary:
	var t := {}
	for y in SIZE.y:
		for x in SIZE.x:
			var c := Vector2i(x,y)
			var k := kind(c)
			t[c] = 0 if k in ["sea","river"] else (2 if k == "forest" else 1)
	for h in read().houses:
		if h.type == "house":
			var c := cell(h.cell)
			for d in [Vector2i(-1,-2),Vector2i(0,-2),Vector2i(1,-2),Vector2i(-1,-1),Vector2i(0,-1),Vector2i(1,-1)]:
				t[c+d] = 0
			t[c] = 1
	t[Vector2i(5,15)] = 1
	return t
static func units(rows: Array, side: String) -> Dictionary:
	var out := {}
	for r in rows:
		var u := {"id":r[0],"name":r[1],"class":r[2],"side":side,"cell":Vector2i(r[3],r[4]),"hp":r[5],"max_hp":r[5],"move":r[6],"power":r[7],"def":r[8],"res":2,"min_range":r[9],"max_range":r[10],"uses":50,"accuracy":97 if side=="player" else 76,"skill":6,"speed":4,"luck":4,"crit":0,"magic":r[2]=="Pháp sư"}
		if side=="player":
			Progression.initialize(u)
			var p: Dictionary = u.progression
			p.weapons.erase(Progression.PROFILES[u.id][1])
		else:
			u["loot_id"]="guard"
		out[r[0]]=u
	return out
const Progression = preload("res://progression.gd")
static func roster() -> Dictionary:
	var d := units(read().heroes,"player")
	d.merge(units(read().monsters,"enemy"))
	return d
static func pursuers() -> Dictionary:
	return units(read().pursuers,"enemy")
static func fugitives() -> Dictionary:
	return units(read().fugitives,"player")
static func monster_ids() -> Array:
	return ["shade01","shade02","shade03"]
static func pursuer_ids() -> Array:
	return ["hunter01","hunter02"]
