extends Node2D
const Data = preload("res://coastal_data.gd")
const Rules = preload("res://coastal_turns.gd")
const Characters = preload("res://character_art.gd")
const LANDSCAPE = preload("res://assets/bensuong.webp")
const Presentation = preload("res://harbor_ui.gd")
const CAST = Presentation.CAST
const Atlas = preload("res://harbor_art.gd")
const Weather=preload("res://harbor_weather.gd")
const Duel = preload("res://harbor_duel.gd")
var hud: Presentation
var recruit_index:=0
var reserve := Data.reserves()
var playback: Tween
var skip_exchange:=false
var notice_time:=0.0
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
var active_touch: Variant = null
var cancel_listener: JavaScriptObject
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
var steps := {}

func _ready():
	if OS.has_feature("web"):
		cancel_listener = JavaScriptBridge.create_callback(_web_cancel)
		JavaScriptBridge.get_interface("window").addEventListener("touchcancel",cancel_listener,true)
	homes = Data.read().houses
	hud=Presentation.new(self)
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	reset()
func reset():
	_release_pointer()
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
	notice_time=0.0
	buttons.clear()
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
	if game.can_advance() and not victory_saved:
		victory_saved=true
		save_game()
	if not locked and lines.is_empty() and game.mission_result().mission_result=="pending" and game.branch!="offered" and mode in ["select","move","target","inspect"]:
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
func _release_pointer():
	active_touch = null
	pressed = false
	dragging = false

func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_release_pointer()
		pointer = Vector2(-100,-100)

# Godot 4.4.1 Web translates touchcancel into a normal release. Capture the
# cancellation before the engine handles it so an interrupted tap cannot act.
func _web_cancel(args: Array):
	if active_touch == null: return
	var changed = args[0].changedTouches
	for i in int(changed.length):
		if int(changed[i].identifier) == active_touch:
			_release_pointer()
			return

func _exit_tree():
	if cancel_listener != null:
		JavaScriptBridge.get_interface("window").removeEventListener("touchcancel",cancel_listener,true)
		cancel_listener = null

func _begin_pointer(pos: Vector2):
	pressed = true
	dragging = false
	drag_start = pos
	drag_camera = goal_camera

func _drag_pointer(pos: Vector2, threshold: float):
	if not pressed or (not dragging and pos.distance_to(drag_start)<=threshold):
		return
	dragging = true
	if lines.is_empty() and game.branch!="offered" and mode in ["select","move","target","inspect"]:
		goal_camera = clamp_cam(drag_camera+drag_start-pos)

func _end_pointer(pos: Vector2, canceled: bool):
	var activate := pressed and not dragging and not canceled
	_release_pointer()
	if activate: click(pos)

func _unhandled_input(event):
	if locked:
		if not battle.is_empty() and (event is InputEventScreenTouch or event is InputEventMouseButton) and event.pressed:
			if Rect2(496,291,144,69).has_point(event.position):
				skip_exchange=true
				if playback: playback.set_speed_scale(30.0)
		_release_pointer()
		return
	if event is InputEventScreenTouch:
		pointer = Vector2(-100,-100)
		# On Web this is Touch.identifier, not a zero-based finger slot.
		if event.pressed and not event.canceled:
			if pressed: return
			active_touch = event.index
			_begin_pointer(event.position)
		elif active_touch == event.index:
			_end_pointer(event.position,event.canceled)
	elif event is InputEventScreenDrag:
		if active_touch == event.index:
			_drag_pointer(event.position,10.0)
	elif event is InputEventMouseMotion:
		if active_touch != null: return
		pointer = event.position
		_drag_pointer(pointer,12.0)
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if active_touch != null: return
		if event.pressed:
			_begin_pointer(event.position)
		else:
			_end_pointer(event.position,event.canceled)
	elif event is InputEventKey and event.pressed and not event.echo and not locked:
		var d:=Vector2i.ZERO
		match event.keycode:
			KEY_LEFT: d=Vector2i.LEFT
			KEY_RIGHT: d=Vector2i.RIGHT
			KEY_UP: d=Vector2i.UP
			KEY_DOWN: d=Vector2i.DOWN
			KEY_ESCAPE: cancel()
			KEY_ENTER: click(center(cursor))
		if d!=Vector2i.ZERO and mode in ["select","move","target","inspect"] and lines.is_empty():
			cursor=(cursor+d).clamp(Vector2i.ZERO,Data.SIZE-Vector2i.ONE)
			var p:=center(cursor)
			if not Rect2(64,TOP+48,512,VIEW.y-96).has_point(p): focus(cursor)
