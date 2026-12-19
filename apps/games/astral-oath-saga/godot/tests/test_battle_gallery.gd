extends SceneTree
const P = preload("res://progression.gd")
var scene
var failures := 0
func _initialize():
	Engine.time_scale = 40
	run.call_deferred()
func check(ok: bool, msg: String):
	if not ok:
		failures += 1
		push_error(msg)
func run():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	scene = current_scene
	while scene.lines:
		scene.click(Vector2(170,320))
	while scene.locked:
		await process_frame
	var original: Dictionary = scene.unit("aren")
	scene.click(Vector2(200,18))
	check(scene.gallery, "gallery opens")
	for i in 7:
		scene.click(Vector2(230,93+i*33))
		await process_frame
		while scene.locked:
			await process_frame
		check(scene.gallery and scene.fight.is_empty(), "gallery returns after preview")
	check(scene.unit("aren") == original and scene.game.gold() == 0, "gallery never changes combat state")
	scene.click(Vector2(480,55))
	check(not scene.gallery,"gallery closes")
	var veteran := original.duplicate(true)
	P.award(veteran,100)
	check(P.battle_passive(veteran) == "", "healthy Aren no passive")
	veteran.hp = 1
	check(P.battle_passive(veteran) == "aren", "low HP passive")
	Engine.time_scale = 1
	await create_timer(.6).timeout
	print("Battle gallery failures: ", failures)
	quit(int(failures > 0))
