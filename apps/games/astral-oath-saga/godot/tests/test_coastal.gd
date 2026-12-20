extends SceneTree
const Rules = preload("res://coastal_turns.gd")
const Data = preload("res://coastal_data.gd")
var failures := 0
func check(ok: bool,msg: String):
	if not ok:
		failures+=1
		print("FAIL: "+msg)
func _initialize():
	run.call_deferred()
func move(g, id:String, dest:Vector2i):
	var m:Dictionary=g.move_unit(id,dest)
	check(not m.is_empty(),"legal move "+id+str(dest))
	if not m.is_empty(): g.finish_animation(m.animation_id)
func next_turn(g):
	check(g.end_phase("player"),"end player")
	check(g.end_phase("enemy"),"end enemy")
func seek(g,id:String,goal:Vector2i):
	var best:Vector2i=g.unit_snapshot(id).cell
	for c in g.movement(id).get("stops",{}):
		if (c-goal).abs().x+(c-goal).abs().y < (best-goal).abs().x+(best-goal).abs().y:
			best=c
	move(g,id,best)
func clear_monsters(g):
	# Simulate valid attacks rather than mutating HP. Enemy phases may pass in this
	# rules fixture; actual scene enemy turn is separately exercised below.
	for turn in 16:
		if g.mission_result().mission_result!="pending": break
		for id in g.ids():
			var u:Dictionary=g.unit_snapshot(id)
			if u.side!="player" or u.hp<=0 or u.state!=0: continue
			var enemy:=""
			var closest:=999
			for foe in g.ids():
				var v:Dictionary=g.unit_snapshot(foe)
				if v.side=="enemy" and v.hp>0:
					var delta:Vector2i=(u.cell-v.cell).abs()
					if delta.x+delta.y<closest:
						closest=delta.x+delta.y
						enemy=foe
			if enemy=="": continue
			var dest:Vector2i=u.cell
			var goal:Vector2i=g.unit_snapshot(enemy).cell
			var best:=999
			for c in g.movement(id).get("stops",{}):
				var d:Vector2i=(c-goal).abs()
				var gap:=absi(d.x+d.y-int(u.min_range))
				if gap<best:
					best=gap
					dest=c
			move(g,id,dest)
			var preview:Dictionary=g.forecast(id,enemy)
			if not preview.is_empty() and preview.attack.legal:
				var a:Dictionary=g.attack(id,enemy)
				check(not a.is_empty(),"attack")
				g.finish_animation(a.animation_id)
			else: g.wait_unit(id)
		if g.can_advance(): break
		next_turn(g)
		if g.branch=="offered": g.choose_rescue(false)
func run():
	var g:=Rules.new()
	check(g.ids().size()==6,"three heroes / three monsters")
	check(not g.choose_rescue(true),"no early branch")
	for id in g.ids(): check(Data.terrain().get(g.unit_snapshot(id).cell,0)>0,"spawn walkable "+id)
	# House commit and one-time reward
	move(g,"aren",Vector2i(9,12))
	var h:=g.visit("aren")
	check(h.get("id")=="fisher","visit house")
	check(g.unit_snapshot("aren").progression.salves==2,"gift inventory")
	check(g.visit("aren").is_empty(),"no duplicate action")
	check(not g.can_advance(),"no premature ending")
	for i in 4: next_turn(g)
	check(g.round_number==5 and g.branch=="offered","turn five reveal")
	check(g.choose_rescue(false),"decline")
	clear_monsters(g)
	check(g.can_advance() and not g.rescued,"decline victory")
	var snap:=g.save_snapshot()
	check(snap.get("unlocked_map2",false),"unlock stored")
	var loaded:=Rules.new()
	check(loaded.restore_snapshot(snap) and loaded.can_advance(),"victory save restore")
	# Rescue branch: approach the refugees via real movement over multiple rounds.
	g=Rules.new()
	for i in 4:
		seek(g,"aren",Vector2i(23,14))
		g.wait_unit("aren")
		next_turn(g)
	check(g.choose_rescue(true),"accept rescue")
	for i in 5:
		if g.rescued: break
		seek(g,"aren",Vector2i(23,14))
		if g.can_rescue("aren"): g.rescue("aren")
		else: g.wait_unit("aren")
		if not g.rescued: next_turn(g)
	check(g.rescued and g.ids().has("ilyra") and g.ids().has("maerin"),"both recruited")
	clear_monsters(g)
	check(g.can_advance(),"rescue victory")
	# Required hero defeat must not open Map2.
	g=Rules.new()
	g._units.aren.hp=0
	g._evaluate_mission(false)
	check(g.mission_result().mission_result=="failed" and not g.can_advance(),"game over gate")
	change_scene_to_file("res://coastal.tscn")
	await process_frame
	await process_frame
	var scene=current_scene
	if not scene.has_method("click"):
		push_error("Coastal scene failed to load")
		quit(1)
		return
	for i in 3: scene.click(Vector2(300,320))
	scene.click(scene.center(scene.game.unit_snapshot("aren").cell))
	check(scene.selected=="aren" and scene.mode=="move","scene select")
	scene.click(scene.center(Vector2i(9,12)))
	while scene.locked: await process_frame
	check(scene.mode=="action","scene move")
	scene.command("visit")
	check(scene.game.visited.has("fisher"),"scene visit")
	scene.click(Vector2(300,320))
	await scene.enemy_turn()
	check(scene.game.round_number==2,"scene completes real enemy phase")
	print("COASTAL_TEST: ",failures," failures")
	quit(1 if failures else 0)
