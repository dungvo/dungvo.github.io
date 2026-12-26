extends "res://turn_controller.gd"
## Coastal opening adapter. Shared movement, combat, progression and animation locks.
const DATA = preload("res://coastal_data.gd")
var branch := "unseen"
var rescued := false
var faction := ""
var approach_cache:={}
var guests_moved:={}
const SUPPLIES=["salves","tonic","manual"]

func failed_rescue() -> bool:
	return branch=="rescue" and not rescued and _units.maerin.hp<=0 and _units.ilyra.hp<=0

# Read-only reference for the rendering pass. Use unit_snapshot for AI and events.
func display_unit(id:String) -> Dictionary:
	return _units.get(id,{})

func battle_stats(unit:Dictionary,skill_id:String) -> Dictionary:
	var u:=super.battle_stats(unit,skill_id)
	var zone:=DATA.region(unit.cell)
	u.terrain_guard=int(zone[5])
	u.terrain_avoid=int(zone[6])
	return u

func trade_partners(id:String) -> Array:
	var result:=[]
	if phase!=PLAYER or not _can_act(id): return result
	for other in _units.values():
		if other.id!=id and other.hp>0 and other.side==PLAYER and _distance(other.cell,_units[id].cell)==1:
			result.append(other.id)
	return result

func transfer(id:String,other:String,key:String,give:bool) -> bool:
	if not key in SUPPLIES or not other in trade_partners(id): return false
	var src:Dictionary=_units[id if give else other].progression
	var dst:Dictionary=_units[other if give else id].progression
	if int(src.get(key,0))<=0: return false
	if not wait_unit(id): return false
	src[key]-=1
	dst[key]=int(dst.get(key,0))+1
	return true

func projected(id:String,target_id:String,weapon:String,tech:String) -> Dictionary:
	if not _can_act(id) or phase!=PLAYER or not _units.has(target_id) or _units[target_id].side!=ENEMY: return {}
	var u:=unit_snapshot(id)
	if not Progress.equip(u,weapon) or (tech!="" and not Progress.can_skill(u,tech)): return {}
	var other:Dictionary=_units[target_id]
	return Combat.forecast(battle_stats(u,tech),battle_stats(other,""),_distance(u.cell,other.cell))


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
	_result = Gate.resolve(false, finished, alive, not alive, failed_rescue())

func end_phase(expected_side: String) -> bool:
	if not super.end_phase(expected_side):
		return false
	faction=""
	guests_moved.clear()
	approach_cache.clear()
	if round_number == 5 and phase == PLAYER and branch == "unseen":
		branch = "offered"
		_spawn_runners()
		_place(DATA.pursuers())
	return true

func choose_rescue(accept: bool) -> bool:
	if branch != "offered" or phase != PLAYER or not _accepts_commands():
		return false
	branch = "rescue" if accept else "declined"
	if not accept:
		for id in DATA.pursuer_ids()+RUNNERS: _units.erase(id)
		_place(DATA.wave(false))
	_evaluate_mission(false)
	return true

const RUNNERS = ["maerin","ilyra"]
const GUEST = "fugitive"

func _place(group: Dictionary):
	for id in group:
		var u:Dictionary=group[id]
		u.cell=free_cell(u.cell,id)
		u.state=UnitState.SPENT if u.side==GUEST else UnitState.READY
		_units[id]=u

func _spawn_runners():
	var group:=DATA.fugitives()
	for u in group.values(): u.side=GUEST
	_place(group)

func forecast(id: String, target_id: String, skill_id: String = "") -> Dictionary:
	var victim:Dictionary=_units.get(target_id,{})
	if victim.get("side")==GUEST and _units.get(id,{}).get("side")!=ENEMY: return {}
	return super.forecast(id,target_id,skill_id)

func living_runners() -> Array:
	var alive:=[]
	for key in RUNNERS:
		if _units.get(key,{}).get("hp",0)>0: alive.append(key)
	return alive

func can_rescue(id: String) -> bool:
	if branch!="rescue" or rescued or phase!=PLAYER or not _can_act(id): return false
	for key in RUNNERS:
		if _units[key].hp>0 and _distance(_units[id].cell,_units[key].cell)<=1: return true
	return false

func rescue(id: String) -> bool:
	if not can_rescue(id): return false
	for key in RUNNERS:
		if _units[key].hp<=0: continue
		_units[key].side=PLAYER
		_units[key].state=UnitState.SPENT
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
	seals += int(home.get("seals",0))
	visited[home.id] = round_number
	Progress.award(u, 15)
	wait_unit(id)
	return home

func can_ascend(id:String) -> bool:
	if phase!=PLAYER or branch=="offered" or seals<1 or not _can_act(id): return false
	return Progress.promote(unit_snapshot(id))

func promote(id:String) -> bool:
	if not can_ascend(id) or not super.promote(id): return false
	return wait_unit(id)

func ids() -> Array:
	return _units.keys()

# The fork is an in-memory return point. Never write an unresolved choice to disk.
func save_snapshot(at_fork:bool=false) -> Dictionary:
	if (phase != PLAYER and not can_advance()) or _animation_id != 0 or _moving_unit != "" or (branch == "offered" and not at_fork):
		return {}
	return {"version":1,"seals":seals,"units":_units.duplicate(true),"round":round_number,"gold":_gold,"visited":visited.duplicate(),"branch":branch,"rescued":rescued,"rng":_rng.state,"unlocked_map2":can_advance()}

