extends SceneTree
var scene
var failed := false
func check(value: bool, message: String):
	if not value:
		failed = true
		push_error(message)
func _initialize():
	run.call_deferred()
func run():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	scene = current_scene
	for i in range(3):
		scene.click(Vector2(180,320))
	check(scene.pending() and not scene.locked and scene.lines.is_empty(), "playable tactical scene")
	var before = scene.unit("aren").cell
	for i in range(24):
		scene.handle_key(KEY_RIGHT)
	check(scene.cursor.x == 21 and scene.offset == 8, "cursor crosses page without switch")
	check(scene.unit("aren").cell == before and scene.game.round_number == 1, "no gameplay mutation")
	for i in range(24):
		scene.handle_key(KEY_LEFT)
	check(scene.cursor.x == 0 and scene.offset == 0, "cursor returns to west")
	scene.click(scene.center(before))
	check(scene.selected == "aren", "selection after scroll")
	var original = scene.options.duplicate(true)
	for i in range(16):
		scene.handle_key(KEY_RIGHT)
	check(scene.selected == "aren" and scene.options == original, "scroll preserves movement range")
	scene.cancel()
	check(scene.selected == "" and scene.unit("aren").cell == before, "cancel preserves position")
	scene.set_view(0)
	scene.setup(false)
	scene.pan_map(1)
	check(scene.offset == 0, "classic map bounded")
	print("Scene cursor integration checks complete")
	quit(1 if failed else 0)
