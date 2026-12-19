extends SceneTree
var scene
var failures := 0


func _initialize():
	Engine.time_scale = 40
	run.call_deferred()


func check(ok, description):
	if not ok:
		failures += 1
		push_error(description)


func settle():
	await process_frame
	while scene.locked:
		await process_frame


func act(id, x, y, target = ""):
	scene.click(scene.center(scene.unit(id).cell))
	scene.click(scene.center(Vector2i(x, y)))
	await settle()
	if target:
		scene.click(scene.center(scene.unit(target).cell))
		check(scene.target == target, "target " + target)
	scene.click(Vector2(530, 252))
	await settle()


func end():
	scene.click(Vector2(530, 300))
	await settle()


func run():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	scene = current_scene
	scene.click(Vector2(110,32))
	var t = scene.game
	check(not t.recruit(), "guard blocks recruitment")
	for i in 3:
		scene.click(Vector2(180,320))
	await act("aren",6,3)
	await act("neri",4,6)
	await end()
	await act("aren",6,3,"guard")
	check(t.can_recruit(), "parley unlocked")
	for accept in [false,true]:
		scene.click(Vector2(530,250))
		for i in 2:
			scene.click(Vector2(180,320))
		scene.click(Vector2(180 if accept else 400,320))
		check((scene.unit("archer").side=="player")==accept, "side")
		check(t.seals == int(accept), "single reward")
		await settle()
	check(not t.recruit() and not t.movement("archer").is_empty(), "Rin controllable once")
	check(not t.promote("lia") and not t.promote("aren"), "level and spent gates")
	await act("neri",9,6)
	await end()
	var before = t.unit_snapshot("aren")
	scene.click(scene.center(before.cell))
	scene.click(Vector2(530,210))
	scene.click(Vector2(200,300))
	check(scene.unit("aren").power == before.power+3 and t.seals==0, "promotion")
	check(not t.promote("aren"), "no repeat")
	scene.click(Vector2(180,320))
	scene.click(Vector2(180,320))
	scene.click(Vector2(530,250))
	await act("neri",13,6)
	await process_frame
	check(t.can_advance() and scene.saved, "completed")
	var r = scene.Chapter.read_record()
	check(r.team.aren.progression.job=="Tinh Kiếm Sĩ" and r.team.has("archer") and r.seals==0, "record")
	check(r.team.aren.max_hp==37 and r.team.aren.progression.level==2, "stats")
	await create_timer(.6,true,false,true).timeout
	print("Chapter failures: ", failures)
	quit(int(failures>0))
