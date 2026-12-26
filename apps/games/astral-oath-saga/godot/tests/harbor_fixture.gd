extends SceneTree
## Only used by tests in an isolated project or Playwright context.
const Rules=preload("res://coastal_turns.gd")

static func crowded(survivor:String):
	var g:=Rules.new()
	for i in 4:
		g.end_phase("player")
		g.end_phase("enemy")
	g.choose_rescue(true)
	g._units.aren.cell=Vector2i(9,12)
	g._units.lia.cell=Vector2i(10,12)
	g._units.shade01.cell=Vector2i(9,13)
	g._units[survivor].cell=Vector2i(8,12)
	var other:Dictionary=g._units["maerin" if survivor=="ilyra" else "ilyra"]
	other.hp=0
	other.state=g.UnitState.DEFEATED
	g.Progress.award(g._units.aren,100)
	g.visited["elder"]=4
	g.seals=1
	return g

func _initialize():
	var args:=OS.get_cmdline_user_args()
	if args.size()!=2:
		quit(1)
		return
	if args[0]=="prepare":
		var f:=FileAccess.open(args[1],FileAccess.WRITE)
		f.store_var(crowded("ilyra").save_snapshot())
		f.close()
		quit()
		return
	var file:=FileAccess.open(args[1],FileAccess.READ)
	var g:=Rules.new()
	if file and g.restore_snapshot(file.get_var(false)):
		var hero:=g.unit_snapshot("aren")
		if g.seals==0 and hero.progression.get("job")=="Tinh Kiếm Sĩ" and hero.state==g.UnitState.SPENT and g.living_runners()==["ilyra"]:
			print("Verified browser save: class, spent action, consumed seal, survivor")
			quit()
			return
	quit(2)
