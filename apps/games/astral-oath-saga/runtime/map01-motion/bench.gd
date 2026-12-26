extends SceneTree
var count:=0
func _initialize():
	run.call_deferred()
func record():
	count+=1
func run():
	change_scene_to_file("res://coastal.tscn")
	await process_frame
	await process_frame
	var scene=current_scene
	scene.lines.clear()
	scene.draw.connect(record)
	scene.command("menu")
	for i in 120:await process_frame
	print("menu draw calls in 120 ticks ",count)
	scene.cancel()
	for i in 3:await process_frame
	var start=scene.camera
	scene._begin_pointer(Vector2(260,170))
	scene._drag_pointer(Vector2(160,120),10)
	print("drag error immediately ",scene.goal_camera.distance_to(scene.camera))
	await process_frame
	print("drag error after frame ",scene.goal_camera.distance_to(scene.camera))
	scene._end_pointer(Vector2(160,120),false)
	for i in 15:await process_frame
	print("drag error after 15 frames ",scene.goal_camera.distance_to(scene.camera))
	quit()
