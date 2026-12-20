extends Node2D
const Data = preload("res://coastal_data.gd")
const Rules = preload("res://coastal_turns.gd")
const Characters = preload("res://character_art.gd")
const LANDSCAPE = preload("res://assets/valley.webp")
const Progress = preload("res://progression.gd")
const Grid = preload("res://tactical_grid.gd")
const TILE := 32
const VIEW := Vector2(640,264)
const TOP := 36
const INK := Color("182738")
const GOLD := Color("f5d391")
const CREAM := Color("fff1d4")
const SAVE := "user://aos-coastal-v1.save"
var game: Rules
var selected := ""
var options := {}
var mode := "select"
var cursor := Vector2i(6,14)
var camera := Vector2(0, 10*32)
var goal_camera := camera
var pointer := Vector2(-100,-100)
var drag_start := Vector2.ZERO
var drag_camera := Vector2.ZERO
var dragging := false
var pressed := false
var locked := false
var clock := 0.0
var buttons := []
var lines := []
var notice := ""
var target := ""
var skill := ""
var actors := {}
var battle := {}
var font := ThemeDB.fallback_font
var homes := []
var victory_saved := false
var art_map: Texture2D

func _ready():
	homes = Data.read().houses
	build_terrain()
	reset()
func reset():
	game = Rules.new()
	selected = ""
	options = {}
	mode = "select"
	cursor = Vector2i(6,14)
	camera = Vector2(0,10*32)
	goal_camera = camera
	lines = Data.read().opening.duplicate()
	notice = "Chọn một quân xanh để di chuyển."
	battle = {}
	actors.clear()
	locked = false
	victory_saved=false
func center(c: Vector2i) -> Vector2:
	return Vector2(c)*TILE+Vector2(16,16)-camera+Vector2(0,TOP)
func world_cell(p: Vector2) -> Vector2i:
	return Vector2i(((p-Vector2(0,TOP)+camera)/TILE).floor()).clamp(Vector2i.ZERO,Data.SIZE-Vector2i.ONE)
func clamp_cam(v: Vector2) -> Vector2:
	return v.clamp(Vector2.ZERO,Vector2(Data.SIZE)*TILE-VIEW)
func focus(c: Vector2i):
	cursor=c
	goal_camera=clamp_cam(Vector2(c)*TILE-VIEW*.5)
func _process(delta: float):
	clock+=delta
	if game.can_advance() and not victory_saved  :
		victory_saved=true
		save_game()
	if not locked and lines.is_empty() and game.mission_result().mission_result=="pending" and game.branch!="offered":
		if not dragging and not pressed and Rect2(0,TOP,640,VIEW.y).has_point(pointer):
			var direction:=Vector2.ZERO
			if pointer.x<20: direction.x=-1
			if pointer.x>620: direction.x=1
			if pointer.y<TOP+15: direction.y=-1
			if pointer.y>TOP+VIEW.y-15: direction.y=1
			goal_camera=clamp_cam(goal_camera+direction*delta*220)
	camera=camera.lerp(goal_camera,1.0-exp(-delta*15))
	if camera.distance_to(goal_camera)<.25: camera=goal_camera
	queue_redraw()
func _unhandled_input(event):
	if event is InputEventMouseMotion:
		pointer=event.position
		if pressed and pointer.distance_to(drag_start)>12:
			dragging=true
			goal_camera=clamp_cam(drag_camera+drag_start-pointer)
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:
			pressed=true
			drag_start=event.position
			drag_camera=goal_camera
		else:
			pressed=false
			if not dragging: click(event.position)
			dragging=false
	elif event is InputEventScreenTouch:
		if event.index!=0: return
		if event.pressed:
			pressed=true
			drag_start=event.position
			drag_camera=goal_camera
		else:
			pressed=false
			if not dragging: click(event.position)
			dragging=false
	elif event is InputEventScreenDrag and event.index==0:
		if event.position.distance_to(drag_start)>10:
			dragging=true
			goal_camera=clamp_cam(drag_camera+drag_start-event.position)
	elif event is InputEventKey and event.pressed and not event.echo and not locked:
		var d:=Vector2i.ZERO
		match event.keycode:
			KEY_LEFT: d=Vector2i.LEFT
			KEY_RIGHT: d=Vector2i.RIGHT
			KEY_UP: d=Vector2i.UP
			KEY_DOWN: d=Vector2i.DOWN
			KEY_ESCAPE: cancel()
			KEY_ENTER: click(center(cursor))
		if d!=Vector2i.ZERO:
			cursor=(cursor+d).clamp(Vector2i.ZERO,Data.SIZE-Vector2i.ONE)
			var p:=center(cursor)
			if not Rect2(64,TOP+48,512,VIEW.y-96).has_point(p): focus(cursor)
