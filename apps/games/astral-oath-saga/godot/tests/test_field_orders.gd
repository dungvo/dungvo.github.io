extends SceneTree

const Board=preload("res://coastal_data.gd")
var errors:=0
var scene
var finger:=30

func _initialize():
	run.call_deferred()

func check(ok:bool,msg:String):
	if not ok:
		printerr("FAIL ",msg)
		errors+=1

func tap(pos:Vector2):
	finger+=1
	var ev:=InputEventScreenTouch.new()
	ev.index=finger
	ev.position=pos
	for down in [true,false]:
		ev.pressed=down
		scene._unhandled_input(ev)
	await process_frame
	await process_frame

func press(key:String):
	for b in scene.buttons:
		if b.action==key:
			await tap(b.rect.get_center())
			return
	check(false,"missing "+key+" in "+scene.mode)

func run():
	Engine.time_scale=6
	change_scene_to_file("res://coastal.tscn")
	await process_frame
	await process_frame
	scene=current_scene
	for i in 3: await tap(Vector2(300,320))
	var g=scene.game
	var saved:Dictionary=g.save_snapshot()
	await press("atlas")
	var previous:Vector2=scene.camera
	var mouse:=InputEventMouseMotion.new()
	mouse.position=Vector2(536,44)
	scene._unhandled_input(mouse)
	scene.click(mouse.position)
	await create_timer(.45).timeout
	check(scene.mode=="select" and scene.camera==previous,"dismissal must not edge-scroll")
	await press("atlas")
	await press("open:shade01")
	await press("tab:2")
	await press("cancel")
	await press("cancel")
	await tap(scene.center(Vector2i(6,14)))
	await press("profile")
	for i in 5:
		await press("tab:"+str(i))
		check(scene.panel.page==i,"tab")
	await press("cancel")
	check(g.save_snapshot()==saved and scene.mode=="move","inspection is read-only")
	await tap(scene.center(Vector2i(10,13)))
	while scene.locked: await process_frame
	await process_frame
	var start:Dictionary=g.unit_snapshot("aren")
	var before:Dictionary=g.projected("aren","shade01","iron_sword","crescent")
	var after:Dictionary=g.projected("aren","shade01","silver_sword","crescent")
	check(after.attack.damage==before.attack.damage+2,"weapon comparison")
	check(scene.panel.preview_hp(after,30,23)==[30-after.counter.damage,23-after.attack.damage],"exchange HP")
	check(scene.panel.preview_hp(after,30,after.attack.damage)==[30,0],"lethal projection prevents counter")
	check(not g.projected("aren","shade01","lance","").has("attack"),"cannot choose another class weapon")
	await press("skill")
	await press("weapon:silver_sword")
	await tap(scene.center(Vector2i(11,13)))
	await press("weapon:iron_sword")
	check(scene.mode=="forecast" and scene.panel.weapon=="iron_sword","swap in place")
	for i in 3: await press("cancel")
	check(scene.mode=="action" and g.unit_snapshot("aren")==start,"cancel retains uses and equipment")
	await press("skill")
	await press("weapon:silver_sword")
	await tap(scene.center(Vector2i(11,13)))
	await press("confirm")
	check(scene.locked,"battle locked")
	await tap(Vector2(567,320))
	while scene.locked: await process_frame
	var end:Dictionary=g.unit_snapshot("aren")
	check(end.progression.equipped=="silver_sword" and end.uses==2 and end.progression.charges==1,"only committed attack spends")
	check(g.unit_snapshot("shade01").hp==23-after.attack.damage,"preview matches actual")
	scene.reset()
	scene.lines.clear()
	g=scene.game
	scene.select_unit("aren")
	await scene.move_to(Vector2i(7,14))
	await process_frame
	await process_frame
	await press("trade")
	await press("give:salves")
	check(g.unit_snapshot("aren").progression.salves==0 and g.unit_snapshot("lia").progression.salves==2,"one dose passed")
	check(not g.transfer("aren","lia","salves",false) and not g.transfer("neri","aren","salves",true),"spent and nonadjacent rejected")
	check(g.restore_snapshot(g.save_snapshot()) and g.unit_snapshot("lia").progression.salves==2,"transfer persisted")
	var terrain:=Board.terrain()
	for y in Board.read().terrain.fords:
		check(terrain[Vector2i(Board.read().terrain.stream[y],y)]==1,"ford")
	var zones:={}
	for cell in terrain:
		if terrain[cell]>0: zones[int(Board.region(cell)[7])]=true
	check(zones.size()==8,"all encounter environments reachable")
	var meadow:=Board.region(Vector2i(25,14))
	var forest:=Board.region(Vector2i(14,5))
	check(meadow[0]=="Đồng cỏ" and int(meadow[7])==3,"field artwork in row two, right")
	check(forest[0]=="Rừng" and int(forest[7])==4,"forest artwork in row three, left")
	var fighter:Dictionary=g.unit_snapshot("aren")
	fighter.cell=Vector2i(14,5)
	check(g.battle_stats(fighter,"").terrain_avoid==15,"forest bonus")
	print("ORDERS: 5 tabs, forecast, cancel, swap, trade and ",zones.size()," stages, failures ",errors)
	quit(1 if errors else 0)
