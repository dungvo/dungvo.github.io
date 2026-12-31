extends SceneTree
## Web forwards browser touch identifiers. They need not start at zero.
var scene
var failures := 0

func _initialize():
	run.call_deferred()

func check(ok: bool, reason: String):
	if not ok:
		printerr("FAIL ", reason)
		failures += 1

func touch(id: int, pos: Vector2, down: bool, canceled := false):
	var e := InputEventScreenTouch.new()
	e.index = id
	e.position = pos
	e.pressed = down
	e.canceled = canceled
	scene._unhandled_input(e)

func drag(id: int, pos: Vector2):
	var e := InputEventScreenDrag.new()
	e.index = id
	e.position = pos
	scene._unhandled_input(e)

func tap(id: int, pos: Vector2):
	touch(id, pos, true)
	touch(id, pos, false)

func run():
	change_scene_to_file("res://coastal.tscn")
	await process_frame
	await process_frame
	scene = current_scene
	var p := Vector2(300,320)
	var count: int = scene.lines.size()
	touch(7,p,true)
	tap(0,p)
	check(scene.lines.size()==count, "second finger advanced a line")
	touch(7,p,false)
	check(scene.lines.size()==count-1, "nonzero primary did not advance exactly once")
	touch(7,p,false)
	check(scene.lines.size()==count-1, "orphan release advanced dialogue")
	touch(38,p,true)
	touch(38,p,false,true)
	check(scene.lines.size()==count-1, "canceled touch advanced dialogue")
	scene.reset()
	for id in [1, 42, 901]:
		tap(id,p)
	print("After 3 taps with IDs 1, 42, 901: ", scene.lines.size(), " lines left")
	check(scene.lines.is_empty(), "intro stuck")
	if scene.lines.is_empty():
		await process_frame
		await process_frame
		var arena: Vector2 = scene.center(Vector2i(6,14))
		tap(105,arena)
		check(scene.mode=="move" and scene.selected=="aren", "tap did not select Aren")
		var start: Vector2 = scene.goal_camera
		touch(77,arena,true)
		drag(99,Vector2(50,90))
		touch(99,arena,false)
		check(scene.goal_camera==start and scene.pressed, "second finger stole pan")
		drag(77,arena-Vector2(84,61))
		check(scene.camera==scene.goal_camera, "camera lagged behind touch")
		touch(77,arena-Vector2(84,61),false)
		check(scene.goal_camera==start+Vector2(84,61) and scene.mode=="move" and not scene.locked, "drag failed or ended as a move")
		scene.reset()
		touch(111,p,true)
		scene.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		touch(111,p,false)
		check(scene.lines.size()==count, "focus loss did not cancel touch")
		tap(0,p)
		check(scene.lines.size()==count-1, "index zero stopped working")
	print("Coastal touch failures: ", failures)
	quit(1 if failures else 0)
