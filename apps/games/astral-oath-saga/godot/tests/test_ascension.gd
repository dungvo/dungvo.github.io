extends SceneTree
var failures := 0
func _initialize():
	run.call_deferred()

func check(ok, msg):
	if not ok:
		failures+=1
		push_error(msg)

func run():
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	var s = current_scene
	var r = s.ritual
	var baseline = s.unit("aren")
	s.click(Vector2(292,32))
	check(r.menu,"preview is reachable during intro")
	for i in 6:
		s.click(r.card(i).get_center())
		check(r.id==r.Order[i] and r.preview,"class preview")
		await process_frame
		s.click(Vector2(540,300))
		check(r.time>=r.READY and r.id!="","skip stays on summary")
		s.click(Vector2(130,300))
		check(r.menu and not r.id,"back to selector")
		check(s.game.seals==0 and s.unit("aren")==baseline and s.game.round_number==1,"read-only previews")
	s.click(Vector2(545,26))
	check(not r.menu and s.lines.size()==3,"intro unchanged")
	for i in 3:
		s.click(Vector2(180,320))
	s.click(Vector2(166,17))
	s.click(Vector2(355,48))
	check(s.gallery and r.menu,"gallery shortcut")
	s.cancel()
	s.cancel()
	# Isolate eligibility from mission routes; recruitment is exercised by test_frontier.
	for id in r.Order:
		var u = s.game._units[id]
		if id=="archer":
			u.side="player"
			s.Progress.initialize(u)
		s.game.seals=1
		check(not s.game.promote(id),"LV1 locked")
		s.Progress.award(u,100)
		var power=u.power
		s.click(s.center(u.cell))
		s.click(Vector2(550,212))
		s.click(Vector2(210,298))
		check(r.id==id and not r.preview and s.game.seals==0,"spend exactly once")
		s.click(Vector2(543,303))
		check(s.selected==id and s.game.phase=="player","intercept end turn")
		s.click(Vector2(135,300))
		check(r.id=="" and not r.menu and u.power==power+s.Progress.CLASSES[id][1],"return to unit")
		s.game.seals=1
		check(not s.game.promote(id) and s.game.seals==1,"repeat rejected")
		s.cancel()
	await create_timer(.6).timeout
	print("Ascension failures: ",failures)
	quit(int(failures>0))
