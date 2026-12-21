extends RefCounted
const SIZE := Vector2i(40,30)
const PATH := "res://coastal.json"
static var cached: Dictionary = {}
static func read() -> Dictionary:
	if cached.is_empty():
		cached = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		cached.terrain.fords=cached.terrain.fords.map(func(row): return int(row))
	return cached
static func cell(a: Array) -> Vector2i:
	return Vector2i(a[0],a[1])
# Ranges are inclusive cell footprints on the painted 40 x 30 board.
static func terrain() -> Dictionary:
	var world := {}
	var layout: Dictionary = read().terrain
	for y in SIZE.y:
		for x in SIZE.x:
			var sea: bool = x < int(layout.shore[y])
			var river: bool = x == int(layout.stream[y]) and not y in [14,15] and not y in layout.fords
			world[Vector2i(x,y)] = 0 if sea or river else 1
	for key in ["woods","blocked"]:
		for footprint in layout[key]:
			for y in range(int(footprint[1]),int(footprint[3])+1):
				for x in range(int(footprint[0]),int(footprint[2])+1):
					var c := Vector2i(x,y)
					if world[c] > 0:
						world[c] = 0 if key == "blocked" else 2
	return world
static func units(rows: Array, side: String) -> Dictionary:
	var out := {}
	for r in rows:
		var u := {"id":r[0],"name":r[1],"class":r[2],"side":side,"cell":Vector2i(r[3],r[4]),"hp":r[5],"max_hp":r[5],"move":r[6],"power":r[7],"def":r[8],"res":2,"min_range":r[9],"max_range":r[10],"uses":50,"accuracy":97 if side=="player" else 76,"skill":6,"speed":4,"luck":4,"crit":0,"magic":r[2]=="Pháp sư"}
		u.magic = u.id in read().magic
		u.flying = u.id in read().flying
		u.boss = u.id in boss_ids()
		u.mounted = u.id in read().pursuit.mounted
		u.quarry = read().pursuit.targets.get(u.id,"")
		if u.boss: u.res = 5 if u.id != "golem" else 1
		if u.id == "kiet":
			u.crit = 11
			u.speed = 10
		if side=="player":
			u.loadout = "bay_"+u.id if Progression.PROFILES.has("bay_"+u.id) else u.id
			Progression.initialize(u)
			var p: Dictionary = u.progression
			p.weapons[Progression.PROFILES[u.loadout][1]]=3
			if u.id == "sol": p.salves=3
			p.tonic=0
			p.manual=0
		else:
			u["loot_id"]="boss" if u.boss else "sentinel"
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
	return read().pursuers.map(func(r): return r[0])

static func reserves() -> Dictionary:
	return units(read().reserve,"player")

static func boss_ids() -> Array:
	return [read().pursuit.commander]+read().village_bosses.map(func(r): return r[0])

static func wave(rescue: bool) -> Dictionary:
	return pursuers() if rescue else units(read().village_bosses,"enemy")

# [name, left, top, right, bottom, defense, evasion, stage]
static func region(at:Vector2i) -> Array:
	var data:=read()
	var x:=at.x
	var y:=at.y
	if y in [14,15] and x in [30,31,32,33]: return data.regions[0]
	if y in data.terrain.fords and x==int(data.terrain.stream[y]):
		return ["Bãi cạn",x,y,x,y,0,0,1]
	for i in range(1,7):
		var row:Array=data.regions[i]
		if x>=row[1] and x<=row[3] and y>=row[2] and y<=row[4]: return row
	for rect in data.terrain.woods:
		if x>=rect[0] and x<=rect[2] and y>=rect[1] and y<=rect[3]: return data.regions[7]
	return data.regions[8]