func unit_at(c: Vector2i) -> String:
	for id in game.ids():
		var u:=game.unit_snapshot(id)
		if u.hp>0 and u.cell==c: return id
	return ""
func select_unit(id: String):
	options=game.movement(id)
	if not options.is_empty():
		selected=id
		mode="move"
		notice="Chọn ô sáng để đi. Chạm lại ô hiện tại để ra lệnh."
func click(p: Vector2):
	if locked: return
	if not lines.is_empty():
		lines.pop_front()
		return
	for b in buttons:
		if b.rect.has_point(p):
			command(b.action)
			return
	if game.branch=="offered" or game.mission_result().mission_result!="pending": return
	if not Rect2(0,TOP,640,VIEW.y).has_point(p): return
	cursor=world_cell(p)
	var id:=unit_at(cursor)
	if mode=="target":
		var f:=game.forecast(selected,id,skill)
		if not f.is_empty() and f.attack.legal:
			target=id
			mode="forecast"
		return
	if mode=="move" and options.stops.has(cursor):
		move_to(cursor)
	elif mode in ["move","select"] and not id.is_empty():
		select_unit(id)
func move_to(c: Vector2i):
	var result:=game.move_unit(selected,c)
	if result.is_empty(): return
	locked=true
	var id:=selected
	var path: Array=result.path
	actors[id]=Vector2(path[0])*TILE
	for i in range(1,path.size()):
		var tw:=create_tween()
		tw.tween_method(func(v): actors[id]=v,actors[id],Vector2(path[i])*TILE,.105)
		await tw.finished
	actors.erase(id)
	game.finish_animation(result.animation_id)
	locked=false
	options={}
	mode="action"
	notice="Chọn hành động."
func cancel():
	if locked or selected=="": return
	if mode=="forecast" or mode=="target" or mode=="inventory":
		mode="action"
	elif mode=="action":
		game.cancel_move(selected)
		select_unit(selected)
	else:
		clear_selection()
func clear_selection():
	selected=""
	options={}
	mode="select"
	target=""
	skill=""
func attack_ids(skill_id: String = "") -> Array:
	var ids:= []
	for id in game.ids():
		var f:=game.forecast(selected,id,skill_id)
		if not f.is_empty() and f.attack.legal: ids.append(id)
	return ids
func command(action: String):
	if locked: return
	match action:
		"end": enemy_turn()
		"cancel": cancel()
		"wait":
			if game.wait_unit(selected): clear_selection()
		"visit":
			var h:=game.visit(selected)
			if not h.is_empty():
				lines=[h.dialogue]
				clear_selection()
		"rescue":
			if game.rescue(selected):
				lines=["Hai người: Cảm ơn! Chúng tôi sẽ cùng các bạn chống lại họ."]
				clear_selection()
		"attack","skill":
			skill=game.unit_snapshot(selected).progression.skill if action=="skill" else ""
			mode="target"
			notice="Chọn mục tiêu viền đỏ."
		"confirm": perform_attack(selected,target,skill)
		"item": mode="inventory"
		"heal":
			if game.use_item(selected,"salve"): clear_selection()
		"accept","decline":
			game.choose_rescue(action=="accept")
			if action=="accept":
				focus(Vector2i(24,14))
				lines=["Aren: Không thể bỏ mặc họ. Hãy tiếp cận hai người ở đường phía đông!"]
			else: lines=["Lia: Chúng ta sẽ ở lại bảo vệ làng."]
		"retry": reset()
		"save": save_game()
		"load": load_game()
		_:
			if action.begins_with("equip:"):
				game.equip_item(selected,action.substr(6))
				mode="action"
