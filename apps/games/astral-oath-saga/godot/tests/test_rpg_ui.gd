extends SceneTree
var scene
var failures := 0
func _initialize():
	Engine.time_scale = 40
	run.call_deferred()

func check(ok: bool, message: String):
	if not ok:
		failures += 1
		push_error(message)

func run():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	scene = current_scene
	while scene.lines:
		scene.click(Vector2(170,320))
	while scene.locked:
		await process_frame
	scene.click(scene.center(scene.unit("aren").cell))
	check(scene.selected == "aren", "select Aren")
	scene.click(Vector2(550, 209))
	check(scene.inventory_open, "inventory opens")
	scene.click(Vector2(250, 155))
	check(scene.unit("aren").progression.equipped == "silver_sword", "equip rare weapon")
	scene.click(Vector2(250, 239))
	check(not scene.inventory_open and scene.chosen_skill == "crescent", "select skill")
	scene.click(Vector2(530, 252))
	check(scene.selected == "" and scene.chosen_skill == "", "wait clears skill")
	check(scene.unit("aren").progression.charges == 2, "wait does not spend skill")
	check(scene.game.gold() == 0, "initial gold")
	print("RPG UI failures: ", failures)
	quit(int(failures > 0))
