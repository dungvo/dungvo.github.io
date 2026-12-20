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
	for id in DATA.monster_ids():
		clear = clear and int(_units.get(id, {}).get("hp", 0)) == 0
	var finished := clear and branch == "declined"
	if branch == "rescue":
		var safe := true
		for id in DATA.pursuer_ids():
			safe = safe and int(_units.get(id, {}).get("hp", 0)) == 0
		finished = clear and rescued and safe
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
	if accept:
		for id in DATA.pursuers():
			_units[id] = DATA.pursuers()[id]
			_units[id].cell = free_cell(_units[id].cell, id)
			_units[id].state = UnitState.READY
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
	if home.get("weapon", false):
		var profile: Array = Progress.PROFILES[id]
		p.weapons[profile[1]] = int(p.weapons.get(profile[1], 0)) + 8
	u.hp = mini(u.max_hp, u.hp + int(home.get("heal",0)))
	_gold += int(home.get("gold",0))
	visited[home.id] = true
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
