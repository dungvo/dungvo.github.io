extends SceneTree
const Fixture=preload("res://tests/harbor_fixture.gd")
var failed:=false
func _initialize():
	run.call_deferred()
func check(ok:bool,reason:String):
	if not ok:
		failed=true
		push_error(reason)
func run():
	change_scene_to_file("res://coastal.tscn")
	await process_frame
	await process_frame
	var scene=current_scene
	for who in ["ilyra","maerin"]:
		scene.reset()
		scene.lines=[]
		scene.game=Fixture.crowded(who)
		var g=scene.game
		var name:String=g.display_unit(who).name
		check(scene.hud.rescue_goal(g)=="Cứu "+name,"mission hint")
		scene.focus(Vector2i(9,12))
		scene.camera=scene.goal_camera
		scene.click(Vector2(247,168))
		scene.click(Vector2(247,168))
		await process_frame
		await process_frame
		check(scene.panel.entries.size()==7,"seven orders")
		var seen:=[]
		for page in 2:
			for b in scene.buttons:
				if b.action in ["profile","cancel","orders_page"]: continue
				check(b.rect.position.y>=48 and b.rect.end.y<=289,"row overlaps HUD")
				seen.append(b.action)
			scene.click(Vector2(340,258))
			await process_frame
			await process_frame
		check(seen==["rescue","visit","attack","skill","trade","item","wait"],"all orders reachable "+str(seen))
		check(g.seals==1 and not g.rescued,"menu spent action")
		scene.click(Vector2(340,77))
		check(g.rescued and g.display_unit(who).side=="player","recruit survivor")
		check(scene.lines.size()==2 and scene.lines[0].begins_with(name+":"),"speaker")
		check(scene.hud.rescue_ending(g).contains(name),"ending")
		var fresh=scene.Rules.new()
		check(fresh.restore_snapshot(g.save_snapshot()) and fresh.living_runners()==[who],"reload")
	print("Late rescue and seven orders: ",not failed)
	quit(1 if failed else 0)
