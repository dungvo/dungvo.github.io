extends Node2D
const Ascension = preload("res://ascension.gd")
const PAPER = Color("fff7dc")
const NAMES = {"aren":"Aren","lia":"Lia","neri":"Neri"}
var ritual:=Ascension.new()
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
const FieldPanel=preload("res://field_panel.gd")
var panel:FieldPanel
var next_idle:=0.0
var quiet_panel:=false
var prior_low_power:=false
var paint_state:=[]
var cursor_hint:=""
var recruit_index:=0
var reserve := Data.reserves()
var playback: Tween
var skip_exchange:=false
var notice_time:=0.0
const Progress = preload("res://progression.gd")
const Grid = preload("res://tactical_grid.gd")
const TILE_SIZES=[22.0,26.0,32.0]
const PREFS="user://aos-view.cfg"
var tile:=26.0
var zoom_index:=1
var tempo:=0
var walk_speed:=0
var animate_side:=[true,true,true]
var full_fx:=true
var sequence: Tween
var chase_intro:=false
var motion_phase:=0.0
var show_caption:=""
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
var fork_state:Dictionary={}
var steps := {}
var stride:Dictionary={}

func _ready():
	prior_low_power=OS.low_processor_usage_mode
	if OS.has_feature("web"):
		cancel_listener = JavaScriptBridge.create_callback(_web_cancel)
		JavaScriptBridge.get_interface("window").addEventListener("touchcancel",cancel_listener,true)
	var settings:=ConfigFile.new()
	if settings.load(PREFS)==OK:
		walk_speed=clampi(int(settings.get_value("view","walk",0)),0,2)
		for i in 3: animate_side[i]=bool(settings.get_value("view","show"+str(i),true))
		tempo=clampi(int(settings.get_value("view","tempo",0)),0,2)
		full_fx=bool(settings.get_value("view","fx",true))
		zoom_index=clampi(int(settings.get_value("view","zoom",1)),0,2)
	if OS.has_feature("web"):
		# IDBFS may lag by a few frames on rapid edits followed by a refresh.
		# Read only our three bounded presentation values. Game saves stay separate.
		var saved=JavaScriptBridge.eval("(()=>{try{return localStorage.getItem('aos.map1.view.v1')||''}catch(e){return ''}})()")
		if saved is String and saved.length()==3 and saved[0] in ["0","1","2"] and saved[1] in ["0","1","2"] and saved[2] in ["0","1"]:
			zoom_index=int(saved[0])
			tempo=int(saved[1])
			full_fx=saved[2]=="1"
	tile=TILE_SIZES[zoom_index]
	homes = Data.read().houses
	hud=Presentation.new(self)
	ritual.init(self)
	panel=FieldPanel.new(self,hud)
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	reset()
func set_view(which: String):
	if which=="walk": walk_speed=(walk_speed+1)%3
	if which.begins_with("show"):
		var i:=int(which.right(1))
		animate_side[i]=not animate_side[i]
	if which=="tempo": tempo=(tempo+1)%3
	if which=="fx": full_fx=not full_fx
	if which=="zoom":
		var world:Vector2=(camera+VIEW*.5)/tile
		zoom_index=(zoom_index+1)%3
		tile=TILE_SIZES[zoom_index]
		camera=clamp_cam(world*tile-VIEW*.5)
		goal_camera=camera
	var config:=ConfigFile.new()
	config.set_value("view","zoom",zoom_index)
	config.set_value("view","tempo",tempo)
	config.set_value("view","fx",full_fx)
	config.set_value("view","walk",walk_speed)
	for i in 3: config.set_value("view","show"+str(i),animate_side[i])
	config.save(PREFS)
	if OS.has_feature("web"):
		var prefs:="%d%d%d" % [zoom_index,tempo,int(full_fx)]
		JavaScriptBridge.eval("try{localStorage.setItem('aos.map1.view.v1','%s')}catch(e){}" % prefs)

