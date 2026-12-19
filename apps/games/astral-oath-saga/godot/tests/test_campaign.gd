extends SceneTree
const Driver = preload("res://tests/arc_driver.gd")

func _initialize():
	run.call_deferred()

func run():
	for route in [true,false]:
		change_scene_to_file("res://main.tscn")
		await process_frame
		await process_frame
		var d=Driver.new()
		d.north=route
		d.trace=true
		if not await d.play(current_scene):
			quit(1)
			return
	Engine.time_scale=1
	await create_timer(.6).timeout
	print("Campaign runs complete")
	quit(0)
