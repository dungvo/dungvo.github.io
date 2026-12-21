extends SceneTree
const Rules=preload("res://coastal_turns.gd")
var failures:=0
func _initialize():
	run.call_deferred()

func check(ok: bool, why: String):
	if not ok:
		failures+=1
		printerr("FAIL ",why)

func run():
	var g:=Rules.new()
	var snap:=g.save_snapshot()
	var danger:=g.threat("shade01")
	check(g.threat("aren").is_empty() and g.threat("").is_empty(),"ignore allies and empty tiles")
	check(danger.has(Vector2i(10,13)) and not danger.has(Vector2i(5,14)),"wolf range")
	check(not danger.has(Vector2i(10,11)) and not danger.has(Vector2i(-1,-1)),"exclude impassable")
	check(snap==g.save_snapshot(),"inspection cannot change turn or rng")
	check(g.honors()==[false,true,true],"starting honors")
	g._units.aren.cell=Vector2i(9,12)
	g._units.lia.cell=Vector2i(11,20)
	g.visit("aren")
	g.visit("lia")
	check(g.honors()==[true,true,true],"two early doors")
	var loaded:=Rules.new()
	check(loaded.restore_snapshot(g.save_snapshot()) and loaded.honors()==g.honors(),"honors reload")
	loaded._units.lia.hp=0
	loaded.round_number=11
	check(loaded.honors()==[true,false,false],"loss and deadline")
	loaded.visited.smith=5
	check(not loaded.honors()[0],"late house cannot count")
	loaded.visited.smith=true
	check(not loaded.honors()[0],"undated v1 visit is not a dated challenge")
	change_scene_to_file("res://coastal.tscn")
	await process_frame
	await process_frame
	var s=current_scene
	s.lines.clear()
	s.click(s.center(Vector2i(11,13)))
	check(s.mode=="inspect" and s.selected=="shade01" and s.options==danger,"tap enemy")
	s.click(s.center(Vector2i(6,14)))
	check(s.mode=="move" and s.selected=="aren","switch to own unit")
	s.cancel()
	s.click(s.center(Vector2i(15,16)))
	s.cancel()
	check(s.mode=="select" and s.game.save_snapshot()==snap,"dismiss")
	s.command("menu")
	s.command("roster")
	s.command("enlist")
	s.select_unit("rian")
	await s.move_to(Vector2i(9,14))
	s.command("wait")
	for i in 4:
		s.game.end_phase("player")
		s.game.end_phase("enemy")
	s.command("decline")
	s.lines.clear()
	s.select_unit("rian")
	await s.move_to(Vector2i(14,14))
	check(s.mode=="action" and s.attack_ids("charge").has("golem"),"mounted approach")
	s.perform_attack("rian","golem","charge")
	check(s.locked and not s.battle.is_empty() and s.game.save_snapshot().is_empty(),"animation lock")
	var skip:=InputEventScreenTouch.new()
	skip.pressed=true
	skip.index=829
	skip.position=Vector2(563,316)
	s._unhandled_input(skip)
	check(s.skip_exchange,"skip registered")
	while s.locked: await process_frame
	check(s.game.unit_snapshot("golem").hp<42 and s.battle.is_empty() and not s.game.movement("aren").is_empty(),"post-skip control")
	print("HARBOR SCOUT: ",failures," failures")
	quit(1 if failures else 0)
