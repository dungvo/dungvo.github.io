extends SceneTree
## Deterministic capture of real scene input, not a mockup.
## Adapt this fixture to the current sprint's visual acceptance scenario.
var scene
var output_dir: String

func _initialize():
	run.call_deferred()

func capture(filename: String) -> bool:
	await process_frame
	await RenderingServer.frame_post_draw
	var image = root.get_texture().get_image()
	if image == null or image.is_empty():
		push_error("No rendered image")
		return false
	if filename.ends_with(".jpg"):
		return image.save_jpg(output_dir.path_join(filename),.94)==OK
	return image.save_png(output_dir.path_join(filename)) == OK

func fail(message: String):
	push_error(message)
	quit(1)

func run():
	output_dir = OS.get_environment("AOS_CAPTURE_DIR")
	if output_dir.is_empty() or not DirAccess.dir_exists_absolute(output_dir):
		fail("Missing capture output folder")
		return
	if FileAccess.file_exists("res://coastal.tscn"):
		await capture_coastal()
		return
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	scene = current_scene
	for i in range(3):
		scene.click(Vector2(180, 320))
	for i in range(48):
		if not scene.locked:
			break
		await process_frame
	if scene.locked or not scene.pending():
		fail("Scene did not reach playable map")
		return
	var start = scene.unit("aren").cell
	scene.click(scene.center(start))
	if scene.selected != "aren":
		fail("Aren selection failed")
		return
	if not await capture("selected.png"):
		fail("Selection capture failed")
		return
	scene.click(scene.center(Vector2i(6, 3)))
	for i in range(36):
		if not await capture("walk-%03d.png" % i):
			fail("Movement frame capture failed")
			return
	if scene.locked or scene.unit("aren").cell != Vector2i(6, 3):
		fail("Aren did not arrive at the bridge")
		return
	if not await capture("arrived.png"):
		fail("Arrival capture failed")
		return
	scene.click(Vector2(530, 252))
	await process_frame
	# Identical pointer input on baseline and candidate; baseline stays at its page.
	var edge := InputEventMouseMotion.new()
	edge.position = Vector2(453, 180)
	scene._unhandled_input(edge)
	for i in range(36):
		if not await capture("move-%03d.png" % i):
			fail("Scroll capture failed")
			return
	if scene.has_method("pan_map") and scene.offset <= 0:
		fail("Cursor edge did not scroll the map")
		return
	print("CAPTURE_OK: movement regression and real pointer edge scroll; 36 comparison frames at 24 fps")
	quit(0)


