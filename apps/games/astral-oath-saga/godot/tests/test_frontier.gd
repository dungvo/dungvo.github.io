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


func start():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	scene = current_scene
	for i in 3:
		scene.click(Vector2(180,320))
	check(scene.wide and scene.roster_ids.size()==11, "frontier roster")
	check(scene.game.mission_result().mission_result=="pending","fresh")
	scene.click(Vector2(66,16))
	check(scene.offset==8 and scene.visible_cell(Vector2i(21,6)), "east")
	scene.click(Vector2(66,16))
	check(scene.offset==0, "west")

func run():
	await start()
	await act("aren",6,3)
	await act("neri",4,6)
	await end()
	await act("aren",6,3,"guard")
	scene.click(Vector2(530,250))
	for i in 3:
		scene.click(Vector2(180,320))
	check(scene.locked and not scene.award.is_empty(),"EXP modal")
	await settle()
	await act("neri",9,6)
	await end()
	scene.click(scene.center(scene.unit("aren").cell))
	scene.click(Vector2(530,210))
	scene.click(Vector2(200,300))
	check(scene.unit("aren").progression.has("job"),"class")
	check(scene.Progress.skill_stats(scene.unit("aren"),"crescent").might==6,"rank II")
	scene.click(Vector2(180,320))
	scene.click(Vector2(180,320))
	scene.click(Vector2(530,250))
	scene.click(Vector2(66,16))
	for x in [14,19,21]:
		await act("neri",x,6)
		print("Escort ",scene.unit("neri").cell)
		if scene.pending():
			await end()
	await process_frame
	check(scene.game.mission_result().objective_id=="alternate","escort east")
	check(scene.record.team.size()==6,"6 members in camp")
	await start()
	await assault()
	await create_timer(.6,true,false,true).timeout
	print("Frontier errors: ", failures)
	quit(int(failures>0))

func assault():
	for turn in 12:
		for id in ["taro","aren","lia","mira"]:
			if not scene.pending():
				break
			var u = scene.unit(id)
			if u.hp<=0:
				continue
			if id=="aren" and u.hp<20 and u.progression.salves>0:
				scene.set_view(8 if u.cell.x>=10 else 0)
				scene.click(scene.center(u.cell))
				scene.click(Vector2(530,210))
				scene.click(Vector2(210,192))
				continue
			var best = 999
			var dest = u.cell
			var victim = ""
			for cell in scene.game.movement(id).stops:
				for foe in ["guard","archer","boss","sentinel","sera","vark"]:
					var enemy = scene.unit(foe)
					if enemy.hp<=0:
						continue
					var d = (enemy.cell-cell).abs()
					var dist = abs(d.x+d.y-u.min_range)
					var score = dist*50 + abs(19-cell.x) + abs(cell.y-3)
					if score<best:
						best=score
						dest=cell
						victim=foe if dist==0 else ""
			scene.set_view(8 if u.cell.x>=10 else 0)
			if victim and scene.unit(victim).cell.x>=14:
				scene.set_view(8)
			await act(id,dest.x,dest.y,victim)
		print(turn+1," | ",scene.unit("boss").hp," ",scene.unit("sera").hp," ",scene.unit("vark").hp)
		if not scene.pending():
			break
		await end()
		if not scene.pending():
			break
	check(scene.game.mission_result().objective_id=="defeat_boss","three chiefs")
	check(scene.game.seals==3,"three unique seals")
