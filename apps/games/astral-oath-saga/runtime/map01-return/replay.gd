extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	change_scene_to_file("res://coastal.tscn")
	await process_frame
	await process_frame
	Engine.time_scale=12
	var scene=current_scene
	scene.animate_side=[false,false,false]
	scene.walk_speed=2
	scene.lines=[]
	for route in ["accept","decline"]:
		var g=scene.game
		if route=="accept": g.enlist("rian")
		for i in 20:
			if g.branch=="offered":
				scene.command(route)
				scene.lines=[]
			print(route," turn ",g.round_number)
			for id in g.ids():
				var u=g.unit_snapshot(id)
				if u.side!="player" or u.hp<=0 or u.state!=0: continue
				var dest=u.cell
				var best=99999
				var target=""
				for c in g.movement(id).stops:
					var score=abs(c.x-23)+abs(c.y-14)+500
					var foe=""
					for k in g.ids():
						var v=g.display_unit(k)
						if v.hp<=0: continue
						var d=abs(v.cell.x-c.x)+abs(v.cell.y-c.y)
						if v.side=="fugitive" and d==1:
							score=-500
							foe=""
						if v.side!="enemy":continue
						var s=abs(d-u.max_range)*10+v.hp
						if u.min_range<=d and d<=u.max_range: s=-200+v.hp-d
						if s<score:
							score=s
							foe=k
					if score<best:
						best=score
						dest=c
						target=foe
				var m=g.move_unit(id,dest)
				if m: g.finish_animation(m.animation_id)
				if g.can_rescue(id):
					g.rescue(id)
					print("Rescued by ",id)
				elif best<0:
					var tech=u.progression.skill if u.progression.charges>0 else ""
					var a=g.attack(id,target,tech)
					if not a: a=g.attack(id,target)
					if a: g.finish_animation(a.animation_id)
					else: g.wait_unit(id)
				elif g.available_visit(id):g.visit(id)
				else:g.wait_unit(id)
				if g.mission_result().mission_result!="pending":break
			if g.mission_result().mission_result=="pending":
				await scene.enemy_turn()
				scene.lines=[]
			if g.mission_result().mission_result!="pending":break
		print(route," ",g.mission_result()," ",g.can_advance()," ",g.honors())
		if not g.can_advance():quit(1);return
		await process_frame
		await process_frame
		scene.command("fork")
		if scene.game.branch!="offered":quit(2);return
	quit()
