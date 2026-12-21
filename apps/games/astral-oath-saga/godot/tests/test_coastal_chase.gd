extends SceneTree
const Rules=preload("res://coastal_turns.gd")
const Data=preload("res://coastal_data.gd")
const Art=preload("res://harbor_art.gd")
var errors:=0
func _initialize():
	run.call_deferred()

func check(value:bool, reason:String):
	if not value:
		printerr("FAIL ",reason)
		errors+=1

func opening() -> RefCounted:
	var g:=Rules.new()
	for i in 4:
		check(not g.ids().has("captain") and not g.ids().has("ilyra"),"early reveal")
		g.end_phase("player")
		g.end_phase("enemy")
	return g

func run():
	var g=opening()
	var army:=Data.pursuer_ids()
	check(g.branch=="offered" and army.size()==7 and not g.ids().has("drake"),"human chase")
	var horses:=0
	for id in army:
		var u:Dictionary=g.unit_snapshot(id)
		check(Art.has(id) and u.side=="enemy" and not u.magic and not u.flying,"human "+id)
		if u.mounted: horses+=1
	check(horses==5 and g.unit_snapshot("captain").boss and g.unit_snapshot("captain").mounted,"mounted commander")
	check(g.choose_rescue(true),"accepted")
	check(not g.can_rescue("aren") and g.forecast("lia","ilyra").is_empty(),"neutral pair")
	g._units.aren.cell=Vector2i(29,14)
	g.end_phase("player")
	g.faction="ally"
	var paths:={}
	paths.ilyra=g.ally_step("ilyra")
	check(g.unit_snapshot("maerin").cell==Vector2i(24,14) and g.ally_step("ilyra").is_empty(),"one move per guest, never parallel")
	paths.maerin=g.ally_step("maerin")
	g.faction="army"
	for id in Rules.RUNNERS:
		check(paths.has(id) and paths[id].back().x<paths[id].front().x,"running "+id)
	for id in army:
		var target:String=g.enemy_target(id)
		check(target==g.unit_snapshot(id).quarry and target in Rules.RUNNERS,"never chase closer hero")
		check(not g.forecast(id,target).is_empty(),"pursuers can fight guests")
		var dest:Vector2i=g.enemy_destination(id,target)
		check((dest.distance_to(g.unit_snapshot(target).cell)<g.unit_snapshot(id).cell.distance_to(g.unit_snapshot(target).cell) or id in Data.read().pursuit.flanks) and g.movement(id).stops.has(dest),"legal chase "+id)
		var move:Dictionary=g.move_unit(id,dest)
		if not move.is_empty(): g.finish_animation(move.animation_id)
		g.wait_unit(id)
	check(g.unit_snapshot("aren").hp==30,"no diversion")
	g.end_phase("enemy")
	var copy:=Rules.new()
	check(copy.restore_snapshot(g.save_snapshot()),"restore pursuit")
	check(copy.unit_snapshot("ilyra").cell==paths.ilyra.back(),"retained position")
	copy._units.lance_b.cell=copy.unit_snapshot("ilyra").cell+Vector2i.RIGHT
	check(copy.pinned(),"blocked pair")
	copy.end_phase("player")
	check(copy.ally_step("ilyra").is_empty(),"no unscheduled movement")
	var before:int=copy.unit_snapshot("ilyra").hp
	copy._units.lance_b.accuracy=100
	var exchange:Dictionary=copy.attack("lance_b","ilyra")
	check(not exchange.is_empty() and copy.unit_snapshot("ilyra").hp<before,"real damage before rescue")
	copy.finish_animation(exchange.animation_id)
	copy.end_phase("enemy")
	copy._units.aren.cell=copy.unit_snapshot("ilyra").cell+Vector2i.LEFT
	check(copy.can_rescue("aren") and copy.rescue("aren"),"late rescue by either refugee")
	check(copy.unit_snapshot("ilyra").side=="player" and not copy.rescue("lia"),"exactly once")
	check(copy.enemy_target("captain")=="ilyra","pursuit continues after recruitment")
	var home=opening()
	check(home.choose_rescue(false) and home.ids().has("golem"),"separate village defense")
	for id in army+Rules.RUNNERS: check(not home.ids().has(id),"party left "+id)
	change_scene_to_file("res://coastal.tscn")
	await process_frame
	await process_frame
	var scene=current_scene
	scene.lines.clear()
	scene.command("menu")
	scene.command("settings")
	check(scene.mode=="settings","settings entry")
	var previous:float=scene.strike_seconds(true)
	var initial:int=scene.tempo
	var speed:Array=[]
	for i in 3:
		speed.append(scene.strike_seconds(false))
		scene.command("tempo")
		scene.command("zoom")
		scene.focus(Vector2i(21,14))
		await process_frame
		check(scene.world_cell(scene.center(Vector2i(21,14)))==Vector2i(21,14),"camera inverse")
	check(scene.tempo==initial and scene.strike_seconds(true)==previous and speed.min()<speed.max(),"speed preset cycle")
	scene.cancel()
	scene.cancel()
	check(scene.mode=="select" and scene.game.round_number==1,"settings never consume turns")
	print("CHASE: ",horses," mounted, ",army.size()," human soldiers, ",errors," failures")
	quit(1 if errors else 0)
