extends SceneTree
const Board = preload("res://coastal_data.gd")
var failures:=0
func _initialize():
	run.call_deferred()
func check(ok:bool,why:String):
	if not ok:
		printerr(why)
		failures+=1

func run():
	change_scene_to_file("res://coastal.tscn")
	await process_frame
	await process_frame
	var s=current_scene
	var costs:=Board.terrain()
	check(costs[Vector2i(32,14)]==1 and costs[Vector2i(32,13)]==0,"bridge/stream")
	for h in Board.read().houses:
		if h.type=="house": check(costs[Board.cell(h.cell)]==1,"door "+h.id)
	for i in 3: s.click(Vector2(300,320))
	s.command("unit:aren")
	check(s.selected=="aren" and s.mode=="move","portrait selection")
	s.select_unit("shade01")
	check(s.options.has("stops") and s.selected=="aren","illegal reselect retains valid movement")
	s.cancel()
	s.command("menu")
	check(s.mode=="menu","open menu")
	s.cancel()
	check(s.mode=="select","close menu")
	s.select_unit("aren")
	await s.move_to(Vector2i(9,12))
	s.command("item")
	check(s.mode=="inventory","inventory")
	s.cancel()
	s.cancel()
	check(s.game.unit_snapshot("aren").cell==Vector2i(6,14),"undo move from inventory")
	print("HARBOR UI: ",failures," failures")
	quit(1 if failures else 0)
