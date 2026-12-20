extends "res://turn_controller.gd"
## Coastal opening adapter. Shared movement, combat, progression and animation locks.
const DATA = preload("res://coastal_data.gd")
var branch := "unseen"
var rescued := false

func _init(seed_value: int = 41):
	super(DATA.SIZE, DATA.terrain(), DATA.roster(), {"required_ids":["aren"]}, seed_value)

func _evaluate_mission(_deadline: bool) -> void:
	var alive: bool = _units.get("aren", {}).get("hp", 0) > 0
	var clear := true
	for u in _units.values():
		if u.side==ENEMY and u.hp>0:
			clear=false
			break
	var finished := clear and (branch=="declined" or (branch=="rescue" and rescued))
	_result = Gate.resolve(false, finished, alive, not alive, false)

func end_phase(expected_side: String) -> bool:
	if not super.end_phase(expected_side):
		return false
	if round_number == 5 and phase == PLAYER and branch == "unseen":
		branch = "offered"
	return true

func choose_rescue(accept: bool) -> bool:
	if branch != "offered" or phase != PLAYER or not _accepts_commands():
		return false
	branch = "rescue" if accept else "declined"
	var wave := DATA.wave(accept)
	for id in wave:
		var enemy: Dictionary = wave[id]
		enemy.cell = free_cell(enemy.cell,id)
		enemy.state = UnitState.READY
		_units[id] = enemy
	_evaluate_mission(false)
	return true

func can_rescue(id: String) -> bool:
	return branch == "rescue" and not rescued and _can_act(id) and phase == PLAYER and _distance(_units[id].cell, Vector2i(24,14)) <= 1

func rescue(id: String) -> bool:
	if not can_rescue(id):
		return false
	for key in DATA.fugitives():
		_units[key] = DATA.fugitives()[key]
		_units[key].cell = free_cell(_units[key].cell, key)
		_units[key].state = UnitState.SPENT
	rescued = true
	Progress.award(_units[id], 40)
	return wait_unit(id)

func available_visit(id: String) -> Dictionary:
	if not _can_act(id) or phase != PLAYER:
		return {}
	for home in DATA.read().houses:
		if not visited.has(home.id) and _distance(_units[id].cell, DATA.cell(home.cell)) <= (0 if home.type == "house" else 1):
			return home
	return {}

func visit(id: String) -> Dictionary:
	var home := available_visit(id)
	if home.is_empty():
		return {}
	var u: Dictionary = _units[id]
	var p: Dictionary = u.progression
	p.salves += int(home.get("salves", 0))
	for key in ["tonic","manual"]:
		p[key] = int(p.get(key,0)) + int(home.get(key,0))
	if home.get("weapon", false):
		var profile: Array = Progress.PROFILES[u.get("loadout",id)]
		p.weapons[profile[1]] = int(p.weapons.get(profile[1], 0)) + 8
	u.hp = mini(u.max_hp, u.hp + int(home.get("heal",0)))
	_gold += int(home.get("gold",0))
	visited[home.id] = round_number
	Progress.award(u, 15)
	wait_unit(id)
	return home

func ids() -> Array:
	return _units.keys()

func save_snapshot() -> Dictionary:
	if (phase != PLAYER and not can_advance()) or _animation_id != 0 or _moving_unit != "" or branch == "offered":
		return {}
	return {"version":1,"units":_units.duplicate(true),"round":round_number,"gold":_gold,"visited":visited.duplicate(),"branch":branch,"rescued":rescued,"rng":_rng.state,"unlocked_map2":can_advance()}

func restore_snapshot(s: Dictionary) -> bool:
	if s.get("version") != 1 or not s.has("units") or not s.units.has("aren") or not s.get("branch") in ["unseen","rescue","declined"]:
		return false
	_units = s.units.duplicate(true)
	round_number = int(s.round)
	_gold = int(s.gold)
	visited = s.visited.duplicate()
	branch = s.branch
	rescued = s.rescued
	_rng.state = s.rng
	_evaluate_mission(false)
	return true

func free_cell(origin: Vector2i, except: String) -> Vector2i:
	for radius in range(0,12):
		for dx in range(-radius,radius+1):
			for dy in range(-radius,radius+1):
				var c := origin + Vector2i(dx,dy)
				if _terrain.get(c,0)<=0:
					continue
				var occupied := false
				for id in _units:
					if id!=except and _units[id].hp>0 and _units[id].cell==c:
						occupied=true
				if not occupied:
					return c
	return origin

func recruit_id() -> String:
	for row in DATA.read().reserve:
		if _units.has(row[0]): return row[0]
	return ""

func enlist(id: String) -> bool:
	if phase!=PLAYER or not _accepts_commands() or _moving_unit!="" or branch=="offered" or recruit_id()!="":
		return false
	var roster := DATA.reserves()
	if not roster.has(id): return false
	var ally: Dictionary = roster[id]
	ally.cell = free_cell(ally.cell,id)
	ally.state = UnitState.READY
	_units[id] = ally
	return true

func use_supply(id: String, key: String) -> bool:
	if phase!=PLAYER or not _can_act(id) or key not in ["tonic","manual"]: return false
	var u: Dictionary = _units[id]
	var p: Dictionary = u.progression
	if p.get(key,0)<=0: return false
	if key=="tonic":
		if p.charges>=2: return false
		p.charges+=1
	else:
		if p.level>=Progress.LEVEL_CAP: return false
		Progress.award(u,40)
	p[key]-=1
	return wait_unit(id)

func movement(id: String) -> Dictionary:
	if not _units.get(id,{}).get("flying",false): return super.movement(id)
	if not _can_act(id) or _units[id].state != UnitState.READY: return {}
	return _travel_map(_units[id])

func _travel_map(unit: Dictionary) -> Dictionary:
	var allies := {}
	var enemies := {}
	for u in _units.values():
		if u.hp<=0: continue
		if u.side==unit.side: allies[u.cell]=true
		else: enemies[u.cell]=true
	var costs := _terrain
	if unit.get("flying",false):
		costs=_terrain.duplicate()
		for cell in costs:
			if costs[cell]>1: costs[cell]=1
	return Grid.movement(_size,unit.cell,unit.move,costs,allies,enemies)

# A preview must never run a dummy enemy phase, spend RNG or move a unit.
func threat(id: String) -> Dictionary:
	if phase!=PLAYER or not _accepts_commands() or branch=="offered": return {}
	var enemy:Dictionary=_units.get(id,{})
	if enemy.is_empty() or enemy.side!=ENEMY or enemy.hp<=0: return {}
	var danger:={}
	for origin in _travel_map(enemy).stops:
		for dx in range(-enemy.max_range,enemy.max_range+1):
			for dy in range(-enemy.max_range,enemy.max_range+1):
				var distance:=absi(dx)+absi(dy)
				var c:Vector2i=origin+Vector2i(dx,dy)
				if distance>=enemy.min_range and distance<=enemy.max_range and _terrain.get(c,0)>0:
					danger[c]=true
	return danger

func honors() -> Array:
	var alive:=true
	for u in _units.values():
		if u.side==PLAYER and u.hp<=0: alive=false
	var doors:=0
	for h in DATA.read().houses:
		if h.type=="house" and visited.get(h.id,false) and typeof(visited[h.id])==TYPE_INT and visited[h.id]<5:
			doors+=1
	return [doors>=2,alive,round_number<=10]