func save_game():
	var s:=game.save_snapshot()
	if s.is_empty(): return
	var f:=FileAccess.open(SAVE,FileAccess.WRITE)
	if f:
		f.store_var(s)
		notice="Đã lưu hành trình."
func load_game():
	if not FileAccess.file_exists(SAVE): return
	var f:=FileAccess.open(SAVE,FileAccess.READ)
	if not f: return
	var s=f.get_var(false)
	if s is Dictionary:
		var fresh:=Rules.new()
		if fresh.restore_snapshot(s):
			game=fresh
			clear_selection()
			lines=[]
			focus(game.unit_snapshot("aren").cell)
			notice="Đã tải hành trình."
func perform_attack(a: String,b: String,s: String):
	var exchange:=game.attack(a,b,s)
	if exchange.is_empty(): return
	locked=true
	clear_selection()
	focus(game.unit_snapshot(b).cell)
	for ev in exchange.events:
		var src:=a if ev.side=="attacker" else b
		var dst:=b if ev.side=="attacker" else a
		battle={"src":src,"dst":dst,"hit":ev.hit,"damage":ev.damage,"beat":0.0,"hp":ev.target_hp}
		var tw:=create_tween()
		tw.tween_method(func(v): battle.beat=v,0.0,1.0,.65)
		await tw.finished
	battle={}
	game.finish_animation(exchange.animation_id)
	for gain in exchange.progression_events:
		notice="%s +%d EXP%s" % [game.unit_snapshot(gain.id).name,gain.xp_gained," • Lên cấp!" if gain.level_after>gain.level_before else ""]
	locked=false
func enemy_turn():
	if locked or mode not in ["select","move"] or not game.end_phase("player"): return
	clear_selection()
	locked=true
	for id in game.ids():
		if game.mission_result().mission_result!="pending": break
		var u:=game.unit_snapshot(id)
		if u.side!="enemy" or u.hp<=0: continue
		var closest:=""
		var distance:=999
		for ally in game.ids():
			var v:=game.unit_snapshot(ally)
			if v.side=="player" and v.hp>0:
				var dd:=dist(u.cell,v.cell)
				if dd<distance:
					distance=dd
					closest=ally
		if closest=="": continue
		var dest: Vector2i=u.cell
		var stops: Dictionary=game.movement(id).get("stops",{})
		var victim:=game.unit_snapshot(closest)
		for c in stops:
			if dist(c,victim.cell)<dist(dest,victim.cell): dest=c
		if dest!=u.cell:
			var m:=game.move_unit(id,dest)
			if not m.is_empty():
				game.finish_animation(m.animation_id)
		var f:=game.forecast(id,closest)
		if not f.is_empty() and f.attack.legal:
			await perform_attack(id,closest,"")
			locked=true
		else: game.wait_unit(id)
		await get_tree().create_timer(.12).timeout
	if game.mission_result().mission_result=="pending":
		game.end_phase("enemy")
		if game.branch=="offered":
			focus(Vector2i(24,14))
			lines=["Lia: Nhìn kìa! Hai người đang bị truy đuổi bên đường phía đông!","Neri: Cô gái có vẻ kiệt sức. Chúng ta phải quyết định nhanh."]
	locked=false
func dist(a: Vector2i,b: Vector2i)->int:
	return absi(a.x-b.x)+absi(a.y-b.y)