func reset():
	ritual.id=""
	ritual.audio.stop()
	fork_state={}
	_release_pointer()
	panel.reset_choices()
	game = Rules.new()
	selected = ""
	options = {}
	mode = "select"
	cursor = Vector2i(6,14)
	camera = Vector2(0,14.5*tile-143)
	goal_camera = camera
	lines = Data.read().opening.duplicate()
	notice = "Chọn một quân xanh để di chuyển."
	battle = {}
	actors.clear()
	steps.clear()
	stride.clear()
	chase_intro=false
	show_caption=""
	locked = false
	victory_saved=false
	notice_time=0.0
	buttons.clear()
func center(c: Vector2i) -> Vector2:
	return (Vector2(c)+Vector2(.5,.5))*tile-camera+Vector2(0,TOP)
func world_cell(p: Vector2) -> Vector2i:
	return Vector2i(((p-Vector2(0,TOP)+camera)/tile).floor()).clamp(Vector2i.ZERO,Data.SIZE-Vector2i.ONE)
func clamp_cam(v: Vector2) -> Vector2:
	return v.clamp(Vector2.ZERO,Vector2(Data.SIZE)*tile-VIEW)
func focus(c: Vector2i):
	cursor=c
	goal_camera=clamp_cam((Vector2(c)+Vector2(.5,.5))*tile-VIEW*.5)
func _process(delta: float):
	clock+=delta
	if not ritual.id.is_empty():
		if ritual.time<ritual.READY:
			ritual.time=minf(ritual.READY,ritual.time+delta)
			queue_redraw()
		return
	motion_phase+=delta
	if game.can_advance() and not victory_saved:
		victory_saved=true
		save_game("user://aos-coastal-clear.save")
		if not FileAccess.file_exists(SAVE): save_game()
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
	# Idle board animation and static modals do not need a full-rate UI pass.
	# Touch, cursor, animation, targeting and panning always have priority.
	var stamp:=[mode,game.phase,game.faction,locked,lines.size(),notice,selected,cursor,show_caption,notice_time>clock,game.branch,game.mission_result().mission_result]
	if camera!=goal_camera or locked or paint_state!=stamp or next_idle<=clock:
		paint_state=stamp
		var static_panel:bool=mode in ["menu","settings","atlas","profile","inventory","ascend","weapons","trade","forecast","motion","action","roster"] or game.mission_result().mission_result!="pending"
		# Cached canvas commands still cost a full GPU frame unless the renderer
		# can sleep. Keep moving scenes and transitions on the normal cadence.
		quiet_panel=static_panel and not locked and camera==goal_camera
		if OS.has_feature("web"):
			OS.low_processor_usage_mode=prior_low_power or quiet_panel
		next_idle=INF if quiet_panel else clock+.05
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
	if OS.has_feature("web"): OS.low_processor_usage_mode=prior_low_power
	if cancel_listener != null:
		JavaScriptBridge.get_interface("window").removeEventListener("touchcancel",cancel_listener,true)
		cancel_listener = null

func _begin_pointer(pos: Vector2):
	pressed = true
	dragging = false
	drag_start = pos
	drag_camera = camera

func _drag_pointer(pos: Vector2, threshold: float):
	if not pressed or (not dragging and pos.distance_to(drag_start)<=threshold):
		return
	dragging = true
	if ritual.id=="" and lines.is_empty() and game.branch!="offered" and mode in ["select","move","target","inspect"]:
		goal_camera = clamp_cam(drag_camera+drag_start-pos)
		# Direct manipulation must finish at the finger even on a slow frame.
		camera = goal_camera
		queue_redraw()

func _end_pointer(pos: Vector2, canceled: bool):
	var activate := pressed and not dragging and not canceled
	_release_pointer()
	if activate: click(pos)

func _hover_index(at:Vector2) -> int:
	for i in buttons.size():
		if buttons[i].rect.has_point(at): return i
	return -1

