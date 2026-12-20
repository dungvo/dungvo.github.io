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