func build_terrain():
	var img:=Image.create(1280,960,false,Image.FORMAT_RGB8)
	var rng:=RandomNumberGenerator.new()
	rng.seed=715
	var atlas:=LANDSCAPE.get_image()
	atlas.convert(Image.FORMAT_RGB8)
	var grass_patches := [Vector2i(65,39),Vector2i(105,121),Vector2i(265,124),Vector2i(299,218),Vector2i(115,217),Vector2i(255,36)]
	var forest_patches := [Vector2i(0,0),Vector2i(352,0),Vector2i(0,256),Vector2i(416,256)]
	var palette={"sea":Color("397d89"),"sand":Color("d7bc80"),"road":Color("bca77c"),"grass":Color("729053"),"forest":Color("4e7248"),"river":Color("397d89"),"bridge":Color("a98358")}
	for y in Data.SIZE.y:
		for x in Data.SIZE.x:
			var c:=Vector2i(x,y)
			var k:=Data.kind(c)
			var base: Color=palette[k]
			var o:=c*32
			img.fill_rect(Rect2i(o,Vector2i(32,32)),base.lightened(rng.randf_range(-.05,.05)))
			for j in 22:
				var p:=o+Vector2i(rng.randi_range(0,27),rng.randi_range(0,30))
				var col:=base.lightened(rng.randf_range(-.13,.16))
				img.fill_rect(Rect2i(p,Vector2i(4 if k in ["sea","river"] else 2,1 if k!="forest" else 2)),col)
			if k=="grass":
				img.blit_rect(atlas,Rect2i(grass_patches[rng.randi_range(0,grass_patches.size()-1)],Vector2i(32,32)),o)
			if k=="forest":
				img.blit_rect(atlas,Rect2i(forest_patches[rng.randi_range(0,forest_patches.size()-1)],Vector2i(32,32)),o)
				continue
			if k=="river":
				img.blit_rect(atlas,Rect2i(204,[36,132,228][y%3],32,32),o)
			if k=="bridge":
				img.blit_rect(atlas,Rect2i(204,96,32,32),o)
			if k=="road":
				# Feather the broad village lanes with textured verge.
				for yy in range(32):
					for xx in range(32):
						var verge:=false
						if xx<3 and Data.kind(c+Vector2i.LEFT) in ["grass","forest"]: verge=true
						if xx>28 and Data.kind(c+Vector2i.RIGHT) in ["grass","forest"]: verge=true
						if yy<3 and Data.kind(c+Vector2i.UP) in ["grass","forest"]: verge=true
						if yy>28 and Data.kind(c+Vector2i.DOWN) in ["grass","forest"]: verge=true
						if verge and rng.randf()<.45:
							img.set_pixelv(o+Vector2i(xx,yy),atlas.get_pixelv(Vector2i(65+xx,39+yy)))
			if k=="sand":
				img.fill_rect(Rect2i(o,Vector2i(2,32)),Color("e6dac0"))
	art_map=ImageTexture.create_from_image(img)
func box(r: Rect2,c: Color=INK):
	draw_rect(r,c)
func label(p: Vector2,s: String,size:int=14,color:Color=CREAM):
	draw_string(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)
func panel(r: Rect2):
	box(r,Color("182635"))
	draw_rect(r,Color("9c8257"),false,1)
func button_at(x:float,y:float,w:float,t:String,action:String):
	var r:=Rect2(x,y,w,28)
	box(r,Color("354c50"))
	draw_rect(r,Color("b19b63"),false,1)
	draw_string(font,Vector2(x,y+19),t,HORIZONTAL_ALIGNMENT_CENTER,w,13,CREAM)
	buttons.append({"rect":r,"action":action})
func family(id:String)->String:
	if id.begins_with("shade"): return "boss"
	if id.begins_with("hunter"): return "guard" if id=="hunter01" else "archer"
	if id=="maerin":return "aren"
	if id=="ilyra":return "neri"
	return id