func _unhandled_input(event):
	if ritual.id!="" and event is InputEventKey:
		if event.pressed and not event.echo and event.keycode in [KEY_ENTER,KEY_ESCAPE,KEY_SPACE]:
			click(Vector2.ZERO)
		return
	if quiet_panel and event is InputEventMouseMotion and not pressed and active_touch==null:
		var old:=_hover_index(pointer)
		pointer=event.position
		if old==_hover_index(pointer): return
	next_idle=0.0
	if locked:
		if not battle.is_empty() and (event is InputEventScreenTouch or event is InputEventMouseButton) and event.pressed:
			if Rect2(496,291,144,69).has_point(event.position):
				skip_exchange=true
				if playback: playback.set_speed_scale(65.0)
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
		var u:=game.display_unit(id)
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
	next_idle=0.0
	if ritual.id!="":
		ritual.click(p)
		queue_redraw()
		return
	if locked: return
	if not lines.is_empty():
		lines.pop_front()
		return
	for b in buttons:
		if b.rect.has_point(p):
			var action:String=b.action
			# A dismissed panel can leave the mouse on the edge-scroll strip.
			# Resume only when the pointer actually moves on the battlefield.
			pointer=Vector2(-100,-100)
			buttons.clear()
			command(action)
			return
	if game.branch=="offered" or game.mission_result().mission_result!="pending": return
	if mode in ["ascend","action","profile","weapons","trade","atlas","motion","forecast","inventory"]:
		if mode=="action" or p.x<20 or p.x>620: cancel()
		return
	if not Rect2(0,44,640,250).has_point(p) or not mode in ["select","move","target","inspect"]: return
	cursor=world_cell(p)
	var id:=unit_at(cursor)
	if mode in ["inspect","select"]:
		var close:=mode=="inspect" and id==selected
		if mode=="inspect": clear_selection()
		if close: return
		if id!="":
			var unit:=game.display_unit(id)
			if unit.side==Rules.GUEST or (unit.side=="player" and unit.state!=0):
				panel.details(id)
				return
		var risk:Dictionary=game.threat(id)
		if not risk.is_empty():
			selected=id
			mode="inspect"
			options=risk
			return
	if mode=="target":
		var f:=game.projected(selected,id,panel.weapon,skill)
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
	panel.open_orders()
	notice="Chọn hành động."
func cancel():
	next_idle=0.0
	if locked or panel.back(): return
	if mode=="settings":
		mode="menu"
		return
	if mode=="roster":
		mode="select"
		return
	if mode=="menu":
		mode="select"
		return
	if locked or selected=="": return
	if mode=="ascend":
		mode="inventory"
	elif mode=="inventory":
		panel.open_orders()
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
	next_idle=0.0
	if locked or ritual.id!="" or panel.command(action): return
	match action:
		"menu": mode="menu"
		"settings": mode="settings"
		"tempo","fx","zoom": set_view(action)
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
				var alive:=game.living_runners()
				lines=["Aren: Lùi về phía sau! Chúng ta sẽ giữ đường về làng."]
				if alive.size()==1:
					if alive[0]=="ilyra":
						lines=["Ilyra: Maerin bảo em cứ chạy… Em quay lại thì chẳng thấy ai nữa.","Aren: Ilyra, đi sát bên tôi. Đường về bến vẫn còn mở."]
					else:
						lines=["Maerin: Tôi đã hứa đưa Ilyra qua cầu. Giờ chỉ còn mình tôi.","Aren: Maerin, lùi về phía làng. Để chúng tôi giữ lối này."]
				clear_selection()
		"attack","skill":
			if mode!="action": return
			skill=game.unit_snapshot(selected).progression.skill if action=="skill" else ""
			mode="weapons"
		"confirm":
			if mode!="forecast": return
			var f:=game.projected(selected,target,panel.weapon,skill)
			if not f.is_empty() and f.attack.legal and game.equip_item(selected,panel.weapon):
				perform_attack(selected,target,skill)
		"ascend":
			if mode=="inventory" and selected in NAMES: mode="ascend"
		"ascend_confirm":
			if mode!="ascend" or not selected in NAMES or not game.promote(selected): return
			ritual.start(selected,false,false)
			if not full_fx: ritual.time=ritual.READY
			quiet_panel=false
			if OS.has_feature("web"): OS.low_processor_usage_mode=prior_low_power
			clear_selection()
			queue_redraw()
		"item": mode="inventory"
		"heal":
			if game.use_item(selected,"salve"): clear_selection()
		"accept","decline":
			if game.branch!="offered": return
			fork_state=game.save_snapshot(true)
			if not game.choose_rescue(action=="accept"): return
			if action=="accept":
				focus(Vector2i(24,14))
				lines=["Aren: Chặn đoàn kỵ binh! Tiếp cận và chọn Cứu. Họ có thể trúng đòn!"]
			else:
				focus(game.unit_snapshot("golem").cell)
				lines=["Lia: Đoàn kỵ binh đã đuổi họ về đường núi. Hai con quái khác đang vào làng!"]
		"fork":
			if fork_state.is_empty() or game.mission_result().mission_result=="pending": return
			var fresh:=Rules.new()
			if not fresh.restore_snapshot(fork_state,true): return
			reset()
			game=fresh
			lines=[]
			focus(game.unit_snapshot("ilyra").cell)
			camera=goal_camera
		"retry": reset()
		"save":
			if mode=="menu": mode="select"
			save_game()
		"clear_record": load_game("user://aos-coastal-clear.save")
		"load": load_game()
		_:
			if action.begins_with("unit:"):
				var id:=action.substr(5)
				if game.display_unit(id).state!=0:
					panel.details(id)
					return
				select_unit(id)
				focus(game.unit_snapshot(id).cell)
			elif action.begins_with("equip:"):
				if game.equip_item(selected,action.substr(6)): panel.open_orders()
