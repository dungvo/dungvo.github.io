extends SceneTree
const Rules=preload("res://coastal_turns.gd")
const Data=preload("res://coastal_data.gd")
const Art=preload("res://harbor_art.gd")
const Progress=preload("res://progression.gd")
var failures:=0

func check(ok: bool, why: String):
	if not ok:
		printerr("FAIL ",why)
		failures+=1

func _initialize():
	run.call_deferred()

func run():
	var allies:=Data.units(Data.read().heroes,"player")
	allies.merge(Data.fugitives())
	allies.merge(Data.reserves())
	var jobs:={}
	var gear:={}
	var tech:={}
	for u in allies.values():
		jobs[u["class"]]=1
		tech[u.progression.skill]=1
		check(Progress.can_skill(u,u.progression.skill),"valid skill "+u.id)
		for key in Progress.PROFILES[u.loadout].slice(0,2):
			gear[key]=1
			check(Progress.WEAPONS.has(key) and key in Art.ITEM_IDS,"missing gear "+key)
	check(jobs.size()==11 and tech.size()==11 and gear.size()==22,"distinct job, action and item counts")
	for id in Data.reserves():
		var g:=Rules.new()
		check(g.ids().size()==6 and not g.enlist("hunter01"),"opening party")
		check(g.enlist(id) and not g.enlist("rian"),"one reserve "+id)
		var start:Dictionary=g.unit_snapshot(id)
		check(not g.movement(id).is_empty(),"can move "+id)
		var saved:=g.save_snapshot()
		var fresh:=Rules.new()
		check(fresh.restore_snapshot(saved) and fresh.recruit_id()==id and not fresh.enlist("sol"),"saved choice")
		check(start.progression.equipped==fresh.unit_snapshot(id).progression.equipped,"gear saved")
	var game:=Rules.new()
	game._units.aren.cell=Vector2i(8,17)
	check(game.visit("aren").id=="cache","chest")
	game.end_phase("player")
	game.end_phase("enemy")
	check(not game.use_supply("aren","tonic"),"no wasting tonic")
	game._units.aren.progression.charges=0
	check(game.use_supply("aren","tonic") and not game.use_supply("aren","tonic"),"tonic once")
	check(game.unit_snapshot("aren").progression.charges==1,"restored skill")
	for accept in [false,true]:
		var g:=Rules.new()
		for i in 4:
			g.end_phase("player")
			g.end_phase("enemy")
		check(not g.enlist("rian") and g.choose_rescue(accept),"choice gate")
		for boss in Data.boss_ids():
			if not g.ids().has(boss): continue
			var u:=g.unit_snapshot(boss)
			check(u.boss and Art.has(boss),"boss art")
			u.hp=1
			check(Progress.combat_projection(u,"").power==u.power+3,"desperation")
		check(not g.can_advance(),"cannot skip second wave")
	change_scene_to_file("res://coastal.tscn")
	await process_frame
	await process_frame
	var s=current_scene
	s.lines.clear()
	s.command("menu")
	s.command("roster")
	for i in 6:
		await process_frame
		s.command("next")
	s.command("enlist")
	check(s.game.recruit_id()=="rian" and s.mode=="select","roster ui")
	print("ROSTER: ",jobs.size()," classes, ",tech.size()," skills, ",gear.size()," weapons, ",Art.ITEM_IDS.size()," icons, failures ",failures)
	quit(1 if failures else 0)
