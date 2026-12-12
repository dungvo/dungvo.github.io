extends SceneTree
const Turns = preload("res://turn_controller.gd")

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func fighter(side: String, cell: Vector2i) -> Dictionary:
	return {"side": side, "cell": cell, "move": 2, "hp": 10, "uses": 4,
		"power": 3, "accuracy": 100, "max_range": 1}

func roster() -> Dictionary:
	return {"guard": fighter(Turns.PLAYER, Vector2i.ZERO),
		"courier": fighter(Turns.PLAYER, Vector2i.DOWN),
		"captain": fighter(Turns.ENEMY, Vector2i(2, 0))}

func battle(units: Dictionary, objectives: Dictionary = {}) -> Turns:
	return Turns.new(Vector2i(4, 2), {Vector2i(1, 1): 3}, units, objectives, 42)

func test_move_and_phases() -> void:
	var units := roster()
	var turn := battle(units)
	check(turn.phase == Turns.PLAYER and turn.round_number == 1, "player opens round 1")
	check(turn.move_unit("guard", Vector2i.DOWN).is_empty(), "ally blocks stop")
	check(turn.move_unit("guard", Vector2i(1, 1)).is_empty(), "terrain cost exceeds budget")
	check(turn.move_unit("guard", Vector2i(2, 0)).is_empty(), "enemy blocks stop")
	check(turn.attack("guard", "captain").is_empty(), "out-of-range attack rejected")
	check(turn.attack("guard", "courier").is_empty(), "friendly attack rejected")
	var move := turn.move_unit("guard", Vector2i.RIGHT)
	check(move.path == [Vector2i.ZERO, Vector2i.RIGHT], "animation receives grid route")
	check(not turn.end_phase(Turns.PLAYER), "phase locked during movement")
	check(not turn.cancel_move("guard") and not turn.wait_unit("guard"), "movement locks commands")
	check(not turn.finish_animation(0), "zero token cannot unlock")
	check(turn.finish_animation(move.animation_id), "move animation finishes")
	check(turn.move_unit("guard", Vector2i.ZERO).is_empty(), "cannot chain moves")
	check(not turn.wait_unit("courier") and not turn.end_phase(Turns.PLAYER), "unconfirmed move reserves actor")
	check(not turn.cancel_move("courier") and turn.cancel_move("guard"), "only mover may undo")
	check(turn.unit_snapshot("guard").cell == Vector2i.ZERO, "cancel restores original cell")
	var retry := turn.move_unit("guard", Vector2i.RIGHT)
	check(not turn.finish_animation(move.animation_id), "old callback cannot unlock new move")
	check(turn.finish_animation(retry.animation_id), "current callback unlocks")
	check(turn.attack("captain", "guard").is_empty(), "enemy cannot initiate in player phase")
	check(turn.forecast("guard", "captain").counter.legal, "preview includes counter from moved position")
	var attack := turn.attack("guard", "captain")
	check(attack.events.size() == 2 and attack.events[1].side == "defender", "one resolved exchange feeds animation")
	check(not turn.end_phase(Turns.PLAYER) and turn.attack("guard", "captain").is_empty(), "combat locks phase and repeat attack")
	check(not turn.finish_animation(retry.animation_id), "stale movement callback cannot finish attack")
	check(turn.finish_animation(attack.animation_id) and not turn.finish_animation(attack.animation_id), "combat finishes exactly once")
	check(turn.attack("guard", "captain").is_empty() and not turn.wait_unit("guard"), "spent actor cannot attack or wait again")
	check(not turn.cancel_move("guard") and turn.move_unit("guard", Vector2i.ZERO).is_empty(), "attack commits position and consumes move")
	check(turn.unit_snapshot("captain").hp == 7 and turn.unit_snapshot("guard").uses == 3, "damage and durability applied once")
	check(units.guard.hp == 10 and units.guard.cell == Vector2i.ZERO and not units.guard.has("state"), "input roster preserved for retry")
	check(turn.wait_unit("courier") and not turn.wait_unit("courier"), "wait consumes action exactly once")
	check(turn.end_phase(Turns.PLAYER) and not turn.end_phase(Turns.PLAYER), "end phase rejects repeated side")
	check(turn.phase == Turns.ENEMY and turn.round_number == 1, "enemy takes second phase")
	check(turn.attack("guard", "captain").is_empty(), "player cannot initiate in enemy phase")
	var enemy_attack := turn.attack("captain", "guard")
	check(enemy_attack.events.size() == 2 and turn.finish_animation(enemy_attack.animation_id), "enemy attacks and spent player may counter")
	check(turn.attack("captain", "guard").is_empty(), "enemy cannot act twice")
	check(turn.end_phase(Turns.ENEMY) and turn.round_number == 2 and turn.phase == Turns.PLAYER, "next player round")
	check(turn.unit_snapshot("guard").state == Turns.UnitState.READY and turn.unit_snapshot("captain").state == Turns.UnitState.SPENT, "refresh only incoming side")