func save_game(path:String=SAVE):
	var s:=game.save_snapshot()
	if s.is_empty(): return
	var f:=FileAccess.open(path,FileAccess.WRITE)
	if f:
		f.store_var(s)
		f.close()
		notice="Đã lưu hành trình."
	else: notice="Không thể lưu trận."
	notice_time=clock+2.6
func load_game(path:String=SAVE):
	if not FileAccess.file_exists(path): return
	var f:=FileAccess.open(path,FileAccess.READ)
	if not f: return
	var s=f.get_var(false)
	if s is Dictionary:
		var fresh:=Rules.new()
		if fresh.restore_snapshot(s):
			fork_state={}
			victory_saved=fresh.can_advance()
			game=fresh
			clear_selection()
			lines=[]
			focus(game.unit_snapshot("aren").cell)
			notice="Đã tải hành trình."
			notice_time=clock+2.6
func strike_seconds(special:bool) -> float:
	return [2.72,1.92,1.18][tempo]*(1.21 if special else 1.0)

func perform_attack(a: String,b: String,s: String):
	var ua:=game.unit_snapshot(a)
	var ub:=game.unit_snapshot(b)
	var exchange:=game.attack(a,b,s)
	if exchange.is_empty(): return
	locked=true
	clear_selection()
	focus(game.unit_snapshot(b).cell)
	var pair: Array=[ua,ub] if ua.side=="player" else [ub,ua]
	var team:=0 if ua.side=="player" else 1
	if ua.get("boss",false) or ub.get("boss",false): team=2
	skip_exchange=false
	var places:=[Data.region(pair[0].cell),Data.region(pair[1].cell)]
	if dist(ua.cell,ub.cell)==1: places=[Data.region(ub.cell),Data.region(ub.cell)]
	if not animate_side[team]:
		show_caption="%s   ›   %s    %d  ›  %d HP"%[ua.name,ub.name,ub.hp,game.unit_snapshot(b).hp]
		await get_tree().create_timer(.42).timeout
		show_caption=""
	for ev in exchange.events:
		if not animate_side[team]: break
		var idx:=0 if (a if ev.side=="attacker" else b)==pair[0].id else 1
		battle={"pair":pair,"event":ev,"index":idx,"beat":0.0,"distance":dist(ua.cell,ub.cell),"places":places}
		playback=create_tween()
		if skip_exchange: playback.set_speed_scale(65.0)
		var seconds:=strike_seconds(ev.skill_id!="" or pair[idx].get("boss",false))
		if ev.side=="attacker": playback.tween_interval([.65,.32,.06][tempo])
		else: playback.tween_interval([.32,.16,.04][tempo])
		playback.tween_method(func(v): battle.beat=v,0.0,.52,seconds*.52)
		if ev.hit: playback.tween_interval([.15,.09,.02][tempo])
		playback.tween_method(func(v): battle.beat=v,.52,1.0,seconds*.48)
		playback.tween_interval([.32,.14,.02][tempo])
		await playback.finished
		pair[1-idx].hp=ev.target_hp
	playback=null
	battle={}
	game.finish_animation(exchange.animation_id)
	for gain in exchange.progression_events:
		notice_time=clock+3.0
		notice="%s +%d EXP" % [game.unit_snapshot(gain.id).name,gain.xp_gained]
		if gain.level_after>gain.level_before:
			notice="Lv.%d   HP+2  Công+1"%gain.level_after+("  Thủ+1" if gain.level_after%2==0 else "")
	locked=false
