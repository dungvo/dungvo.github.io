extends SceneTree
## Automated player using the scene input/action adapter and real enemy phase.
## No direct changes to HP, round, branch or RNG.
var scene
func _initialize():
	run.call_deferred()
func distance(a:Vector2i,b:Vector2i)->int:
	var d:Vector2i=(a-b).abs()
	return d.x+d.y
func play(rescue:bool):
	scene.reset()
	scene.lines.clear()
	scene.animate_side=[false,false,false]
	scene.game.enlist("rian")
	var promoted:=false
	for turn in 25:
		if scene.game.mission_result().mission_result!="pending":break
		if scene.game.branch=="offered":
			scene.command("accept" if rescue else "decline")
			scene.lines.clear()
		# Retreat to heal or approach, use skill when possible.
		for id in scene.game.ids():
			var u:Dictionary=scene.game.unit_snapshot(id)
			if u.side!="player" or u.hp<=0 or u.state!=0:continue
			scene.select_unit(id)
			var dest:Vector2i=u.cell
			var best:float=-999
			var target:=""
			var target_skill:=""
			for cell in scene.options.get("stops",{}):
				var score:float=-999
				var tgt:=""
				var sk:=""
				if rescue and scene.game.branch=="rescue" and not scene.game.rescued:
					var gap:=mini(distance(cell,scene.game.unit_snapshot("maerin").cell),distance(cell,scene.game.unit_snapshot("ilyra").cell))
					score=20-gap*2
					if gap<=1:score=200
				for foe in scene.game.ids():
					var v:Dictionary=scene.game.unit_snapshot(foe)
					if v.side!="enemy" or v.hp<=0:continue
					var d:=distance(cell,v.cell)
					var val:float=-d
					var legal:bool=d>=u.min_range and d<=u.max_range
					if legal:
						val=50+maxi(0,u.power-v.def)+(20 if v.hp<=u.power-v.def+4 else 0)
						if d>=v.min_range and d<=v.max_range: val-=5
					if val>score:
						score=val
						tgt=foe if legal else ""
						sk=u.progression.skill if legal and u.progression.charges>0 else ""
				if id=="rian" and not scene.game.visited.has("elder"):
					var steps_left:=distance(cell,Vector2i(18,20))
					score=500-steps_left
					tgt=""
					sk=""
				if score>best:
					best=score
					dest=cell
					target=tgt
					target_skill=sk
			await scene.move_to(dest)
			if scene.game.available_visit(id).get("id")=="elder":
				scene.command("visit")
				scene.lines.clear()
				print("Elder: ",id," round ",scene.game.round_number," seals ",scene.game.seals)
			elif scene.game.can_ascend(id):
				scene.command("item")
				scene.command("ascend")
				await process_frame
				await process_frame
				scene.click(Vector2(423,288))
				if scene.ritual.id!=id:
					push_error("Confirm failed")
					return false
				print("Promoted ",id," round ",scene.game.round_number," to ",scene.game.display_unit(id).progression.job)
				promoted=true
				scene.click(Vector2.ZERO)
				scene.click(Vector2.ZERO)
			elif scene.game.can_rescue(id):
				scene.command("rescue")
				scene.lines.clear()
			elif u.hp<=u.max_hp-10 and u.progression.salves>0:
				scene.command("heal")
			elif target!="":
				await scene.perform_attack(id,target,target_skill)
			elif not scene.game.available_visit(id).is_empty():
				scene.command("visit")
				scene.lines.clear()
			else:scene.command("wait")
			if scene.game.can_advance():break
		if scene.game.can_advance():break
		await scene.enemy_turn()
		scene.lines.clear()
		print("ROUND ",scene.game.round_number," branch ",scene.game.branch," hero ",scene.game.unit_snapshot("aren").hp)
	if rescue:
		print("SURVIVORS Maerin ",scene.game.unit_snapshot("maerin").get("hp")," Ilyra ",scene.game.unit_snapshot("ilyra").get("hp"))
	print("RESULT ", rescue," ",scene.game.mission_result()," rescued ",scene.game.rescued)
	return promoted and scene.game.can_advance()
func run():
	Engine.time_scale=20
	change_scene_to_file("res://coastal.tscn")
	await process_frame
	await process_frame
	scene=current_scene
	var a:bool=await play(false)
	var b:bool=await play(true)
	quit(0 if a and b else 1)