func draw_home(h: Dictionary):
	var p:=center(Data.cell(h.cell))
	if h.type=="house":
		var wall:=Rect2(p+Vector2(-36,-48),Vector2(72,44))
		box(Rect2(wall.position+Vector2(5,6),wall.size),Color("435a40"))
		box(wall,Color("d0b48b"))
		box(Rect2(wall.position+Vector2(0,0),Vector2(72,8)),Color("a78b67"))
		for i in 6:
			draw_line(wall.position+Vector2(0,10+i*6),wall.position+Vector2(72,10+i*6),Color("bda078"),1)
		for x in [-27,0,27]:
			box(Rect2(p+Vector2(x,-45),Vector2(3,40)),Color("806146"))
		draw_colored_polygon(PackedVector2Array([p+Vector2(-43,-43),p+Vector2(-33,-73),p+Vector2(33,-73),p+Vector2(43,-43)]),Color("88564a"))
		for y in range(-70,-42,5):
			var margin:=int((y+73)*.3)
			draw_line(p+Vector2(-33-margin,y),p+Vector2(33+margin,y),Color("ac7056"),2)
			for x in range(-30,34,8):
				var xx:=x+(3 if y%2==0 else 0)
				draw_line(p+Vector2(xx,y),p+Vector2(xx-1,y+4),Color("69463e"),1)
		box(Rect2(p+Vector2(-7,-25),Vector2(14,22)),Color("493a30"))
		for x in [-26,16]:
			box(Rect2(p+Vector2(x,-34),Vector2(11,12)),Color("413e39"))
			box(Rect2(p+Vector2(x+2,-32),Vector2(7,8)),Color("e8bc65"))
		box(Rect2(p+Vector2(-11,-3),Vector2(22,4)),Color("887c69"))
		box(Rect2(p+Vector2(-13,1),Vector2(26,3)),Color("b3a080"))
		box(Rect2(p+Vector2(22,-71),Vector2(8,14)),Color("76645a"))
		box(Rect2(p+Vector2(20,-73),Vector2(12,3)),Color("aaa098"))
		draw_circle(p+Vector2(0,11),3,Color("88966d") if game.visited.has(h.id) else GOLD)
	elif h.type=="chest":
		box(Rect2(p-Vector2(9,7),Vector2(18,13)),Color("6e452c"))
		box(Rect2(p-Vector2(9,7),Vector2(18,4)),GOLD)
		box(Rect2(p-Vector2(2,2),Vector2(4,5)),Color("d8b25f"))
	else:
		draw_texture_rect_region(Characters.MARCH,Rect2(p-Vector2(16,23),Vector2(32,32)),Characters.map_frame("guard",0),Color("d6b98d"))