func unit_at(c: Vector2i) -> String:
	for id in game.ids():
		var u:=game.unit_snapshot(id)
		if u.hp>0 and u.cell==c: return id
	return ""
func select_unit(id: String):
	var available:=game.movement(id)
	if not available.is_empty():
		options=available
		cursor=game.unit_snapshot(id).cell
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
			var action:String=b.action
			buttons.clear()
			command(action)
			return
	if game.branch=="offered" or game.mission_result().mission_result!="pending": return
	if not Rect2(0,44,640,250).has_point(p) or not mode in ["select","move","target","inspect"]: return
	cursor=world_cell(p)
	var id:=unit_at(cursor)
	if mode in ["inspect","select"]:
		var close:=mode=="inspect" and id==selected
		if mode=="inspect": clear_selection()
		if close: return
		var risk:Dictionary=game.threat(id)
		if not risk.is_empty():
			selected=id
			mode="inspect"
			options=risk
			return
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
	await animate_route(selected,result.path,.105)
	game.finish_animation(result.animation_id)
	locked=false
	options={}
	mode="action"
	notice="Chọn hành động."
func cancel():
	if mode=="roster":
		mode="select"
		return
	if mode=="menu":
		mode="select"
		return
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
		"menu": mode="menu"
		"roster":
			recruit_index=0
			mode="roster"
		"previous","next":
			recruit_index=posmod(recruit_index+(1 if action=="next" else -1),reserve.size())
		"enlist":
			var ally: String=reserve.keys()[recruit_index]
			if mode=="roster" and game.enlist(ally):
				mode="select"
				focus(game.unit_snapshot(ally).cell)
				notice=reserve[ally].name+" đã tới bến!"
				notice_time=clock+3
		"tonic","manual":
			if game.use_supply(selected,action):
				notice="+1 lượt kỹ năng" if action=="tonic" else "+40 EXP"
				notice_time=clock+3
				clear_selection()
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
				lines=["Maerin: Ta là Maerin. Ilyra và ta sẽ chiến đấu cùng các bạn!"]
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
				lines=["Aren: Đến cạnh họ để cứu. Coi chừng xạ thủ và hai quái thú sau cầu!"]
			else:
				focus(game.unit_snapshot("golem").cell)
				lines=["Lia: Thạch vệ và Kỵ sĩ sương đang tràn vào làng. Đừng để chúng hợp sức!"]
		"retry": reset()
		"save":
			if mode=="menu": mode="select"
			save_game()
		"load": load_game()
		_:
			if action.begins_with("unit:"):
				var id:=action.substr(5)
				select_unit(id)
				focus(game.unit_snapshot(id).cell)
			elif action.begins_with("equip:"):
				game.equip_item(selected,action.substr(6))
				mode="action"
func save_game():
	var s:=game.save_snapshot()
	if s.is_empty(): return
	var f:=FileAccess.open(SAVE,FileAccess.WRITE)
	if f:
		f.store_var(s)
		f.close()
		notice="Đã lưu hành trình."
	else: notice="Không thể lưu trận."
	notice_time=clock+2.6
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
			notice_time=clock+2.6
func perform_attack(a: String,b: String,s: String):
	var ua:=game.unit_snapshot(a)
	var ub:=game.unit_snapshot(b)
	var exchange:=game.attack(a,b,s)
	if exchange.is_empty(): return
	locked=true
	clear_selection()
	focus(game.unit_snapshot(b).cell)
	var pair: Array=[ua,ub] if ua.side=="player" else [ub,ua]
	skip_exchange=false
	for ev in exchange.events:
		var idx:=0 if (a if ev.side=="attacker" else b)==pair[0].id else 1
		battle={"pair":pair,"event":ev,"index":idx,"beat":0.0,"distance":dist(ua.cell,ub.cell),"bridge":maxi(ua.cell.x,ub.cell.x)>=24}
		playback=create_tween()
		if skip_exchange: playback.set_speed_scale(30.0)
		playback.tween_method(func(v): battle.beat=v,0.0,1.0,1.55 if ev.skill_id!="" or pair[idx].get("boss",false) else 1.18)
		await playback.finished
		pair[1-idx].hp=ev.target_hp
	playback=null
	battle={}
	game.finish_animation(exchange.animation_id)
	for gain in exchange.progression_events:
		notice_time=clock+3.0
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
			if absi(dist(c,victim.cell)-int(u.min_range))<absi(dist(dest,victim.cell)-int(u.min_range)): dest=c
		if dest!=u.cell:
			var m:=game.move_unit(id,dest)
			if not m.is_empty():
				await animate_route(id,m.path,.07)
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

