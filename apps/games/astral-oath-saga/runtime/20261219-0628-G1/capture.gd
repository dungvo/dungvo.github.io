extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	var scene = current_scene
	while scene.locked:
		await process_frame
	scene.click(scene.center(scene.unit("aren").cell))
	scene.set_process(false)
	var folder := OS.get_environment("CAPTURE_FOLDER")
	for i in range(24):
		scene.clock = 1.0 + float(i) / 12.0
		scene.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		if img == null or img.is_empty():
			push_error("No rendered frame")
			quit(1)
			return
		var err = img.save_png(folder + "/frame-%03d.png" % i)
		if err != OK:
			quit(1)
			return
	print("Captured 24 real game frames")
	quit()
