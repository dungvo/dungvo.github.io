extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	change_scene_to_file("res://coastal.tscn")
	await process_frame
	await process_frame
	var scene=current_scene
	scene.lines=[]
	for turn in 4:
		assert(scene.game.end_phase("player"))
		assert(scene.game.end_phase("enemy"))
	assert(scene.game.save_snapshot().is_empty())
	var before:Dictionary=scene.game.save_snapshot(true)
	assert(not scene.Rules.new().restore_snapshot(before))
	for choice in ["decline","accept"]:
		scene.command(choice)
		assert(scene.game.branch==("declined" if choice=="decline" else "rescue"))
		scene.command("fork")
		assert(scene.game.branch!="offered")
		scene.game._units.aren.hp=0
		scene.game._evaluate_mission(false)
		assert(not scene.game.can_advance())
		scene.command("fork")
		assert(scene.game.save_snapshot(true)==before)
		assert(scene.lines.is_empty() and not scene.locked)
	scene.reset()
	assert(scene.fork_state.is_empty())
	print("Map 1 fork: PASS")
	quit()