func animate_route(id:String,path:Array,seconds:float):
	actors[id]=Vector2(path[0])*TILE
	if not Rect2(50,70,540,200).has_point(center(path[-1])): focus(path[-1])
	var steps_per_tile:float={"rian":.74,"borin":1.32,"drake":.84,"golem":1.45,"kiet":.76}.get(id,1.0)
	for i in range(1,path.size()):
		steps[id]=path[i]-path[i-1]
		var tween:=create_tween()
		tween.tween_method(func(v): actors[id]=v,actors[id],Vector2(path[i])*TILE,seconds*steps_per_tile)
		await tween.finished
	actors.erase(id)
	steps.erase(id)

func family(id:String)->String:
	if id.begins_with("hunter"): return "guard" if id=="hunter01" else "archer"
	if id=="maerin":return "aren"
	if id=="ilyra":return "neri"
	return id

func markers():
	for h in homes:
		if game.visited.has(h.id): continue
		var p:=center(Data.cell(h.cell))
		if h.type=="house":
			draw_set_transform(p,0,Vector2(1,.45))
			draw_circle(Vector2.ZERO,12,Color("462905d9"))
			draw_arc(Vector2.ZERO,11,0,TAU,32,GOLD,1.8,true)
			draw_set_transform(Vector2.ZERO)
			p.y-=7+sin(clock*3)*2
			hud.diamond(p,8,Color("553621"))
			hud.diamond(p,6,GOLD)
			hud.diamond(p,2.5,Color("743824"))
		elif h.type=="chest":
			draw_rect(Rect2(p-Vector2(11,8),Vector2(22,17)),Color("412425"))
			draw_rect(Rect2(p-Vector2(9,6),Vector2(18,13)),Color("a44c26"))
			for i in [-7,5]: draw_rect(Rect2(p+Vector2(i,-6),Vector2(2,13)),GOLD)
			draw_line(p-Vector2(10,0),p+Vector2(10,0),GOLD,2)
			hud.diamond(p,4,Color("653326"))
			hud.diamond(p,2,GOLD)
		else:
			draw_circle(p,14,Color("674d2e"))
			draw_circle(p,12,Color("163346"))
			draw_texture_rect_region(CAST,Rect2(p-Vector2(11,11),Vector2(22,22)),Rect2(23,36,470,470))
			hud.diamond(p-Vector2(0,17),4,GOLD)

func shadow(p:Vector2,r:float,color:Color):
	draw_set_transform(p,0,Vector2(1,.36))
	draw_circle(Vector2.ZERO,r,Color(.02,.05,.10,.65))
	draw_arc(Vector2.ZERO,r-1,0,TAU,30,color,2.6,true)
	draw_set_transform(Vector2.ZERO)

func wolf(rect:Rect2,frame:int,tint:Color):
	var src:Rect2=[Rect2(18,552,470,410),Rect2(489,624,491,330),Rect2(997,579,539,365)][frame]
	draw_texture_rect_region(CAST,rect,src,tint)

func draw_unit(u:Dictionary):
	var id:String=u.id
	if u.hp<=0: return
	var p:=center(u.cell)
	var moving:=actors.has(id)
	if moving: p=actors[id]+Vector2(16,16+TOP)-camera
	if not Rect2(-30,-30,700,420).has_point(p): return
	var enemy:bool=u.side=="enemy"
	var tired:bool=not enemy and u.state==Rules.UnitState.SPENT
	var tint:=Color("a4a6b2") if tired else Color.WHITE
	var color:=Presentation.ROSE if enemy else (Color("9ba6b5") if tired else Color("76edff"))
	shadow(p+Vector2(0,10),15,color)
	if Atlas.has(id):
		var side: int=-1 if enemy else 1
		if moving and steps[id].x!=0: side=signi(steps[id].x)
		var rate:=8 if u.get("flying",false) else 13
		var pose:=int(clock*rate)%2 if moving or u.get("flying",false) else 0
		var lift:=absf(sin(clock*rate*PI))*2 if moving else 0.0
		if u.get("flying",false): lift+=3+sin(clock*6)*2
		if moving:
			for j in 3:
				var dust:=p-Vector2(steps[id])*(8+j*4)+Vector2(j,8-j*2)
				draw_circle(dust,1.9-j*.4,Color("b3f5ff90") if u.get("flying",false) else Color("ffe8b476"))
		Atlas.frame(self,id,pose,p+Vector2(0,12-lift),46 if u.get("boss",false) else 36,side,tint)
		if u.get("boss",false):
			hud.diamond(p+Vector2(0,-34),6,GOLD)
			hud.diamond(p+Vector2(0,-34),3,Presentation.ROSE)
	elif id=="shade01":
		draw_set_transform(p,0,Vector2(-1,1))
		wolf(Rect2(-19,-21,38,33),int(moving and sin(clock*22)>0),tint)
		draw_set_transform(Vector2.ZERO)
	else:
		var frame:=0
		var flip:=1
		var bob:=0.0
		if moving:
			bob=absf(sin(clock*25))*2
			if steps[id].y<0: frame=1
			if steps[id].x!=0:
				frame=2+int(clock*12)%2
				flip=signi(steps[id].x)
		draw_set_transform(p,0,Vector2(flip,1))
		draw_texture_rect_region(Characters.MARCH,Rect2(-19,-26-bob,38,38),Characters.map_frame(family(id),frame),tint)
		draw_set_transform(Vector2.ZERO)
	hud.bar(int(p.x)-12,int(p.y)+13,24,3,float(u.hp)/u.max_hp,color)
	if tired:
		draw_circle(p+Vector2(12,-16),6,Presentation.NIGHT)
		draw_polyline(PackedVector2Array([p+Vector2(9,-16),p+Vector2(11,-14),p+Vector2(15,-18)]),CREAM,1.5,true)