func restore_snapshot(s: Dictionary, at_fork:bool=false) -> bool:
	var branches:=["unseen","rescue","declined"]
	if at_fork and s.get("round")==5: branches.append("offered")
	if s.get("version") != 1 or not s.has("units") or not s.units.has("aren") or not s.get("branch") in branches:
		return false
	_units = s.units.duplicate(true)
	round_number = int(s.round)
	_gold = int(s.gold)
	visited = s.visited.duplicate()
	# A pre-seal save may already have consumed the once-only elder visit.
	seals = clampi(int(s.get("seals",1 if visited.has("elder") else 0)),0,1)
	branch = s.branch
	rescued = s.rescued
	# Previous Web saves drew two fixed markers without actual neutral units.
	if branch=="rescue":
		for hunter in ["hunter01","hunter02"]:
			if _units.has(hunter): _units[hunter].quarry="maerin" if hunter=="hunter01" else "ilyra"
	if branch=="rescue" and not rescued and not _units.has("maerin"):
		_spawn_runners()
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

func pinned() -> bool:
	if branch!="rescue" or rescued: return false
	for u in _units.values():
		if u.hp<=0 or u.get("quarry","")=="": continue
		for who in RUNNERS:
			if _units[who].hp>0 and _distance(u.cell,_units[who].cell)<=1: return true
	return false

# Separate allied activations before the two hostile groups. The wounded
# traveller flees first. Her escort holds the rear when a rider gets close.
func ally_step(key:String) -> Array:
	if phase!=ENEMY or faction!="ally" or branch!="rescue" or rescued or not _accepts_commands(): return []
	if not key in RUNNERS or guests_moved.has(key) or _units[key].hp<=0: return []
	guests_moved[key]=true
	var u:Dictionary=_units[key]
	var escort:bool=key=="maerin" and _units.ilyra.hp>0
	var runner:=unit_snapshot(key)
	runner.move=DATA.read().pursuit.pace
	var options:=_travel_map(runner)
	var best:Vector2i=u.cell
	var score:=99999
	var refuge:=DATA.cell(DATA.read().pursuit.shelter[RUNNERS.find(key)])
	for c in options.stops:
		var risk:=0
		for e in _units.values():
			if e.side==ENEMY and e.hp>0:
				var gap:=_distance(c,e.cell)
				if gap>=e.min_range and gap<=e.max_range: risk+=1
		var cost:=_distance(c,refuge)*5+risk*18
		if escort:
			var back:Vector2i=_units.ilyra.cell+Vector2i(1,-1)
			cost=_distance(c,back)*10+risk*3
		if cost<score:
			score=cost
			best=c
	if best==u.cell: return []
	var path:=Grid.path(options,u.cell,best)
	u.cell=best
	return path

func enemy_group(id:String) -> String:
	return "army" if _units[id].get("quarry","")!="" else "beasts"

func enemy_target(id: String) -> String:
	var u:=unit_snapshot(id)
	if u.get("side")!=ENEMY or u.hp<=0: return ""
	if u.get("quarry","")!="":
		# Distance to Aren never diverts a pursuer from a living quarry.
		for key in [u.quarry,"maerin","ilyra"]:
			if _units.get(key,{}).get("hp",0)>0: return key
	var best:=""
	var distance:=999
	for v in _units.values():
		if (v.side==PLAYER or v.side==GUEST) and v.hp>0 and _distance(u.cell,v.cell)<distance:
			distance=_distance(u.cell,v.cell)
			best=v.id
	return best

func enemy_destination(id: String, target_id: String) -> Vector2i:
	var u:Dictionary=_units[id]
	var v:Dictionary=_units[target_id]
	var dest:Vector2i=u.cell
	var stops:Dictionary=movement(id).get("stops",{})
	var aim:Vector2i=v.cell
	var flank:Array=DATA.read().pursuit.flanks.get(id,[])
	if flank.size()>0 and u.cell.x>int(flank[0]) and aim.x<int(flank[0]):
		aim=DATA.cell(flank)
	var reach:int=0 if aim!=v.cell else u.min_range
	var scores:={}
	# The terrain does not change during a phase. Share one distance field
	# per destination across the squad, while legal stops include live blockers.
	if u.get("quarry","")!="":
		if not approach_cache.has(aim):
			approach_cache[aim]=Grid.movement(_size,aim,80,_terrain,{},{}).costs
		scores=approach_cache[aim]
	var best:=99999
	for c in stops:
		var distance:=_distance(c,aim)
		var score:=absi(int(scores.get(c,distance))-reach)*100+int(stops[c])
		if reach>0 and distance>=u.min_range and distance<=u.max_range:
			score=-1000-distance*10+int(stops[c])
		if score<best:
			dest=c
			best=score
	return dest

# A rider may strike a blocking guard, but never abandons a chase for a
# closer hero when there is a clear route forward.
func strike_target(id:String,quarry:String) -> String:
	var direct:=forecast(id,quarry)
	if not direct.is_empty() and direct.attack.legal: return quarry
	var u:Dictionary=_units[id]
	if u.get("quarry","")=="": return ""
	var goal:Vector2i=_units[quarry].cell
	for v in _units.values():
		if v.hp<=0 or v.side==ENEMY: continue
		if _distance(v.cell,goal)>=_distance(u.cell,goal) and v.side!=GUEST: continue
		var f:=forecast(id,v.id)
		if not f.is_empty() and f.attack.legal: return v.id
	return ""
