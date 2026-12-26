extends SceneTree
var draws:=0
func _initialize():
	run.call_deferred()
func record():
	draws+=1
func run():
	change_scene_to_file("res://coastal.tscn")
	await process_frame
	await process_frame
	var scene=current_scene
	scene.lines.clear()
	scene.command("menu")
	for i in 5: await process_frame
	scene.draw.connect(record)
	for i in 120:
		var ev:=InputEventMouseMotion.new()
		ev.position=Vector2(184+i%100,200)
		scene._unhandled_input(ev)
		await process_frame
	await process_frame
	print("Hover menu 120 frames: ",draws)
	if draws!=1:
		quit(1)
		return
	var ev:=InputEventMouseMotion.new()
	ev.position=Vector2(360,260)
	scene._unhandled_input(ev)
	await process_frame
	await process_frame
	if draws!=2:
		quit(2)
		return
	scene.click(ev.position)
	await process_frame
	await process_frame
	quit(0 if scene.mode=="select" and not scene.quiet_panel else 3)