func _draw():
	if game==null or art_map==null: return
	buttons.clear()
	draw_texture(art_map,Vector2(0,TOP)-camera)
	# Original boat at the landing, animated sea flecks.
	var boat:=center(Vector2i(3,15))
	var dock:=center(Vector2i(4,15))
	box(Rect2(dock+Vector2(-18,-15),Vector2(55,28)),Color("674e33"))
	for i in 9:
		box(Rect2(dock+Vector2(-16+i*6,-13),Vector2(5,24)),Color("ac8860"))
	for y in range(8,25):
		var shore:=center(Vector2i(Data.shore(y),y))
		draw_line(shore+Vector2(-15,8),shore+Vector2(-9+sin(clock*1.4+y)*3,8),Color(.85,.94,.86,.6),2)
	draw_colored_polygon(PackedVector2Array([boat+Vector2(-30,0),boat+Vector2(27,0),boat+Vector2(17,13),boat+Vector2(-18,13)]),Color("654631"))
	draw_line(boat,boat+Vector2(0,-43),Color("5f4837"),3)
	draw_colored_polygon(PackedVector2Array([boat+Vector2(2,-41),boat+Vector2(2,-3),boat+Vector2(26,-3)]),Color("f5e1ae"))
	for h in homes: draw_home(h)
	if mode=="move":
		for c in options.get("stops",{}):
			var p:=center(c)
			box(Rect2(p-Vector2(15,15),Vector2(30,30)),Color(.2,.65,.85,.35))
			draw_rect(Rect2(p-Vector2(15,15),Vector2(30,30)),Color(.6,.9,1,.6),false,1)
	if mode=="target":
		for id in attack_ids(skill):
			draw_rect(Rect2(center(game.unit_snapshot(id).cell)-Vector2(15,15),Vector2(30,30)),Color("f98670"),false,2)
	if game.branch in ["offered","rescue"] and not game.rescued:
		for row in Data.read().fugitives:
			var p:=center(Vector2i(row[3],row[4]))
			draw_texture_rect_region(Characters.MARCH,Rect2(p-Vector2(16,23),Vector2(32,32)),Characters.map_frame(family(row[0]),0))
			label(p+Vector2(-3,-21),"!",16,GOLD)
	if game.branch=="offered":
		for row in Data.read().pursuers:
			var p:=center(Vector2i(row[3],row[4]))
			draw_texture_rect_region(Characters.MARCH,Rect2(p-Vector2(16,23),Vector2(32,32)),Characters.map_frame(family(row[0]),0),Color("e8acb4"))
	for id in game.ids():
		var u:=game.unit_snapshot(id)
		if u.hp<=0: continue
		var p:=center(u.cell)
		if actors.has(id): p=actors[id]+Vector2(16,16)-camera+Vector2(0,TOP)
		var tint:=Color.WHITE
		if u.side=="enemy": tint=Color("e9b1c6") if id.begins_with("shade") else Color("e9c2a0")
		elif u.state==2: tint=Color("a3abaa")
		if battle.get("src")==id:
			var other:=center(game.unit_snapshot(battle.dst).cell)
			p=p.lerp(other,.55*sin(float(battle.beat)*PI))
		if battle.get("dst")==id and battle.get("hit") and battle.beat>.45 and battle.beat<.65: tint=Color("ff8e81")
		draw_circle(p+Vector2(0,8),11,Color(.1,.15,.12,.5))
		var frame:=1+int(clock*9)%3 if actors.has(id) else 0
		draw_texture_rect_region(Characters.MARCH,Rect2(p-Vector2(16,23),Vector2(32,32)),Characters.map_frame(family(id),frame),tint)
		box(Rect2(p+Vector2(-12,11),Vector2(24,4)),Color("342c30"))
		box(Rect2(p+Vector2(-12,11),Vector2(24.0*u.hp/u.max_hp,4)),Color("78d5bc") if u.side=="player" else Color("ef886f"))
		if battle.get("dst")==id and battle.beat>.45:
			label(p+Vector2(-9,-25),str(battle.damage) if battle.hit else "MISS",16,GOLD)
	draw_rect(Rect2(center(cursor)-Vector2(15,15),Vector2(30,30)),GOLD,false,2)
	# HUD drawn after the world, anchored to viewport.
	box(Rect2(0,0,640,TOP),INK)
	label(Vector2(12,23),"01  •  "+Data.read().title,17,GOLD)
	var cleared:=0
	for id in Data.monster_ids():
		if game.unit_snapshot(id).hp<=0: cleared+=1
	label(Vector2(257,23),"Quái %d/3"%cleared,13,GOLD)
	label(Vector2(365,23),"Lượt %d  |  %s" % [game.round_number,"Đồng minh" if game.phase=="player" else "Địch"],14)
	box(Rect2(0,300,640,60),INK)
	var u:=game.unit_snapshot(selected if selected!="" else unit_at(cursor))
	if not u.is_empty():
		var p: Dictionary=u.get("progression",{})
		label(Vector2(10,317),"%s • %s  HP %d/%d" % [u.name,p.get("job",u["class"]),u.hp,u.max_hp],13)
		if not p.is_empty():
			label(Vector2(10,338),"Lv %d   EXP %d/100" % [p.level,p.xp],12,GOLD)
			box(Rect2(10,344,126,4),Color("4a5963"))
			box(Rect2(10,344,126*p.xp/100.0,4),Color("e3bb70"))
	else:
		label(Vector2(10,320),notice,12)
	if not battle.is_empty():
		draw_duel()
	if locked: return
	if game.mission_result().mission_result!="pending":
		panel(Rect2(110,105,420,134))
		var win:=game.can_advance()
		label(Vector2(136,139),"HOÀN THÀNH MAP 1" if win else "GAME OVER",23,GOLD)
		label(Vector2(136,164),"Map 2 đã mở khóa • "+("Giải cứu thành công" if game.rescued else "Ở lại bảo vệ làng") if win else "Aren đã gục ngã. Hãy thử lại.",14)
		button_at(136,193,120,"Chơi lại","retry")
		if win: button_at(270,193,128,"Lưu chiến dịch","save")
	elif game.branch=="offered" and lines.is_empty():
		panel(Rect2(120,105,400,126))
		label(Vector2(144,140),"Hai người đang gặp nguy hiểm",19,GOLD)
		label(Vector2(144,164),"Giải cứu họ hay tiếp tục bảo vệ làng?",14)
		button_at(144,185,160,"Đi giải cứu","accept")
		button_at(320,185,166,"Ở lại làng","decline")
	elif not lines.is_empty():
		panel(Rect2(14,246,612,100))
		label(Vector2(30,274),lines[0],14)
		label(Vector2(30,323),"Chạm để tiếp tục",12,GOLD)
	elif mode=="forecast":
		var f:=game.forecast(selected,target,skill)
		panel(Rect2(170,108,300,120))
		label(Vector2(190,135),"Dự đoán giao chiến",18,GOLD)
		label(Vector2(190,159),"Sát thương %d • Trúng %d%%" % [f.attack.damage,f.attack.hit],14)
		label(Vector2(190,177),"Phản kích: %d" % f.counter.damage,13)
		button_at(190,190,115,"Tấn công","confirm")
		button_at(320,190,125,"Quay lại","cancel")
	elif mode=="action":
		var acts: Array=[]
		if not attack_ids().is_empty(): acts.append(["Đánh","attack"])
		if not attack_ids(u.progression.skill).is_empty() and int(u.progression.charges)>0: acts.append(["Kỹ năng","skill"])
		if not game.available_visit(selected).is_empty(): acts.append(["Thăm / nói","visit"])
		if game.can_rescue(selected): acts.append(["Giải cứu","rescue"])
		acts.append_array([["Đồ","item"],["Chờ","wait"],["Hủy","cancel"]])
		for i in acts.size(): button_at(240+(i%4)*98,301+int(i/4)*29,94,acts[i][0],acts[i][1])
	elif mode=="inventory":
		panel(Rect2(180,80,280,184))
		label(Vector2(196,106),"Túi đồ • "+u.name,18,GOLD)
		var i:=0
		for id in u.progression.weapons:
			button_at(196,116+i*31,246,"%s (%d)" % [Progress.WEAPONS[id].name,u.progression.weapons[id]],"equip:"+id)
			i+=1
		if u.progression.salves>0 and u.hp<u.max_hp:
			button_at(196,116+i*31,246,"Thuốc x%d" % u.progression.salves,"heal")
		button_at(300,230,142,"Quay lại","cancel")
	elif mode=="target":
		button_at(530,319,100,"Hủy","cancel")
	else:
		button_at(325,319,100,"Kết lượt","end")
		button_at(430,319,95,"Lưu","save")
		button_at(530,319,100,"Tải","load")