func draw_range():
	if mode=="inspect":
		for c in options:
			var v:=center(c)
			if not Rect2(-16,24,672,289).has_point(v): continue
			draw_rect(Rect2(v-Vector2(15.5,15.5),Vector2(31,31)),Color(.83,.07,.1,.24))
			for d in Grid.DIRECTIONS:
				if options.has(c+d): continue
				var a:=Vector2(d)*16
				var b:=a.orthogonal()
				draw_line(v+a+b,v+a-b,Color("ff9b72"),1.6,true)
		return
	if mode=="move" and not locked:
		var stops:Dictionary=options.get("stops",{})
		for c in stops:
			var v:=center(c)
			draw_rect(Rect2(v-Vector2(15.5,15.5),Vector2(31,31)),Color(.01,.57,.91,.38))
			for d in Grid.DIRECTIONS:
				if stops.has(c+d): continue
				var a:=Vector2(d)*16
				var b:=a.orthogonal()
				draw_line(v+a+b,v+a-b,Color("8efaff"),1.6,true)
		var over:=world_cell(pointer) if Rect2(0,45,640,249).has_point(pointer) else cursor
		if stops.has(over):
			var route:=Grid.path(options,game.unit_snapshot(selected).cell,over)
			for i in range(1,route.size()):
				draw_line(center(route[i-1]),center(route[i]),CREAM,2.5,true)
				hud.diamond(center(route[i]),3,GOLD)
	elif mode=="target":
		for id in attack_ids(skill):
			var p:=center(game.unit_snapshot(id).cell)
			draw_rect(Rect2(p-Vector2(16,16),Vector2(32,32)),Color("ff433b77"))
			draw_rect(Rect2(p-Vector2(16,16),Vector2(32,32)),Color("ff9a80"),false,2)

func _draw():
	if game==null or hud==null: return
	buttons.clear()
	if not battle.is_empty():
		Duel.draw(self,battle)
		return
	draw_texture_rect(LANDSCAPE,Rect2(Vector2(0,TOP)-camera,Vector2(Data.SIZE)*TILE),false)
	Weather.draw(self,Vector2(0,TOP)-camera,clock,game.branch)
	draw_range()
	markers()
	if game.branch in ["offered","rescue"] and not game.rescued:
		for row in Data.read().fugitives:
			var p:=center(Vector2i(row[3],row[4]))
			shadow(p+Vector2(0,8),14,Presentation.JADE)
			Atlas.frame(self,row[0],0,p+Vector2(0,11),34,-1)
			hud.diamond(p+Vector2(0,-26),6,GOLD)
	if game.branch=="offered":
		for id in Data.pursuer_ids():
			var troop:Dictionary=Data.pursuers()[id]
			troop.state=0
			draw_unit(troop)
	for id in game.ids(): draw_unit(game.unit_snapshot(id))
	if lines.is_empty() and not locked and game.branch!="offered":
		var p:=center(cursor)
		for dx in [-1,1]:
			for dy in [-1,1]:
				var v:=p+Vector2(dx,dy)*(16+sin(clock*4))
				var pts:=PackedVector2Array([v-Vector2(0,dy*8),v,v-Vector2(dx*8,0)])
				draw_polyline(pts,Presentation.NIGHT,4,true)
				draw_polyline(pts,GOLD,2,true)
	hud.draw()