# Use the same map-space paths for horses and runners. Only drawing is
# interpolated, so AI, blockers and saves always see committed cells.
func chase_paths(paths:Dictionary, seconds:float):
	if paths.is_empty(): return
	sequence=create_tween().set_parallel(true)
	for id in paths:
		var path:Array=paths[id]
		for i in range(1,path.size()):
			sequence.tween_method(pose_step.bind(id,path[i]-path[i-1]),Vector2(path[i-1])*tile,Vector2(path[i])*tile,seconds).set_delay(seconds*(i-1))
	await sequence.finished
	for id in paths:
		stride.erase(id)
		actors.erase(id)
		steps.erase(id)
	sequence=null

func pose_step(v:Vector2,id:String,delta:Vector2i):
	var previous:Vector2=actors.get(id,v)
	stride[id]=float(stride.get(id,0.0))+previous.distance_to(v)/tile
	actors[id]=v
	steps[id]=delta

func reveal_chase():
	chase_intro=true
	show_caption="Lối đông    ·    Tiếng vó ngựa"
	goal_camera=clamp_cam(Vector2(31*tile-VIEW.x*.5,14*tile-78))
	var paths:={}
	for key in Rules.RUNNERS+Data.pursuer_ids():
		var u:=game.unit_snapshot(key)
		var path:Array=[]
		# Riders enter the scene from the east. The two runners have a head start.
		var distance:=6 if key in Rules.RUNNERS else (7 if u.mounted else 5)
		for step in range(distance,-1,-1):
			path.append(u.cell+Vector2i(step,0))
		paths[key]=path
		actors[key]=Vector2(path[0])*tile
		steps[key]=Vector2i.LEFT
	await get_tree().create_timer(.55).timeout
	show_caption="Maerin    ·    Ilyra, chạy về phía làng!"
	await chase_paths(paths,.34)
	await get_tree().create_timer(.36).timeout
	show_caption=""
	chase_intro=false
	lines=["Lia: Nhìn kìa! Đám kỵ binh đang đuổi theo hai người ở đầu cầu!","Varen: Chặn đường về làng! Đánh hạ kẻ nào kháng cự!","Neri: Cô bé sắp kiệt sức rồi. Chúng ta có giúp họ không?"]

