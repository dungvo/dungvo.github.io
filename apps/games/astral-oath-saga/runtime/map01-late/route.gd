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
	scene.animate_side=[false,false,false]
	scene.lines.clear()
	for turn in 25:
		if scene.game.mission_result().mission_result!="pending":break
		if scene.game.branch=="offered":
			scene.command("accept" if rescue else "decline")
			scene.lines.clear()
		# Retreat to heal or approach, use skill when possible.
		for id in scene.game.ids():
			var u:Dictionary=scene.game.unit_snapshot(id)
			if u.side!="player" or u.hp<=0 or u.state!=0:continue
			if scene.game.branch=="rescue" and not scene.game.rescued and scene.game.living_runners().size()==2:
				scene.game.wait_unit(id)
				continue
			scene.select_unit(id)
			var dest:Vector2i=u.cell
			var best:float=-999
			var target:=""
			var target_skill:=""
			for cell in scene.options.get("stops",{}):
				var score:float=-999
				var tgt:=""
				var sk:=""
				if rescue and scene.game.branch=="rescue" and not scene.game.rescued and scene.game.living_runners().size()==1:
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
				if score>best:
					best=score
					dest=cell
					target=tgt
					target_skill=sk
			await scene.move_to(dest)
			if scene.game.can_rescue(id) and scene.game.living_runners().size()==1:
				scene.command("rescue")
				print("Rescue ",scene.game.round_number," ",scene.lines)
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
	return scene.game.can_advance() and scene.game.rescued and scene.game.living_runners()==["maerin"] and scene.game.mission_result().story_outcome=="alternate"
func run():
	Engine.time_scale=20
	change_scene_to_file("res://coastal.tscn")
	await process_frame
	await process_frame
	scene=current_scene
	var b:bool=await play(true)
	quit(0 if b else 1)
