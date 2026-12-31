extends SceneTree
const R=preload("res://coastal_turns.gd")
func _initialize():
	run.call_deferred()
func run():
	for early in [false,true]:
		var g:=R.new()
		g._units.aren.cell=Vector2i(18,20)
		g.visit("aren")
		g.Progress.award(g._units.lia,100)
		if early and not g.promote("lia"):
			quit(1)
			return
		for i in 4:
			g.end_phase("player")
			g.end_phase("enemy")
		var snapshot:=g.save_snapshot(true)
		g.choose_rescue(true)
		if not early and not g.promote("lia"):
			quit(2)
			return
		var restored:=R.new()
		if not restored.restore_snapshot(snapshot,true) or not restored.choose_rescue(false):
			quit(3)
			return
		if restored.seals!=int(not early) or restored.unit_snapshot("lia").progression.has("job")!=early or not restored.visit("aren").is_empty():
			quit(4)
			return
		if not early: restored.promote("lia")
		if restored.seals!=0 or restored.promote("lia") or restored.unit_snapshot("lia")["power"]!=g.unit_snapshot("lia")["power"]:
			quit(5)
			return
		print("Turn five rewind, promoted before choice = ",early," PASS")
	quit()