func enemy_turn():
	if locked or mode not in ["select","move"] or not game.end_phase("player"): return
	clear_selection()
	locked=true
	if game.branch=="rescue" and not game.rescued:
		game.faction="ally"
		for key in ["ilyra","maerin"]:
			var ally:=game.unit_snapshot(key)
			if ally.hp<=0: continue
			show_caption="Đồng minh    ·    "+("Ilyra tìm đường thoát" if key=="ilyra" else "Maerin giữ hậu tuyến")
			var route:=game.ally_step(key)
			var point:=center(ally.cell)
			if not Rect2(105,76,430,176).has_point(point):
				focus(ally.cell)
				await get_tree().create_timer(.32).timeout
			if not route.is_empty(): await animate_route(key,route,.19)
			await get_tree().create_timer(.22).timeout
		show_caption=""
	for group in ["army","beasts"]:
		game.faction=group
		for id in game.ids():
			if game.mission_result().mission_result!="pending": break
			var u:=game.unit_snapshot(id)
			if u.side!="enemy" or u.hp<=0 or game.enemy_group(id)!=group: continue
			var quarry:=game.enemy_target(id)
			if quarry=="": continue
			var dest:=game.enemy_destination(id,quarry)
			if group=="army": show_caption=u.name+"   ›   Truy đuổi "+game.unit_snapshot(quarry).name
			if dest!=u.cell:
				var m:=game.move_unit(id,dest)
				if not m.is_empty():
					await animate_route(id,m.path,.103 if u.get("mounted",false) else .12)
					game.finish_animation(m.animation_id)
			var victim:=game.strike_target(id,quarry)
			if victim!="":
				show_caption=""
				await perform_attack(id,victim,"")
				locked=true
			else: game.wait_unit(id)
			if dest!=u.cell: await get_tree().create_timer(.075).timeout
			show_caption=""
	game.faction=""
	if game.mission_result().mission_result=="pending":
		game.end_phase("enemy")
		if game.branch=="offered":
			await reveal_chase()
		elif game.branch=="rescue" and not game.rescued:
			var alive:=game.living_runners()
			if alive.is_empty():
				locked=false
				return
			var runner:=game.display_unit(alive[0])
			focus(runner.cell)
			notice="Đang bị chặn! Đến sát để cứu." if game.pinned() else "Đến cạnh một người để cứu cả hai."
			if alive.size()==1: notice="Đến cạnh "+str(runner.name)+" và chọn Cứu."
			notice_time=clock+3.4
	locked=false
func dist(a: Vector2i,b: Vector2i)->int:
	return absi(a.x-b.x)+absi(a.y-b.y)

func walk_rate() -> float:
	return [1.0,.73,.5][walk_speed]

func animate_route(id:String,path:Array,seconds:float):
	actors[id]=Vector2(path[0])*tile
	if not Rect2(50,70,540,200).has_point(center(path[-1])): focus(path[-1])
	var steps_per_tile:float={"rian":.74,"borin":1.32,"drake":.84,"golem":1.45,"kiet":.76}.get(id,1.0)
	if path.size()>1:
		steps[id]=path[1]-path[0]
		var travel:=create_tween()
		for i in range(1,path.size()):
			travel.tween_method(pose_step.bind(id,path[i]-path[i-1]),Vector2(path[i-1])*tile,Vector2(path[i])*tile,seconds*steps_per_tile*walk_rate())
		await travel.finished
	stride.erase(id)
	actors.erase(id)
	steps.erase(id)

func family(id:String)->String:
	if id.begins_with("hunter"): return "guard" if id=="hunter01" else "archer"
	if id=="maerin":return "aren"
	if id=="ilyra":return "neri"
	return id