func test_wrong_side_and_defeated_units() -> void:
	var units := roster()
	units.captain.cell = Vector2i.RIGHT
	units.captain.hp = 1
	var turn := battle(units)
	check(turn.attack("captain", "guard").is_empty(), "ready adjacent enemy rejected in player phase")
	turn.end_phase(Turns.PLAYER)
	check(turn.attack("guard", "captain").is_empty(), "ready adjacent player rejected in enemy phase")
	check(turn.unit_snapshot("guard").hp == 10 and turn.unit_snapshot("captain").uses == 4, "wrong-side input has no combat effects")
	turn.end_phase(Turns.ENEMY)
	var attack := turn.attack("guard", "captain")
	check(not turn.wait_unit("courier"), "combat animation locks other ready units")
	turn.finish_animation(attack.animation_id)
	turn.end_phase(Turns.PLAYER)
	check(turn.unit_snapshot("captain").state == Turns.UnitState.DEFEATED and not turn.wait_unit("captain"), "phase refresh cannot revive a unit")
	turn.end_phase(Turns.ENEMY)
	check(turn.movement("guard").stops.has(Vector2i.RIGHT), "defeated unit releases its cell")
	check(turn.attack("guard", "captain").is_empty(), "cannot target a defeated unit")

func test_objective_commit() -> void:
	var turn := battle(roster(), {"escort_id": "courier", "exit_cell": Vector2i.ZERO})
	var move := turn.move_unit("guard", Vector2i.RIGHT)
	turn.finish_animation(move.animation_id)
	turn.wait_unit("guard")
	move = turn.move_unit("courier", Vector2i.ZERO)
	turn.finish_animation(move.animation_id)
	check(not turn.can_advance() and turn.cancel_move("courier"), "provisional escort may still cancel")
	check(turn.mission_result().mission_result == "pending", "cancel never completes objective")
	move = turn.move_unit("courier", Vector2i.ZERO)
	turn.finish_animation(move.animation_id)
	check(turn.wait_unit("courier") and turn.can_advance() and turn.mission_result().objective_id == "alternate", "committed escort unlocks advance")
	check(not turn.end_phase(Turns.PLAYER), "no turns after mission completes")

	var units := roster()
	units.captain.cell = Vector2i.RIGHT
	units.captain.hp = 1
	turn = battle(units, {"boss_id": "captain"})
	var attack := turn.attack("guard", "captain")
	check(attack.events.size() == 1 and not turn.can_advance(), "lethal attack waits for final animation")
	check(turn.finish_animation(attack.animation_id) and turn.can_advance(), "validated boss objective allows advance")
	check(turn.mission_result().objective_id == "defeat_boss", "boss result comes from Mission Gate")

func test_failures() -> void:
	var units := roster()
	units.captain.cell = Vector2i.RIGHT
	units.captain.power = 20
	var turn := battle(units, {"required_ids": ["guard"], "boss_id": "captain"})
	var attack := turn.attack("guard", "captain")
	turn.finish_animation(attack.animation_id)
	check(turn.unit_snapshot("guard").state == Turns.UnitState.DEFEATED, "lethal counter defeats attacker")
	check(turn.mission_result().mission_result == "failed" and not turn.can_advance(), "required death is Game Over even with surviving ally")
	check(turn.mission_result().story_outcome == "" and not turn.wait_unit("courier"), "Game Over freezes the board without story advancement")

	units.erase("courier")
	turn = battle(units)
	turn.end_phase(Turns.PLAYER)
	attack = turn.attack("captain", "guard")
	turn.finish_animation(attack.animation_id)
	check(turn.mission_result().mission_result == "failed" and not turn.can_advance(), "team wipe never opens next map")
	check(not turn.end_phase(Turns.ENEMY) and not turn.finish_animation(attack.animation_id), "late callbacks cannot exit Game Over")

	turn = battle(roster(), {"last_round": 1})
	turn.end_phase(Turns.PLAYER)
	check(turn.mission_result().mission_result == "pending", "last enemy phase can still play")
	turn.end_phase(Turns.ENEMY)
	check(turn.round_number == 1 and turn.mission_result().mission_result == "failed" and not turn.can_advance(), "expired deadline never opens map")

func _initialize() -> void:
	test_move_and_phases()
	test_wrong_side_and_defeated_units()
	test_objective_commit()
	test_failures()
	print("Turn controller: ", checks, " checks; failures=", failures)
	quit(1 if failures else 0)
