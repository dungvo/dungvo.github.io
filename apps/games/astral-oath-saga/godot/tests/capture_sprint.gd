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
	return image.save_png(output_dir.path_join(filename)) == OK

func fail(message: String):
	push_error(message)
	quit(1)

func run():
	output_dir = OS.get_environment("AOS_CAPTURE_DIR")
	if output_dir.is_empty() or not DirAccess.dir_exists_absolute(output_dir):
		fail("Missing capture output folder")
		return
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	scene = current_scene
	if not await capture("intro.png"):
		fail("Intro capture failed")
		return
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
		if not await capture("move-%03d.png" % i):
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
	scene.click(scene.center(scene.unit("neri").cell))
	scene.click(scene.center(Vector2i(4,6)))
	await process_frame
	while scene.locked:
		await process_frame
	scene.click(Vector2(528,250))
	scene.click(Vector2(526,298))
	var frames=0
	for frame in 360:
		await process_frame
		if scene.fight:
			await RenderingServer.frame_post_draw
			var img=root.get_texture().get_image()
			if img.save_jpg(output_dir.path_join("duel-%03d.jpg"%frames),.92)!=OK:
				fail("Duel frame failed")
				return
			frames+=1
		elif frames>0:
			break
	if frames<24:
		fail("Missing real encounter")
		return
	if FileAccess.file_exists("res://tests/arc_driver.gd"):
		while scene.locked or scene.game.phase=="enemy":
			await process_frame
		change_scene_to_file("res://main.tscn")
		await process_frame
		await process_frame
		var d=load("res://tests/arc_driver.gd").new()
		if not await d.play(current_scene,output_dir):
			fail("Story capture failed")
			return
		Engine.time_scale=1
		await create_timer(.6).timeout
	print("CAPTURE_OK: actual Aren selection and bridge movement; 36 frames at 24 fps")
	quit(0)
