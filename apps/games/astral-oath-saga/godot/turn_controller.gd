class_name TurnController
extends RefCounted
## One instance per mission attempt. UI and enemy AI use the same command API.
const Grid = preload("res://tactical_grid.gd")
const Combat = preload("res://combat_rules.gd")
const Gate = preload("res://mission_gate.gd")
const Progress = preload("res://progression.gd")

const Arc = preload("res://campaign.gd")
var stage := 1
var visited := {}
var second_phase := false
var breach := false
var bell_rung := false

const PLAYER := "player"
const ENEMY := "enemy"
enum UnitState { READY, MOVED, SPENT, DEFEATED }

var phase := PLAYER
var round_number := 1
var _gold := 0
var _size: Vector2i
var _terrain: Dictionary
var _units: Dictionary
var _objectives: Dictionary
var _result: Dictionary
var _rng := RandomNumberGenerator.new()
var _moving_unit := ""
var _origin: Vector2i
var _animation_id := 0
var _next_id := 1

## Roster keys are nonempty stable IDs. Each unit has side, cell, move, and
## Combat Rules stats. Optional objectives: boss_id, required_ids, escort_id
## + exit_cell, last_round (inclusive, evaluated after the enemy phase).
func _init(size: Vector2i, terrain: Dictionary, roster: Dictionary, objectives: Dictionary, battle_seed: int):
	_size = size
	_terrain = terrain.duplicate(true)
	_units = roster.duplicate(true)
	_objectives = objectives.duplicate(true)
	stage = int(objectives.get("stage",1))
	seals = int(objectives.get("seals",0))
	_gold = int(objectives.get("gold",0))
	_rng.seed = battle_seed
	for unit in _units.values():
		unit.state = UnitState.READY if unit.hp > 0 else UnitState.DEFEATED
	_evaluate_mission(false)

func unit_snapshot(id: String) -> Dictionary:
	return _units.get(id, {}).duplicate(true)

func gold() -> int:
	return _gold

func mission_result() -> Dictionary:
	return _result.duplicate(true)

func can_advance() -> bool:
	return _animation_id == 0 and Gate.can_advance(_result)

func _accepts_commands() -> bool:
	return _animation_id == 0 and _result.mission_result == "pending"

func _can_act(id: String) -> bool:
	if not _accepts_commands() or not _units.has(id):
		return false
	var unit: Dictionary = _units[id]
	return unit.side == phase and unit.state in [UnitState.READY, UnitState.MOVED] and (_moving_unit == "" or _moving_unit == id)

func movement(id: String) -> Dictionary:
	if not _can_act(id) or _units[id].state != UnitState.READY:
		return {}
	var allies := {}
	var enemies := {}
	for other in _units.values():
		if other.state == UnitState.DEFEATED:
			continue
		if other.side == phase:
			allies[other.cell] = true
		else:
			enemies[other.cell] = true
	var unit: Dictionary = _units[id]
	return Grid.movement(_size, unit.cell, unit.move, _terrain, allies, enemies)

## A valid move reserves this unit until wait, attack, or cancel. Bind the
## returned ID to this instance's animation completion (also for skipped FX).
func move_unit(id: String, destination: Vector2i) -> Dictionary:
	var options := movement(id)
	if not options.get("stops", {}).has(destination):
		return {}
	var unit: Dictionary = _units[id]
	_origin = unit.cell
	_moving_unit = id
	unit.cell = destination
	unit.state = UnitState.MOVED
	return {"path": Grid.path(options, _origin, destination), "animation_id": _lock_animation()}

## Cancellation snaps back to the origin. Provisional cells never score objectives.
func cancel_move(id: String) -> bool:
	if not _can_act(id) or _moving_unit != id:
		return false
	_units[id].cell = _origin
	_units[id].state = UnitState.READY
	_moving_unit = ""
	return true

# Map variants may apply cover. Preview and resolution share this exact hook.
func battle_stats(unit: Dictionary, skill_id: String) -> Dictionary:
	return Progress.combat_projection(unit,skill_id)

func forecast(id: String, target_id: String, skill_id: String = "") -> Dictionary:
	if not _can_act(id) or not _units.has(target_id):
		return {}
	var actor: Dictionary = _units[id]
	var target: Dictionary = _units[target_id]
	if target.get("hidden",false) or actor.get("hidden",false):
		return {}
	if target.side == actor.side or (skill_id != "" and not Progress.can_skill(actor, skill_id)):
		return {}
	return Combat.forecast(battle_stats(actor, skill_id), battle_stats(target, ""), _distance(actor.cell, target.cell))