func markers():
	for row in Data.read().terrain.fords:
		var x:=int(Data.read().terrain.stream[row])
		var v:=center(Vector2i(x,row))
		if not Rect2(-15,28,670,290).has_point(v): continue
		for i in 4:
			var rock:=v+Vector2((i-1.5)*tile*.28,(i%2)*4-2)
			draw_circle(rock,5.0,Color("385d64"))
			draw_circle(rock-Vector2(0,2),4.2,Color("d1ba87"))
		hud.diamond(v-Vector2(0,13),4,Presentation.JADE)
	for h in homes:
		if game.visited.has(h.id) and h.type!="npc": continue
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
			shadow(p+Vector2(0,10),tile*.4,Presentation.JADE)
			var wave:float=fmod(clock,5.0)
			var pose:int=[0,1,2,1,2,3][int(wave*5)%6] if wave<1.2 else 0
			Atlas.frame(self,"ferryman",pose,p+Vector2(0,11),tile*1.32)
			if not game.visited.has(h.id): hud.diamond(p-Vector2(0,tile*1.04),3.5,GOLD)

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
	if moving: p=actors[id]+Vector2(tile*.5,tile*.5+TOP)-camera
	if not Rect2(-30,-30,700,420).has_point(p): return
	# Drive the gait by ground distance so faster playback never slides.
	var gait:=float(stride.get(id,0.0))
	var enemy:bool=u.side=="enemy"
	var tired:bool=u.side=="player" and u.state==Rules.UnitState.SPENT
	var tint:=Color("a4a6b2") if tired else Color.WHITE
	var color:=Presentation.ROSE if enemy else (Color("9ba6b5") if tired else Color("76edff"))
	var guest:bool=u.side==Rules.GUEST
	var scale_factor:=tile/32.0
	if guest: color=Presentation.JADE
	if id==selected and not moving:
		var pulse:=.5+.5*sin(clock*4.2)
		var foot:=p+Vector2(0,10)*scale_factor
		draw_set_transform(foot,0,Vector2(1,.44))
		draw_circle(Vector2.ZERO,tile*.67,Color(1,.78,.27,.12+.09*pulse))
		draw_arc(Vector2.ZERO,tile*(.51+.09*pulse),0,TAU,28,GOLD,1.6,true)
		draw_set_transform(Vector2.ZERO)
	shadow(p+Vector2(0,10)*scale_factor,tile*.45,color)
	if Atlas.has(id):
		var side: int=-1 if enemy or guest else 1
		if moving and steps[id].x!=0: side=signi(steps[id].x)
		var rate:=8 if u.get("flying",false) else 13
		var pose:=int(gait*2)%2 if moving else (int(clock*rate)%2 if u.get("flying",false) else 0)
		var lift:=absf(sin(gait*TAU))*2 if moving else 0.0
		if moving and u.get("mounted",false):
			pose=[0,1,2,3,2,1][int(gait*2.5)%6]
			lift=absf(sin(gait*PI))*3.5
		if moving and id in Rules.RUNNERS:
			pose=int(gait*2.5)%4
			lift=absf(sin(gait*TAU))*3
		if u.get("flying",false): lift+=3+sin(clock*6)*2
		if moving:
			for j in 3:
				var dust:=p-Vector2(steps[id])*(8+j*4)+Vector2(j,8-j*2)
				draw_circle(dust,1.9-j*.4,Color("b3f5ff90") if u.get("flying",false) else Color("ffe8b476"))
		var sprite:String="run_"+id if moving and id in Rules.RUNNERS else id
		var size:float=48 if u.get("boss",false) else (42 if u.get("mounted",false) else 38)
		Atlas.frame(self,sprite,pose,p+Vector2(0,11*scale_factor-lift),size*scale_factor,side,tint)
		if guest:
			hud.diamond(p+Vector2(0,-tile*.96),4.5,Presentation.JADE)
		if u.get("boss",false):
			hud.diamond(p+Vector2(0,-tile*1.14),6,GOLD)
			hud.diamond(p+Vector2(0,-tile*1.14),3,Presentation.ROSE)
	elif id=="shade01":
		draw_set_transform(p,0,Vector2(-1,1)*scale_factor)
		wolf(Rect2(-19,-21,38,33),int(moving and sin(gait*TAU)>0),tint)
		draw_set_transform(Vector2.ZERO)
	else:
		var frame:=0
		var flip:=1
		var bob:=0.0
		if moving:
			bob=absf(sin(gait*TAU))*2.4
			for j in 3:
				var q:=fposmod(clock*4.6+j*.33,1.0)
				var foot:=p-Vector2(steps[id])*(3+q*14)+Vector2(2-j*2,8-5*q)
				draw_circle(foot,2.6-q,Color(1,.87,.66,.6*(1-q)))
			if steps[id].y<0: frame=1
			if steps[id].x!=0:
				frame=2+int(gait*2)%2
				flip=signi(steps[id].x)
		draw_set_transform(p,float(steps[id].x)*.12 if moving else 0.0,Vector2(flip,1)*scale_factor)
		draw_texture_rect_region(Characters.MARCH,Rect2(-19,-26-bob,38,38),Characters.map_frame(family(id),frame),tint)
		draw_set_transform(Vector2.ZERO)
	hud.bar(int(p.x-tile*.39),int(p.y+tile*.4),int(tile*.78),3,float(u.hp)/u.max_hp,color)
	if tired:
		draw_circle(p+Vector2(12,-16),6,Presentation.NIGHT)
		draw_polyline(PackedVector2Array([p+Vector2(9,-16),p+Vector2(11,-14),p+Vector2(15,-18)]),CREAM,1.5,true)

