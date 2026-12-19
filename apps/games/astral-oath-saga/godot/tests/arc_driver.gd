extends RefCounted
## Reproducible full-scene playthrough. Never modify combat, rewards or RNG.
const Arc = preload("res://campaign.gd")
var s
var tree
var failed := false
var out := ""
var north := true
var trace := false
var first := {}

func check(value, msg):
	if not value:
		failed=true
		push_error("Campaign: "+str(msg))

func settle():
	await tree.process_frame
	while s.locked:
		await tree.process_frame
	await tree.process_frame

func shot(name):
	if out.is_empty(): return
	await tree.process_frame
	await RenderingServer.frame_post_draw
	var pic=tree.root.get_texture().get_image()
	check(pic.save_jpg(out.path_join(name+".jpg"),.94)==OK,"image "+name)

func dismiss():
	while s.lines and not s.camp:
		s.click(Vector2(200,320))
		await settle()

func act(id,x,y,target=""):
	if failed or not s.pending(): return
	var u=s.unit(id)
	var dest=Vector2i(x,y)
	check(s.game.movement(id).get("stops",{}).has(dest),[id,u.cell,dest,"unreachable"])
	if failed: return
	s.click(s.center(u.cell))
	s.click(s.center(dest))
	await settle()
	if target!="":
		s.click(s.center(s.unit(target).cell))
		check(s.target==target,[id,dest,"invalid attack",target])
	if trace: print(" ",id," ",dest," ",target)
	s.click(Vector2(530,252))
	await settle()

func end():
	if failed or not s.pending(): return
	var r=s.game.round_number
	s.click(Vector2(530,300))
	await settle()
	check(not s.pending() or (s.game.phase=="player" and s.game.round_number==r+1),"phase")

func approach(id,dest,avoid_boss=false,engage=true):
	if failed or not s.pending(): return
	var u=s.unit(id)
	if not u or u.hp<=0: return
	var moves=s.game.movement(id)
	if not moves: return
	var best=10000
	var landing=u.cell
	var foe=""
	for cell in moves.stops:
		if s.game.stage==2 and id!="neri" and cell==Arc.COTTAGE: continue
		if s.game.stage==4 and id!="aren" and cell in Arc.FLAGS: continue
		if s.game.stage==5 and id!="neri" and cell==Arc.BELL: continue
		var gap=(cell-dest).abs()
		var score=(gap.x+gap.y)*15+moves.stops[cell]
		var candidate=""
		if engage:
			for who in s.roster_ids:
				var v=s.unit(who)
				if v.side!="enemy" or v.hp<=0 or v.get("hidden",false) or (avoid_boss and who=="doan"): continue
				var d=(cell-v.cell).abs()
				if d.x+d.y==u.min_range:
					candidate=who
					score-=30
					if who=="doan": score-=45
					break
		if cell==dest and not occupied(dest): score-=100
		if score<best:
			best=score
			landing=cell
			foe=candidate
	await act(id,landing.x,landing.y,foe)

func occupied(dest):
	return s.at(dest)!=""

func bridge():
	await dismiss()
	await act("aren",6,3)
	await act("neri",4,6)
	await end()
	await act("aren",6,3,"guard")
	s.click(Vector2(530,250))
	await dismiss()
	await act("neri",9,6)
	await end()
	s.click(s.center(s.unit("aren").cell))
	s.click(Vector2(530,210))
	s.click(Vector2(200,300))
	s.click(Vector2(180,320))
	s.click(Vector2(180,320))
	s.click(Vector2(530,250))
	s.click(Vector2(66,16))
	for x in [14,19,21]:
		await act("neri",x,6)
		await end()
	check(s.game.can_advance() and s.saved,"M1 cleared")
	first=s.record.duplicate(true)

func advance(n):
	check(s.game.can_advance() and s.saved,["completion",n-1,s.game.mission_result()])
	if failed:return
	var disk=s.Chapter.read_record()
	check(disk.get("stage",0)==n-1 and disk.gold==s.record.gold,"reload")
	await dismiss()
	await shot("camp-%02d"%(n-1))
	s.click(Vector2(450,305))
	await settle()
	check(s.game.stage==n and s.pending(),["transition",n])
	if failed:return
	check(s.game.gold()==disk.gold and s.game.seals==disk.seals,"treasury")
	for id in disk.team:
		if disk.team[id].hp<=0:
			check(not s.unit(id),"casualty redeployed")
			continue
		var p=s.unit(id).progression
		var old=disk.team[id].progression
		check(p.level==old.level and p.xp==old.xp and p.weapons==old.weapons and p.get("job")==old.get("job"),"progression "+id)
	await shot("story-%02d"%n)
	await dismiss()
	await shot("map-%02d"%n)

func battle(n):
	await advance(n)
	if failed:return
	for turn in 10:
		if not s.pending() or failed: break
		if trace: print("M",n," T",turn+1)
		match n:
			2:
				await approach("aren",Vector2i(11,4))
				await approach("taro",Arc.CACHE)
				await approach("lia",Vector2i(8,3))
				await approach("neri",Arc.COTTAGE,false,false)
			3:
				if turn==0:
					await approach("taro",Arc.SHELTERS[0])
					await approach("mira",Arc.SHELTERS[1])
				if turn>0: await approach("taro",Arc.KEEP)
				await approach("aren",Arc.SHELTERS[2] if north else Vector2i(5,4))
				await approach("lia",Vector2i(6,3))
			4:
				var flag=Arc.FLAGS[0 if north else 1]
				await approach("aren",flag)
				await approach("lia",flag-Vector2i(2,0))
				await approach("taro",Vector2i(7,4))
			5:
				var pos=Vector2i(10,4)
				if north: await approach("neri",Arc.BELL,true,false)
				else: await approach("taro",Vector2i(5,4))
				await approach("aren",pos,north and s.game.second_phase)
				await approach("maerin",Vector2i(11,5))
				await approach("ilyra",Vector2i(9,4),north and s.game.second_phase)
				await approach("lia",Vector2i(10,3),north and s.game.second_phase)
				if s.game.second_phase and turn<=3: await shot("phase-%02d"%turn)
		await end()
	print("Mission ",n," ",s.game.round_number," ",s.game.mission_result()," flags ",s.record.get("history",{}))
	check(s.game.can_advance() and s.saved,["mission",n,"failed"])
	if n==3: check(s.game.saved_houses()==(3 if north else 2),"house count")
	if n==4: check(s.record.history.get("banner") == ("ilyra" if north else "maerin"),"flag result")
	if n==5:
		check(s.record.history.get("bell")==north and s.record.get("next","")=="","epilogue")
		await shot("ending")
		await dismiss()
		await shot("camp-05")

func play(scene,output=""):
	s=scene
	tree=s.get_tree()
	out=output
	Engine.time_scale=35
	await bridge()
	for n in range(2,6):
		if failed: break
		await battle(n)
	return not failed