func capture_coastal():
	change_scene_to_file("res://coastal.tscn")
	await process_frame
	await process_frame
	scene=current_scene
	if not await capture("opening.png"):
		fail("Opening capture failed")
		return
	for i in 3: scene.click(Vector2(300,320))
	if not await capture("dock.png"):
		fail("Dock capture failed")
		return
	scene.command("menu")
	scene.command("settings")
	if not await capture("settings.png"):
		fail("Preferences capture failed")
		return
	scene.cancel()
	scene.cancel()
	scene.click(scene.center(scene.game.unit_snapshot("aren").cell))
	if scene.selected!="aren" or not await capture("selected.png"):
		fail("Coastal selection failed")
		return
	scene.command("profile")
	for j in 5:
		scene.command("tab:"+str(j))
		if not await capture("sheet-%d.png"%j):
			fail("Dossier")
			return
	scene.cancel()
	scene.click(scene.center(Vector2i(9,12)))
	for i in 36:
		if not await capture("walk-%03d.png"%i):
			fail("Coastal move capture failed")
			return
	if scene.locked or scene.mode!="action" or not await capture("arrived.png"):
		fail("Coastal arrival failed")
		return
	scene.command("visit")
	if not await capture("visit.png"):
		fail("Visit capture failed")
		return
	scene.click(Vector2(300,320))
	var edge:=InputEventMouseMotion.new()
	edge.position=Vector2(635,180)
	scene._unhandled_input(edge)
	for i in 36:
		if not await capture("move-%03d.png"%i):
			fail("Coastal scroll failed")
			return
	if scene.camera.x<100:
		fail("Smooth horizontal camera failed")
		return
	var drag:=InputEventScreenTouch.new()
	drag.position=Vector2(310,180)
	drag.pressed=true
	scene._unhandled_input(drag)
	var motion:=InputEventScreenDrag.new()
	motion.position=Vector2(310,42)
	scene._unhandled_input(motion)
	drag.position=motion.position
	drag.pressed=false
	scene._unhandled_input(drag)
	for i in 24: await process_frame
	if scene.camera.y<350 or not await capture("touch-pan.png"):
		fail("Vertical touch pan failed")
		return
	# Run the real command menu, then record a committed exchange.
	scene.reset()
	scene.lines.clear()
	scene.command("menu")
	scene.command("roster")
	for i in 6:
		if not await capture("reserve-%d.png"%i):
			fail("Reserve portrait")
			return
		scene.command("next")
	scene.command("enlist")
	scene.select_unit("aren")
	await scene.move_to(Vector2i(10,13))
	scene.command("item")
	if not await capture("equipment.png"):
		fail("Equipment camera")
		return
	scene.cancel()
	scene.command("skill")
	if not await capture("arms.png"):
		fail("Armory")
		return
	scene.command("weapon:silver_sword")
	scene.click(scene.center(scene.game.unit_snapshot("shade01").cell))
	if scene.mode!="forecast" or not await capture("prediction.png"):
		fail("Forecast")
		return
	scene.command("confirm")
	for i in 192:
		if not await capture("duel-%03d.jpg"%i):
			fail("Combat frame")
			return
	while scene.locked: await process_frame
	if scene.game.unit_snapshot("shade01").hp>=23:
		fail("Expected wolf strike")
		return
	# Hold enemy phases only to prepare the initial shooting positions. Use
	# actual paths and a legal skill exchange on the bridge. The full AI is
	# tested separately in test_coastal_playthrough and test_coastal_chase.
	scene.reset()
	scene.lines.clear()
	scene.command("menu")
	scene.command("roster")
	for i in 2: scene.command("next")
	scene.command("enlist")
	for step in 4:
		scene.select_unit("lyra")
		await scene.move_to(Vector2i([12,19,26,33][step],14))
		scene.command("wait")
		scene.game.end_phase("player")
		scene.game.end_phase("enemy")
	scene.locked=true
	scene.reveal_chase()
	for i in 84:
		if not await capture("pursuit-%03d.jpg"%i):
			fail("Turn-five chase")
			return
	while scene.chase_intro: await process_frame
	scene.locked=false
	scene.lines.clear()
	if not await capture("choice.png"):
		fail("Turn-five offer")
		return
	scene.command("accept")
	scene.lines.clear()
	scene.focus(Vector2i(31,14))
	for i in 20: await process_frame
	if not await capture("bridge.png"):
		fail("Bridge")
		return
	scene.perform_attack("lyra","captain","gust")
	if scene.battle.is_empty():
		fail("Mounted leader battle")
		return
	for i in 104:
		if not await capture("captain-%03d.jpg"%i):
			fail("Commander")
			return
	while scene.locked: await process_frame
	scene.reset()
	scene.lines.clear()
	scene.command("atlas")
	if not await capture("atlas.png"):
		fail("Tactical atlas")
		return
	scene.cancel()
	scene.select_unit("aren")
	await scene.move_to(Vector2i(7,14))
	scene.command("trade")
	if not await capture("trade.png"):
		fail("Supply transfer")
		return
	# Fixed encounter fixtures. Each pair stands on a legal adjacent pair of
	# tiles and actually resolves the attack. The background is never overridden.
	var points:=[Vector2i(5,15),Vector2i(5,8),Vector2i(11,13),Vector2i(25,14),Vector2i(14,5),Vector2i(21,9),Vector2i(32,14),Vector2i(24,3)]
	for j in points.size():
		scene.reset()
		scene.lines.clear()
		var cell:Vector2i=points[j]
		scene.game._units.aren.cell=cell+Vector2i.RIGHT
		scene.game._units.shade01.cell=cell
		scene.perform_attack("aren","shade01","crescent")
		if scene.battle.is_empty() or int(scene.battle.places[1][7])!=j:
			fail("Bad scenery at "+str(cell))
			return
		for tick in 23: await process_frame
		if not await capture("stage-%d.png"%j):
			fail("Backdrop")
			return
		scene.skip_exchange=true
		scene.playback.set_speed_scale(65.0)
		while scene.locked: await process_frame
	scene.reset()
	scene.lines.clear()
	for i in 4:
		scene.game.end_phase("player")
		scene.game.end_phase("enemy")
	scene.command("accept")
	scene.lines.clear()
	scene.focus(Vector2i(25,14))
	for i in 17: await process_frame
	scene.enemy_turn()
	for i in 50:
		if not await capture("allies-%03d.jpg"%i):
			fail("Ally order")
			return
	while scene.locked: await process_frame
	# Baseline checkouts receive the same capture script. Only candidates
	# with the coastal seal adapter can display this optional ceremony.
	if scene.game.has_method("can_ascend"):
		for who in ["aren","lia","neri"]:
			scene.reset()
			scene.lines.clear()
			scene.full_fx=true
			scene.game._units.aren.cell=Vector2i(18,20)
			scene.game.visit("aren")
			scene.game.end_phase("player")
			scene.game.end_phase("enemy")
			scene.game.Progress.award(scene.game._units[who],100)
			scene.select_unit(who)
			await scene.move_to(scene.game.unit_snapshot(who).cell)
			scene.command("item")
			scene.command("ascend")
			if not await capture("seal-"+who+".png"):
				fail("Seal card")
				return
			scene.command("ascend_confirm")
			if scene.ritual.id!=who:
				fail("Promotion failed")
				return
			for tick in 103:
				if not await capture("seal-%s-%03d.jpg"%[who,tick]):
					fail("Promotion frame")
					return
			scene.click(Vector2(120,304))
		print("CAPTURE_OK: three coastal promotions")
	print("CAPTURE_OK: eight stages, separate ally activations, supply trade and loadout")
	print("CAPTURE_OK: eastern pursuit, commander and settings")
	print("CAPTURE_OK: harbor recruits, equipment and real sword exchange")
	print("CAPTURE_OK: real coastal opening, select, move, visit, smooth edge scroll and touch drag")
	quit(0)