func draw_duel():
	var beat:float=battle.beat
	var a:=game.unit_snapshot(battle.src)
	var b:=game.unit_snapshot(battle.dst)
	panel(Rect2(72,52,496,237))
	box(Rect2(78,58,484,225),Color("344d4a"))
	for i in 8:
		box(Rect2(78,58+i*28,484,28),Color(.16+i*.012,.24+i*.012,.26+i*.009))
	draw_line(Vector2(78,235),Vector2(562,235),Color("c1a17a"),2)
	draw_ellipse_shadow(Vector2(207,240))
	draw_ellipse_shadow(Vector2(433,240))
	var travel:=sin(beat*PI)*60 if a.min_range==1 else 0.0
	var pose:=0 if beat<.12 or beat>.86 else (1 if beat<.39 else 2)
	var actor_pos:=Vector2(207+travel,161)
	var defender_pos:=Vector2(433,161)
	draw_texture_rect_region(Characters.DUEL,Rect2(actor_pos-Vector2(112,72),Vector2(224,144)),Characters.pose_region(family(a.id),pose))
	var tint:=Color("ffb5ad") if battle.hit and beat>.48 and beat<.68 else Color.WHITE
	draw_set_transform(defender_pos,0,Vector2(-1,1))
	draw_texture_rect_region(Characters.DUEL,Rect2(-112,-72,224,144),Characters.pose_region(family(b.id),3 if beat>.48 and beat<.75 else 0),tint)
	draw_set_transform(Vector2.ZERO)
	if beat>.35 and beat<.65:
		if a.min_range>1:
			var missile:=actor_pos.lerp(defender_pos,smoothstep(.35,.60,beat))
			draw_line(missile-Vector2(32,0),missile,GOLD,3,true)
		else:
			draw_arc(defender_pos-Vector2(48,0),38,-1.2,1.2,24,GOLD,3,true)
	if beat>.48:
		label(Vector2(408,107),str(battle.damage) if battle.hit else "MISS",24,GOLD)
	label(Vector2(91,82),a.name,15)
	label(Vector2(424,82),b.name,15)
	label(Vector2(91,267),"Giao chiến",14,GOLD)
	label(Vector2(417,267),"HP %d/%d"%[battle.hp,b.max_hp],14)
func draw_ellipse_shadow(p:Vector2):
	draw_set_transform(p,0,Vector2(1,.22))
	draw_circle(Vector2.ZERO,52,Color(.04,.08,.09,.45))
	draw_set_transform(Vector2.ZERO)
