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


func restart():
	while scene.lines:
		scene.click(Vector2(170,320))
	if scene.camp:
		scene.click(Vector2(320,300))
	else:
		scene.click(Vector2(320, 220))
	await process_frame
	await process_frame
	scene = current_scene
	scene.click(Vector2(110,32))
	while scene.lines:
		scene.click(Vector2(170,320))
	await settle()
	check(scene.game.round_number == 1 and scene.pending(), "retry")


func run():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	scene = current_scene
	scene.click(Vector2(110,32))
	while scene.lines:
		scene.click(Vector2(170,320))
	await settle()
	check(scene.get_node("Ground").get_used_cells().size() == 126, "terrain")
	await act("aren", 6, 3)
	await act("neri", 4, 6)
	await end()
	await act("neri", 9, 6)
	await end()
	await act("neri", 13, 6)
	print(scene.game.mission_result())
	check(scene.game.mission_result().objective_id == "alternate", "escort")
	if scene.pending():
		quit(1)
		return
	await restart()
	for i in 12:
		await end()
		if not scene.pending():
			break
	check(not scene.game.can_advance() and not scene.pending(), "loss")
	await restart()
	check(scene.get_node("Ground").get_used_cells().size() == 126, "terrain")
	await act("aren", 6, 3)
	await act("lia", 5, 4)
	await end()
	for i in 6:
		for id in ["lia", "aren"]:
			var u = scene.unit(id)
			if u.hp <= 0:
				continue
			var best = 999
			var dest = u.cell
			var victim = ""
			for cell in scene.game.movement(id).stops:
				for foe in ["guard", "archer", "boss"]:
					var enemy = scene.unit(foe)
					if enemy.hp <= 0:
						continue
					var delta = (enemy.cell - cell).abs()
					var distance = abs(delta.x + delta.y - u.min_range)
					var score = distance * 20 + abs(12 - cell.x)
					if score < best:
						best = score
						dest = cell
						victim = foe if distance == 0 else ""
			await act(id, dest.x, dest.y, victim)
			if not scene.pending():
				break
		if not scene.pending():
			break
		await end()
		if not scene.pending():
			break
	print(scene.game.mission_result())
	check(scene.game.mission_result().objective_id == "defeat_boss", "commander")
	# Audio playback uses wall time even with accelerated scene animation.
	await create_timer(.55, true, false, true).timeout
	print("Scene failures: ", failures)
	quit(int(failures > 0))
