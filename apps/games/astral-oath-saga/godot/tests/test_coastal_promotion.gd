extends SceneTree
var failures:=0
func _initialize():
	run.call_deferred()

func check(ok:bool,reason:String):
	if not ok:
		failures+=1
		push_error(reason)

func run():
	change_scene_to_file("res://coastal.tscn")
	await process_frame
	await process_frame
	var scene=current_scene
	for who in ["aren","lia","neri"]:
		scene.reset()
		scene.lines=[]
		var g=scene.game
		g._units.aren.cell=Vector2i(18,20)
		check(not g.can_ascend("lia"),"no seal")
		check(g.visit("aren").get("id")=="elder" and g.seals==1,"elder reward")
		check(g.end_phase("player") and g.end_phase("enemy"),"advance")
		check(g.visit("aren").is_empty() and g.seals==1,"no duplicate")
		check(not g.promote(who) and g.seals==1,"level one")
		var old:Dictionary=g.save_snapshot()
		old.erase("seals")
		var restored=scene.Rules.new()
		check(restored.restore_snapshot(old) and restored.seals==1,"old elder save")
		g.Progress.award(g._units[who],100)
		var before:Dictionary=g.unit_snapshot(who)
		scene.select_unit(who)
		await scene.move_to(before.cell)
		scene.command("item")
		scene.command("ascend")
		await process_frame
		await process_frame
		check(scene.mode=="ascend" and g.seals==1,"preview")
		scene.cancel()
		check(scene.mode=="inventory" and g.seals==1,"cancel")
		scene.command("ascend")
		scene.command("ascend_confirm")
		var u:Dictionary=g.unit_snapshot(who)
		var job:Array=g.Progress.CLASSES[who]
		check(g.seals==0 and u.progression.get("job")==job[0],"commit")
		check(u.power==before.power+job[1] and u.def==before.def+job[2] and u.max_hp==before.max_hp+job[3],"stats")
		check(u.state==g.UnitState.SPENT and not g.promote(who),"spent")
		scene.command("ascend_confirm")
		check(scene.ritual.id==who,"ritual")
		await process_frame
		scene.click(Vector2.ZERO)
		await process_frame
		await process_frame
		check(scene.ritual.time>=scene.ritual.READY,"summary")
		scene.click(Vector2.ZERO)
		check(scene.ritual.id=="" and scene.mode=="select","return")
		restored=scene.Rules.new()
		check(restored.restore_snapshot(g.save_snapshot()) and restored.seals==0 and restored.unit_snapshot(who)==u,"save after promotion")
	print("Coastal promotion failures: ",failures)
	quit(1 if failures else 0)