func draw_range():
	if mode=="inspect":
		for c in options:
			var v:=center(c)
			if not Rect2(-16,24,672,289).has_point(v): continue
			draw_rect(Rect2(v-Vector2.ONE*(tile-1)*.5,Vector2.ONE*(tile-1)),Color(.83,.07,.1,.24))
			for d in Grid.DIRECTIONS:
				if options.has(c+d): continue
				var a:=Vector2(d)*tile*.5
				var b:=a.orthogonal()
				draw_line(v+a+b,v+a-b,Color("ff9b72"),1.6,true)
		return
	if mode=="move" and not locked:
		var stops:Dictionary=options.get("stops",{})
		for c in stops:
			var v:=center(c)
			if not Rect2(-18,15,676,308).has_point(v): continue
			draw_rect(Rect2(v-Vector2.ONE*(tile-1)*.5,Vector2.ONE*(tile-1)),Color(.01,.57,.91,.38))
			for d in Grid.DIRECTIONS:
				if stops.has(c+d): continue
				var a:=Vector2(d)*tile*.5
				var b:=a.orthogonal()
				draw_line(v+a+b,v+a-b,Color("8efaff"),1.6,true)
		var over:=world_cell(pointer) if Rect2(0,45,640,249).has_point(pointer) else cursor
		if stops.has(over):
			var route:=Grid.path(options,game.display_unit(selected).cell,over)
			for i in range(1,route.size()):
				draw_line(center(route[i-1]),center(route[i]),CREAM,2.5,true)
				hud.diamond(center(route[i]),3,GOLD)
	elif mode=="target":
		for id in panel.targets:
			var p:=center(game.unit_snapshot(id).cell)
			draw_rect(Rect2(p-Vector2.ONE*tile*.5,Vector2.ONE*tile),Color("ff433b77"))
			draw_rect(Rect2(p-Vector2.ONE*tile*.5,Vector2.ONE*tile),Color("ff9a80"),false,2)

# Adapter for the existing class theatre shared with Cầu Tro.
func label(x:float,y:float,value:String,size:int,color:Color):
	hud.text(x,y,value,size,color)

func box(x:float,y:float,w:float,height:float,color:Color):
	draw_rect(Rect2(x,y,w,height),color)
	draw_rect(Rect2(x,y,w,height),GOLD,false,1.2)

func _draw():
	if game==null or hud==null: return
	buttons.clear()
	if ritual.id!="":
		ritual.draw(self)
		return
	if not battle.is_empty():
		Duel.draw(self,battle)
		return
	draw_texture_rect(LANDSCAPE,Rect2(Vector2(0,TOP)-camera,Vector2(Data.SIZE)*tile),false)
	Weather.draw(self,Vector2(0,TOP)-camera,clock,game.branch,tile/32.0)
	draw_range()
	markers()
	# Keep moving sprites in front when crossing friendly tiles.
	for id in game.ids():
		if not actors.has(id): draw_unit(game.display_unit(id))
	for id in actors: draw_unit(game.display_unit(id))
	if lines.is_empty() and not locked and game.branch!="offered":
		var p:=center(cursor)
		for dx in [-1,1]:
			for dy in [-1,1]:
				var v:=p+Vector2(dx,dy)*(tile*.5+sin(clock*4))
				var pts:=PackedVector2Array([v-Vector2(0,dy*8),v,v-Vector2(dx*8,0)])
				draw_polyline(pts,Presentation.NIGHT,4,true)
				draw_polyline(pts,GOLD,2,true)
	hud.draw()