func attack(id: String, target_id: String, skill_id: String = "") -> Dictionary:
	var preview := forecast(id, target_id, skill_id)
	if preview.is_empty() or not preview.attack.legal:
		return {}
	var actor: Dictionary = _units[id]
	var target: Dictionary = _units[target_id]
	var passive_a := Progress.battle_passive(actor)
	var passive_b := Progress.battle_passive(target)
	var weapon_a: String = actor.get("progression", {}).get("equipped", "")
	var weapon_b: String = target.get("progression", {}).get("equipped", "")
	var exchange := Combat.resolve(battle_stats(actor, skill_id), battle_stats(target, ""), _distance(actor.cell, target.cell), _rng)
	# Only committed fields return from temporary skill projection.
	actor.hp = exchange.attacker.hp
	actor.uses = exchange.attacker.uses
	target.hp = exchange.defender.hp
	target.uses = exchange.defender.uses
	if stage==5 and not second_phase and _units.doan.hp<=18:
		var commander: Dictionary = _units.doan
		commander.erase("ward")
		commander.min_range=2
		commander.max_range=2
		commander.power+=2
		second_phase=true
	Progress.sync_uses(actor)
	Progress.sync_uses(target)
	Progress.spend_skill(actor, skill_id)
	var gains: Array[Dictionary] = []
	var rewards: Array[Dictionary] = []
	for event in exchange.events:
		# Presentation reads committed skill identity, never UI selection.
		event["skill_id"] = skill_id if event.side == "attacker" else ""
		event["actor_passive"] = passive_a if event.side == "attacker" else passive_b
		event["target_passive"] = passive_b if event.side == "attacker" else passive_a
		event["weapon_id"] = weapon_a if event.side == "attacker" else weapon_b
		var source_id := id if event.side == "attacker" else target_id
		var bonus := 0
		if bool(event.hit) and int(event.target_hp) == 0:
			var defeated_id := target_id if event.side == "attacker" else id
			var defeated: Dictionary = _units[defeated_id]
			var reward := Progress.grant_loot(_units[source_id], defeated)
			if not reward.is_empty():
				# Clear entitlement immediately; repeated callbacks cannot regrant.
				defeated.erase("loot_id")
				_gold += int(reward.gold)
				if defeated_id in _objectives.get("chiefs", []):
					bonus = 50
					seals += 1
					reward["seal"] = true
				reward["id"] = source_id
				rewards.append(reward)
		var gain := Progress.award(_units[source_id], Progress.event_xp(event) + bonus)
		if not gain.is_empty():
			gain["id"] = source_id
			gains.append(gain)
	_units[id].state = UnitState.SPENT if exchange.attacker.hp > 0 else UnitState.DEFEATED
	if exchange.defender.hp <= 0:
		_units[target_id].state = UnitState.DEFEATED
	_moving_unit = ""
	return {"events": exchange.events, "progression_events": gains, "loot_events": rewards, "animation_id": _lock_animation()}

func equip_item(id: String, item_id: String) -> bool:
	if not _can_act(id):
		return false
	return Progress.equip(_units[id], item_id)

func use_item(id: String, item_id: String) -> bool:
	if item_id != "salve" or not _can_act(id) or not Progress.use_salve(_units[id]):
		return false
	# A consumable commits provisional movement and spends the turn.
	return wait_unit(id)

func wait_unit(id: String) -> bool:
	if not _can_act(id):
		return false
	if stage==5 and second_phase and id=="neri" and _units[id].cell==Arc.BELL:
		bell_rung=true
	_units[id].state = UnitState.SPENT
	_moving_unit = ""
	_evaluate_mission(false)
	return true

func _lock_animation() -> int:
	_animation_id = _next_id
	_next_id += 1
	return _animation_id

func finish_animation(id: int) -> bool:
	if id == 0 or id != _animation_id:
		return false
	_animation_id = 0
	if _moving_unit == "":
		_evaluate_mission(false)
	return true

func end_phase(expected_side: String) -> bool:
	if not _accepts_commands() or phase != expected_side or _moving_unit != "":
		return false
	var last_round := int(_objectives.get("last_round", 0))
	if phase==ENEMY and stage==3:
		for u in _units.values():
			if u.side==ENEMY and u.hp>0 and u.cell==Arc.KEEP:
				breach=true
		if breach:
			_evaluate_mission(true)
			return true
	if phase == ENEMY and last_round > 0 and round_number >= last_round:
		_evaluate_mission(true)
		return true
	if phase == ENEMY:
		round_number += 1
	phase = ENEMY if phase == PLAYER else PLAYER
	if stage==2 and round_number>=2:
		for unit in _units.values():
			unit.erase("hidden")
	for unit in _units.values():
		if unit.side == phase and unit.state != UnitState.DEFEATED:
			unit.state = UnitState.READY
	return true

func _evaluate_mission(deadline: bool) -> void:
	var team_wiped := true
	for unit in _units.values():
		if unit.side == PLAYER and unit.hp > 0:
			team_wiped = false
			break
	var required_alive := true
	for id in _objectives.get("required_ids", []):
		if int(_units.get(id, {}).get("hp", 0)) <= 0:
			required_alive = false
			break
	if stage>1:
		_resolve_arc(required_alive,team_wiped,deadline)
		return
	var boss: Dictionary = _units.get(_objectives.get("boss_id", ""), {})
	var escort: Dictionary = _units.get(_objectives.get("escort_id", ""), {})
	var boss_defeated: bool = not boss.is_empty() and boss.hp <= 0
	for chief in _objectives.get("chiefs", []):
		boss_defeated = boss_defeated and _units[chief].hp <= 0
	var escorted: bool = not escort.is_empty() and escort.hp > 0 and escort.cell == _objectives.get("exit_cell")
	_result = Gate.resolve(boss_defeated, escorted, required_alive, team_wiped, deadline)

static func _distance(a: Vector2i, b: Vector2i) -> int:
	var delta := (a - b).abs()
	return delta.x + delta.y

var seals := 0

func can_recruit() -> bool:
	return stage==1 and _accepts_commands() and phase == PLAYER and _moving_unit == "" \
		and _units.has("guard") and _units.guard.hp <= 0 and _units.has("archer") \
		and _units.archer.hp > 0 and _units.archer.side == ENEMY \
		and _units.has("aren") and _units.aren.hp > 0

func recruit() -> bool:
	if not can_recruit():
		return false
	var bow: Dictionary = _units.archer
	bow.side = PLAYER
	bow.erase("loot_id")
	bow.state = UnitState.READY
	Progress.initialize(bow)
	Progress.award(_units.aren, 100)
	seals += 1
	return true

func promote(id: String) -> bool:
	if seals < 1 or phase != PLAYER or not _can_act(id) or not Progress.promote(_units[id]):
		return false
	seals -= 1
	return true

func chapter_record() -> Dictionary:
	if not can_advance():
		return {}
	var team := {}
	for id in _units:
		var u: Dictionary = _units[id]
		if u.side == PLAYER:
			team[id] = u.duplicate(true)
	return {"version": 1, "objective": _result.objective_id, "team": team,
		"round": round_number, "gold": _gold, "seals": seals, "next": Arc.IDS[stage+1] if stage+1<Arc.IDS.size() else ""}

func saved_houses() -> int:
	var count := 0
	for cell in Arc.SHELTERS:
		count+=int(visited.has(cell))
	return count

func _resolve_arc(alive: bool, wiped: bool, deadline: bool):
	# Only evaluated on a committed action, never on cursor preview or a provisional move.
	var done := false
	var defeated := false
	if alive and not wiped:
		for u in _units.values():
			if u.side!=PLAYER or u.hp<=0:
				continue
			if stage==2:
				if u.cell==Arc.CACHE:
					visited[u.cell]=true
				for foe in _units.values():
					if foe.get("hidden",false) and _distance(foe.cell,u.cell)<=3:
						foe.erase("hidden")
			if stage==3 and u.cell in Arc.SHELTERS:
				visited[u.cell]=true
		match stage:
			2: done = _units.neri.cell==Arc.COTTAGE
			3: done = deadline and saved_houses()>=2 and not breach
			4: done = _units.aren.cell in Arc.FLAGS
			5:
				defeated = _units.doan.hp<=0
				done = bell_rung
	_result=Gate.resolve(defeated,done,alive,wiped,deadline)

