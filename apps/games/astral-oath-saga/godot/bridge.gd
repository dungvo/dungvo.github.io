extends Node2D
const Stage = preload("res://counter_stage.gd")
const Art = preload("res://art.gd")
const Characters = preload("res://character_art.gd")
const Turns = preload("res://turn_controller.gd")
const Progress = preload("res://progression.gd")
const FX = preload("res://battle_fx.gd")
const Cinema = preload("res://battle_cinema.gd")
const Grid = preload("res://tactical_grid.gd")
const GOLD = Color("f6cd7c")
const PAPER = Color("fff1cd")
const MINT = Color("85efbe")
const RED = Color("ff8972")
const START = Vector2(10, 36)
const Front = preload("res://frontier.gd")
var roster_ids := []
var wide := true
var offset := 0
const MapNavigation = preload("res://map_navigation.gd")
var edge_direction := 0
var edge_elapsed := 0.0
var introductions := {}
var award := {}
var meter := 0.0
var opening := true
const Arc = preload("res://campaign.gd")
const StoryUI = preload("res://chronicle_ui.gd")
var checkpoint := {}
var exchange_tween: Tween
var skip_exchange := false
const NAMES = {
	"tich":"Bác Tích","ilyra":"Ilyra","maerin":"Maerin","doan":"Doãn",
	"warden":"Đội trưởng","scout":"Trinh sát","sentry":"Xạ thủ",
	"taro":"Taro", "mira":"Mira", "sera":"Sera", "vark":"Vark", "sentinel":"Vệ binh",
	"aren": "Aren",
	"lia": "Lia",
	"neri": "Neri",
	"guard": "Lính gác",
	"archer": "Rin",
	"boss": "Korr"
}
var data = JSON.parse_string(FileAccess.get_file_as_string("res://map.json"))
var game: Turns

var selected := ""
var target := ""
var chosen_skill := ""
var inventory_open := false
var gallery := false
var preview_fight := false
var heal_flash_until := 0.0
var heal_flash_pos := Vector2.ZERO
var progress_notice := ""
var progress_until := 0.0
var cursor := Vector2i(2, 3)
var options := {}
var moving := ""
var heading := Vector2.DOWN
var walking := Vector2.ZERO
var walk_phase := 0.0
var locked := false
var banner := ""
var fight := {}
var beat := 0.0
var clock := 0.0

const Chapter = preload("res://chapter.gd")
var lines := Chapter.OPENING.duplicate()
var parley := false
var ended := false
var record := Chapter.read_record()
var saved := false
var camp := false

const Ascension = preload("res://ascension.gd")
var ritual = Ascension.new()
var cues = preload("res://cues.gd").new()


func _ready():
	add_child(cues)
	ritual.init(self)
	setup(true)

func setup(expanded: bool):
	wide = expanded
	offset = 0
	edge_direction = 0
	edge_elapsed = 0.0
	cursor = Vector2i(2, 3)
	roster_ids.clear()
	data = JSON.parse_string(FileAccess.get_file_as_string("res://map.json"))
	if wide:
		Front.expand(data)
	var costs = Art.landscape($Ground, data)
	var roster := {}
	for u in data.units:
		roster_ids.append(u.id)
		u.cell = Vector2i(u.cell[0], u.cell[1])
		u.max_hp = u.hp
		u.uses = 50
		u.power = u.get("power", {"aren": 12, "lia": 10, "neri": 5, "boss": 9}.get(u.id, 7))
		u.def = u.get("def", 3 if u.id in ["aren", "boss"] else 1)
		u.accuracy = 96 if u.side == "player" else 86
		u.crit = 5
		u.min_range = u.get("reach", 2 if u.id in ["lia", "archer"] else 1)
		u.max_range = u.min_range
		Progress.initialize(u)
		if u.side == "enemy" and Progress.LOOT.has(u.id):
			u["loot_id"] = u.id
		roster[u.id] = u
	var goal = data.objectives
	goal.exit_cell = Vector2i(goal.exit_cell[0], goal.exit_cell[1])
	game = Turns.new(Vector2i(data.width, data.height), costs, roster, goal, 377)
	queue_redraw()


func enter_next(r: Dictionary) -> bool:
	if locked or not camp or not Arc.next_stage(r):
		return false
	# A cleared checkpoint or a reloaded record is the only route into another map.
	if r!=record or (ended and not game.can_advance()):
		return false
	return load_mission(r)

func load_mission(r: Dictionary) -> bool:
	var next := Arc.prepare(r)
	if next.is_empty():
		return false
	checkpoint=r.duplicate(true)
	data=next
	wide=false
	offset=0
	edge_direction=0
	edge_elapsed=0.0
	$Ground.visible=false
	clear_selection()
	roster_ids=data.roster.keys()
	game=Turns.new(Vector2i(14,9),data.costs,data.roster,data.objectives,377+data.objectives.stage)
	cursor=unit("aren").cell
	introductions.clear()
	camp=false
	saved=false
	ended=false
	progress_until=0.0
	heal_flash_until=0.0
	opening=true
	lines=Arc.opening(game.stage,r)
	queue_redraw()
	return true

func unit(id):
	return game.unit_snapshot(id)


func at(cell):
	for id in roster_ids:
		if unit(id).hp > 0 and unit(id).cell == cell:
			return id
	return ""


func center(cell):
	return START + Vector2(cell - Vector2i(offset,0)) * 32 + Vector2(16, 16)


func pending():
	return game.mission_result().mission_result == "pending"


func _process(delta):
	clock += delta
	if edge_direction != 0 and can_pan_map():
		edge_elapsed += delta
		if edge_elapsed >= 0.20:
			edge_elapsed = 0.0
			pan_map(edge_direction)
	else:
		edge_elapsed = 0.0
		edge_direction = 0
	if ritual.id != "":
		ritual.time += delta
	if game and not locked and not pending() and not ended:
		finish_chapter()
	queue_redraw()


func announce(message):
	locked = true
	banner = message
	await get_tree().create_timer(.68).timeout
	banner = ""
	locked = false


func clear_selection():
	inventory_open = false
	chosen_skill = ""
	selected = ""
	target = ""
	options = {}


func can_pan_map() -> bool:
	return wide and pending() and game.phase == "player" and not locked and not lines and not camp and not inventory_open and not gallery and not ritual.id and not ritual.menu and fight.is_empty()


func apply_view(left: int):
	var next_offset := clampi(left, 0, maxi(0, int(data.get("width", 14)) - 14))
	if next_offset == offset:
		return
	offset = next_offset
	Art.viewport($Ground, offset)


func pan_map(direction: int):
	if not can_pan_map():
		return
	var local_x := cursor.x - offset
	apply_view(offset + direction)
	cursor.x = clampi(offset + local_x, offset, offset + 13)


func move_cursor(direction: Vector2i):
	var size := Vector2i(int(data.get("width", 14)), int(data.get("height", 9)))
	cursor = MapNavigation.step(cursor, direction, size)
	if wide:
		apply_view(MapNavigation.follow_x(cursor.x, offset, size.x, 14))


func handle_key(code):
	if code==KEY_ESCAPE:
		cancel()
		return
	if camp:
		if code in [KEY_ENTER,KEY_SPACE]: click(Vector2(456,306))
		if code==KEY_R: click(Vector2(244,306))
		return
	if ritual.id or ritual.menu:
		if code==KEY_ENTER: click(Vector2(210,317))
		return
	if lines:
		if code==KEY_C and record and opening and game.stage==1: click(Vector2(460,32))
		if code in [KEY_ENTER,KEY_SPACE,KEY_Y]: click(Vector2(216,320))
		if code==KEY_N and parley: click(Vector2(424,320))
		return
	if not pending():
		if code==KEY_ENTER: click(Vector2(316,221))
		return
	if inventory_open:
		var ys = {KEY_1:122,KEY_2:157,KEY_H:197,KEY_S:238,KEY_P:299}
		if ys.has(code): click(Vector2(211,ys[code]))
		return
	if gallery: return
	var dirs = {KEY_UP:Vector2i.UP,KEY_DOWN:Vector2i.DOWN,KEY_LEFT:Vector2i.LEFT,KEY_RIGHT:Vector2i.RIGHT}
	if dirs.has(code):
		edge_direction = 0
		move_cursor(dirs[code])
	elif code==KEY_TAB and wide: set_view(8 if offset < 4 else 0)
	elif code==KEY_ENTER:
		if target: click(Vector2(520,250))
		else: click(center(cursor))
	elif code==KEY_I and selected: click(Vector2(522,210))
	elif code==KEY_SPACE and (selected or talk_available()): click(Vector2(520,250))
	elif code==KEY_E and not selected: click(Vector2(520,300))

func _unhandled_input(event):
	if not game: return
	if locked and fight and not preview_fight and exchange_tween and exchange_tween.is_valid():
		if (event is InputEventKey and event.pressed and event.keycode==KEY_SPACE) or (event is InputEventMouseButton and event.pressed and event.position.y>=294):
			skip_exchange=true
			exchange_tween.set_speed_scale(40)
		return
	if locked or not game:
		return
	if event is InputEventKey and event.pressed and (not event.echo or event.keycode in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]):
		handle_key(event.keycode)
	elif event is InputEventMouseMotion:
		var map_rect := Rect2(START, Vector2(448, 288))
		if map_rect.has_point(event.position) and not lines and not camp and not inventory_open and not gallery and not ritual.id and not ritual.menu:
			cursor = Vector2i(((event.position - START) / 32).floor()) + Vector2i(offset,0)
			var next_edge := MapNavigation.edge_x(event.position.x - START.x, map_rect.size.x) if can_pan_map() else 0
			if next_edge != edge_direction:
				edge_elapsed = 0.0
			edge_direction = next_edge
		else:
			edge_direction = 0
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and Rect2(START, Vector2(448, 288)).has_point(event.position):
			pan_map(-1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			edge_direction = 0
			click(event.position)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			cancel()


func cancel():
	if ritual.id or ritual.menu:
		ritual.click(Vector2(560,30))
		return
	if lines or camp or not pending():
		return
	if gallery:
		gallery = false
		return
	if inventory_open:
		inventory_open = false
		return
	if target != "":
		target = ""
	elif selected != "":
		game.cancel_move(selected)
		clear_selection()


func click(pos):
	if locked:
		return
	if ritual.id or ritual.menu:
		var was_real:bool = ritual.id!="" and not ritual.preview
		ritual.click(pos)
		if was_real and ritual.id=="":
			heal_flash_pos = center(unit(selected).cell)
			heal_flash_until = clock + 1.5
			progress_until = clock + 4
		return
	if opening and game.stage==1 and not camp and Rect2(232,12,162,42).has_point(pos):
		ritual.menu = true
		return
	if camp:
		if Rect2(353,280,242,45).has_point(pos):
			if record.get("stage",1)==5:
				# Replay the epilogue even from a cold boot. No new rewards or writes.
				lines=Arc.closing(record)
				camp=false
				opening=false
				ended=true
			else:
				enter_next(record)
		elif Rect2(45,280,293,45).has_point(pos):
			get_tree().reload_current_scene()
		return
	if lines:
		if opening and game.stage==1 and Rect2(14, 12, 211, 42).has_point(pos):
			setup(not wide)
			return
		if opening and game.stage==1 and record and Rect2(402, 12, 222, 44).has_point(pos):
			camp = true
			return
		if parley and lines.size() == 1:
			if Rect2(125, 298, 200, 48).has_point(pos):
				var prev = unit("aren")
				if game.recruit():
					show_gain(prev, 100)
					progress_notice = "Rin gia nhập  •  Aren +100 EXP  •  Ấn Sao ×1  •  Mở Trang bị để chuyển nghề"
					progress_until = clock + 6
			elif not Rect2(338, 298, 250, 48).has_point(pos):
				return
			parley = false
		lines.pop_front()
		if lines.is_empty():
			opening = false
		if not lines and ended and (game.can_advance() or record.get("stage",1)==5):
			camp = true
		return
	if not pending():
		if Rect2(244,204,152,36).has_point(pos):
			if not checkpoint.is_empty(): load_mission(checkpoint)
			else: get_tree().reload_current_scene()
		return
	if talk_available() and Rect2(468, 231, 162, 43).has_point(pos):
		lines = Chapter.PARLEY.duplicate()
		parley = true
		return
	if wide and not gallery and not inventory_open and Rect2(6,2,130,32).has_point(pos):
		set_view(8 if offset < 4 else 0)
		return
	if gallery:
		gallery_click(pos)
		return
	if game.stage==1 and Rect2(140, 5, 160, 27).has_point(pos):
		gallery = true
		return
	if inventory_open:
		inventory_click(pos)
		return
	if selected != "" and not unit(selected).get("progression", {}).is_empty() and Rect2(468, 195, 162, 29).has_point(pos):
		inventory_open = true
		return
	if pos.x >= 468 and pos.y >= 276 and pos.y < 322:
		if selected == "":
			enemy_phase()
		else:
			cancel()
		return
	if pos.x >= 468 and pos.y >= 232 and pos.y < 274 and selected != "":
		if target != "":
			await duel(selected, target)
		else:
			game.wait_unit(selected)
		clear_selection()
		return
	if not Rect2(START, Vector2(448, 288)).has_point(pos):
		return
	cursor = Vector2i((pos - START) / 32) + Vector2i(offset,0)
	var id = at(cursor)
	if selected != "" and game.forecast(selected, id, chosen_skill).get("attack", {}).get("legal", false):
		target = id
	elif options.get("stops", {}).has(cursor):
		target = ""
		options = {}
		await walk(selected, cursor)
	elif id != "" and not game.movement(id).is_empty():
		selected = id
		chosen_skill = ""
		target = ""
		options = game.movement(id)


func walk(id, dest):
	var action = game.move_unit(id, dest)
	if action.is_empty():
		return
	locked = true
	moving = id
	walking = center(action.path[0])
	for cell in action.path.slice(1):
		cues.sound("step")
		heading = (center(cell) - walking).normalized()
		walk_phase = 0.0
		var tween = create_tween().set_parallel(true)
		tween.tween_property(self, "walking", center(cell), .18)
		tween.tween_property(self, "walk_phase", 1.0, .18)
		await tween.finished
	moving = ""
	game.finish_animation(action.animation_id)
	locked = false


func duel(a, b):
	var pair = [unit(a), unit(b)]
	var chief = a if a in Front.CHIEFS else b
	if wide and chief in Front.CHIEFS and not introductions.has(chief):
		introductions[chief] = true
		lines = [Front.INTRO[chief]]
		locked = true
		await get_tree().create_timer(2.7).timeout
		lines.clear()
		locked = false
	var skill_id := chosen_skill if a == selected else ""
	var phase_before = game.second_phase
	var result = game.attack(a, b, skill_id)
	if result.is_empty():
		return
	locked = true
	skip_exchange=false
	for event in result.events:
		var index = 0 if event.side == "attacker" else 1
		fight = {"pair": pair, "index": index, "event": event}
		beat = 0
		var actor = Front.family(pair[index].id)
		var cue = "bow" if actor in ["lia", "archer"] else ("spell" if actor == "neri" else "steel")
		var animation = create_tween()
		exchange_tween=animation
		if skip_exchange: animation.set_speed_scale(40)
		animation.tween_property(self, "beat", .32, .46)
		animation.tween_callback(cues.sound.bind(cue))
		if actor in ["lia", "archer", "neri"]:
			animation.tween_property(self, "beat", .5, .36)
		else:
			animation.tween_property(self, "beat", .5, .18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		if event.hit:
			animation.tween_callback(cues.sound.bind("hit"))
			animation.tween_interval(.085 if event.critical else .045)
		animation.tween_property(self, "beat", 1.0, .76)
		await animation.finished
		pair[1 - index].hp = event.target_hp
	fight = {}
	game.finish_animation(result.animation_id)
	exchange_tween=null
	if not phase_before and game.second_phase and pending():
		lines=[["doan","Ta vẫn còn chiếc chuông của cha con.","Pha II   •   Ta đánh từ hai ô. Dám đến gần không?"]]
		await get_tree().create_timer(2.35).timeout
		lines.clear()
	var messages: PackedStringArray = []
	for gain in result.get("progression_events", []):
		await show_gain(pair[0] if pair[0].id == gain.id else pair[1], gain.xp_gained)
		messages.append("%s +%d EXP%s" % [NAMES[gain.id], gain.xp_gained, " · LV %d!" % gain.level_after if gain.level_after > gain.level_before else ""])
	for reward in result.get("loot_events", []):
		if reward.get("seal", false):
			messages.append("Ấn Sao +1")
		messages.append("+%d vàng%s" % [reward.gold, " · thuốc +%d" % reward.salves if reward.salves > 0 else ""])
	if not messages.is_empty():
		progress_notice = "   /   ".join(messages)
		progress_until = clock + 3.0
	locked = false


func enemy_phase():
	if not game.end_phase("player"):
		return
	await announce("LƯỢT ĐỐI PHƯƠNG")
	for id in roster_ids:
		var moves = game.movement(id)
		if moves.is_empty() or unit(id).get("hidden",false):
			continue
		var best = 999
		var dest = unit(id).cell
		var victim = ""
		for cell in moves.stops:
			if game.stage==3:
				var dist = (cell-Arc.KEEP).abs()
				var urgency = (dist.x+dist.y)*12 + int(moves.stops[cell])
				if urgency<best:
					best=urgency
					dest=cell
					victim="aren"
				continue
			for ally in roster_ids:
				var friend = unit(ally)
				if friend.side != "player" or friend.hp <= 0:
					continue
				var gap = (cell - friend.cell).abs()
				var score = abs(gap.x + gap.y - unit(id).min_range) * 10 + moves.stops[cell]
				if score < best:
					best = score
					dest = cell
					victim = ally
		if game.stage==3:
			victim="aren"
			for ally in roster_ids:
				var u=unit(ally)
				if u.side=="player" and u.hp>0:
					var delta=(u.cell-dest).abs()
					if delta.x+delta.y==unit(id).min_range:
						victim=ally
						break
		if dest == unit(id).cell and not game.forecast(id,victim).get("attack",{}).get("legal",false):
			game.wait_unit(id)
			continue
		if wide and (unit(id).cell.x >= 14 or dest.x >= 14 or (victim and unit(victim).cell.x >= 14)):
			set_view(8)
		elif wide and (unit(id).cell.x < 8 or dest.x < 8 or (victim and unit(victim).cell.x < 8)):
			set_view(0)
		await walk(id, dest)
		if game.forecast(id, victim).attack.legal:
			await duel(id, victim)
		else:
			game.wait_unit(id)
		if not pending():
			return
	game.end_phase("enemy")
	if pending():
		set_view(8 if wide and unit("neri").cell.x>=10 else 0)
		await announce("LƯỢT ĐỒNG MINH")


func box(x, y, w, h, fill = Color("16233c")):
	var rect = Rect2(x, y, w, h)
	draw_rect(rect.grow(2), Color("0c1023"))
	draw_rect(rect, fill)
	draw_rect(Rect2(x + 4, y + 4, w - 8, 1), Color("ffffff28"))
	for side in [-1, 1]:
		var edge = x if side == 1 else x + w
		draw_line(Vector2(edge + side * 2, y + 9), Vector2(edge + side * 9, y + 2), GOLD)
		draw_line(Vector2(edge + side * 2, y + h - 9), Vector2(edge + side * 9, y + h - 2), GOLD)
	draw_rect(rect, GOLD, false, 1)
	draw_rect(rect.grow(-3), Color("ffffff26"), false, 1)
	for corner in [rect.position, rect.end, Vector2(x + w, y), Vector2(x, y + h)]:
		draw_rect(Rect2(corner - Vector2(1, 1), Vector2(3, 3)), GOLD)


func label(x, y, message, size = 13, color = PAPER):
	if size >= 25:
		draw_string_outline(
			ThemeDB.fallback_font,
			Vector2(x, y),
			message,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			size,
			5,
			Color("291d3d")
		)
	draw_string(
		ThemeDB.fallback_font, Vector2(x, y), message, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color
	)


func bar(x, y, w, h, ratio, enemy):
	draw_rect(Rect2(x - 1, y - 1, w + 2, h + 2), Color("141126"))
	draw_rect(Rect2(x, y, w * ratio, h), RED if enemy else MINT)
	draw_rect(Rect2(x, y, w * ratio, 1), Color("ffffff88"))


func pawn(u, p):
	var active = moving == u.id
	if not active and u.get("progression",{}).has("job"):
		var src: Rect2 = Ascension.Full[Ascension.Order.find(u.id)]
		var extent := src.size*34/src.size.y
		var shade := Color("9495a9") if u.state == Turns.UnitState.SPENT else Color.WHITE
		draw_texture_rect_region(Ascension.Art,Rect2(p-Vector2(extent.x*.5,25),extent),Ascension.region(src),shade)
		return
	var step = mini(3, int(walk_phase * 4.0)) if active else 0
	var sideways = active and abs(heading.x) > .5
	var row = 0
	if sideways:
		row = 2 + int(step >= 2)
	elif active and heading.y < 0:
		row = 1
	var region = Characters.map_frame(Front.family(u.id), row)
	var tint = Front.tint(u.id) * (Color("9794a6") if u.state == Turns.UnitState.SPENT else Color.WHITE)
	draw_set_transform(p.round(), 0, Vector2(-1 if sideways and heading.x < 0 else 1, 1))
	var stride = [0, 1, 0, -1][step]
	var top = -23 - abs(stride)
	# Keep the planted foot at the ground anchor; lean into the next cell.
	var lean = stride if active and sideways else 0
	# Idle breathing is anchored at the feet; spent units stay still.
	if not active and u.state != Turns.UnitState.SPENT:
		var breath = int(round(sin(clock * 2.4 + p.x * .035) * .75))
		top -= breath
	if active:
		# Alternate the planted foot, keeping the torso and cloak together.
		for half in 2:
			var lift = max(0, stride * (1 - 2 * half)) * 2
			var shift = stride * (1 - 2 * half) * 2 if sideways else 0
			var foot = Rect2(region.position + Vector2(half * 16, 26), Vector2(16, 6))
			draw_texture_rect_region(
				Characters.MARCH, Rect2(half * 16 - 16 + shift, 3 - lift, 16, 6), foot, tint
			)
	else:
		# Keep both boots planted while the upper body breathes.
		var boots = Rect2(region.position + Vector2(0, 26), Vector2(32, 6))
		draw_texture_rect_region(Characters.MARCH, Rect2(-16, 3, 32, 6), boots, tint)
	region.size.y = 26
	draw_texture_rect_region(
		Characters.MARCH, Rect2(-16 + lean, top, 32, 3 - top), region, tint
	)
	draw_set_transform(Vector2.ZERO)


func portrait(id, x, y, size, mirror = false):
	draw_set_transform(Vector2(x + size if mirror else x, y), 0, Vector2(-1 if mirror else 1, 1))
	var u = record.team.get(id,{}) if camp else unit(id)
	if StoryUI.FACE.has(id) and (fight or not u.get("progression",{}).has("job")):
		var mood=0
		if fight:
			if fight.pair[fight.index].id==id: mood=2
			elif fight.event.hit and beat>=.5: mood=1
		elif camp: mood=3 if u.get("hp",0)>0 else 1
		elif u.get("hp",1)*2<u.get("max_hp",1): mood=1
		StoryUI.face(self,id,Rect2(0,0,size,size),mood)
	elif u.get("progression",{}).has("job") and id in Ascension.Order:
		Ascension.face(self,id,Rect2(0,0,size,size))
	else:
		draw_texture_rect_region(Characters.FACES, Rect2(0, 0, size, size), Characters.portrait(Front.family(id)),Front.tint(id))
	draw_rect(Rect2(0, 0, size, size), GOLD, false)
	draw_set_transform(Vector2.ZERO)


func battle_figure(u, p, pose, flip):
	var facing = -1 if flip else 1
	draw_set_transform(Vector2(p.x, 270), 0, Vector2(1, .19))
	draw_circle(Vector2.ZERO, 60, Color("1b122b94"))
	draw_set_transform(p.round(), 0, Vector2(facing, 1))
	var reach = 8 if pose == 2 else 0
	draw_texture_rect_region(
		Characters.DUEL, Rect2(-112 + reach, -72, 224, 144), Characters.pose_region(Front.family(u.id), pose), Front.tint(u.id)
	)
	draw_set_transform(Vector2.ZERO)


func _draw():
	if not game:
		return
	if ritual.id or ritual.menu:
		ritual.draw(self)
		return
	if fight:
		draw_battle()
		return
	if wide:
		box(8, 4, 126, 28, Color("245566"))
		label(17, 23, "›› Đông" if offset < 4 else "‹‹ Tây", 15, MINT)
		label(80, 23, "%02d/09" % (offset + 1), 11, PAPER)
	elif game.stage==1:
		label(12, 24, "CẦU TRO", 18, GOLD)
	else:
		StoryUI.stage(self)
		StoryUI.fit(self,12,24,"%02d    /    %s" % [game.stage,data.title.to_upper()],17,293,GOLD)
	if game.stage==1:
		box(140,5,160,26,Color("31485a"))
		label(150,23,"HỒI I  ·  THƯ VIỆN",12,GOLD)
	label(318,23,"LƯỢT   %02d / %02d" % [game.round_number,data.objectives.last_round],14,PAPER)
	draw_rect(Rect2(START, Vector2(448, 288)), GOLD, false, 2)
	if game.stage==1:
		for col in [6, 20]:
			if visible_cell(Vector2i(col, 0)):
				draw_stream(col)
	for y in 9:
		for x in range(offset,offset+14):
			var cell = Vector2i(x, y)
			var rect = Rect2(center(cell) - Vector2(16, 16), Vector2(32, 32))
			draw_rect(rect, Color("15223b54"), false)
			if data.rows[y][x] == "f":
				var pine = preload("res://assets/pine.webp")
				draw_texture_rect(
					pine,
					Rect2(rect.position + Vector2(13, 5), Vector2(19, 24)),
					false,
					Color("bacac0")
				)
				draw_texture(pine, rect.position + Vector2(0, 1))
			if cell in options.get("stops", {}):
				draw_rect(rect.grow(-1), Color("388aff93"))
			if selected != "":
				var distance = (unit(selected).cell - cell).abs()
				if distance.x + distance.y == unit(selected).min_range and data.rows[y][x] != "~":
					draw_rect(rect.grow(-2), Color("ff513a94"))
					draw_rect(rect.grow(-2), RED, false)
	for i in 25:
		var fleck = Vector2(12+fposmod(31*i+clock*(4+i%4)-offset*32,442),40+fposmod(39*i-clock*(3+i%6)+sin(clock+i)*3,278))
		draw_circle(fleck,1.1,Color(1,.83,.57,.5+.3*sin(i+clock)))
	if game.stage==1 and visible_cell(data.objectives.exit_cell):
		var exit = center(data.objectives.exit_cell)
		draw_circle(exit, 13, Color("173a39"))
		draw_line(exit - Vector2(9, 0), exit + Vector2(8, 0), MINT, 3)
		draw_polyline([exit + Vector2(1, -7), exit + Vector2(8, 0), exit + Vector2(1, 7)], MINT, 3)
	if options:
		var points = Grid.path(options, unit(selected).cell, cursor).filter(visible_cell).map(center)
		if points.size() > 1:
			draw_polyline(points, Color("443240"), 5)
			draw_polyline(points, GOLD, 3)
	for id in roster_ids:
		var u = unit(id)
		if u.hp <= 0 or u.get("hidden",false) or not visible_cell(u.cell):
			continue
		var p = walking if moving == id else center(u.cell)
		var hostile = u.side == "enemy"
		draw_set_transform(p + Vector2(0, 6), 0, Vector2(1, .42))
		draw_circle(Vector2.ZERO, 14, Color("4a1728" if hostile else "102e68"))
		draw_arc(Vector2.ZERO, 14, 0, TAU, 24, RED if hostile else Color("83deff"), 2)
		draw_set_transform(Vector2.ZERO)
		if u.get("progression",{}).has("job"):
			ritual.light(self,p,Vector2(42,40),Color(Ascension.Palette[Ascension.Order.find(id)]),.58)
		pawn(u, p)
		if wide and id in Front.CHIEFS:
			draw_rect(Rect2(p.x-17,p.y-34,34,14),Color("4c1528ed"))
			label(p.x-13, p.y-23, NAMES[id], 11, GOLD)
		if u.get("progression", {}).has("job"):
			draw_colored_polygon(PackedVector2Array([p+Vector2(8,-18),p+Vector2(11,-23),p+Vector2(14,-18),p+Vector2(11,-14)]), GOLD)
		elif id == "archer" and talk_available():
			label(p.x+8, p.y-14, "!", 19, GOLD)
		bar(p.x - 12, p.y + 11, 24, 3, float(u.hp) / u.max_hp, hostile)
	if Rect2i(offset, 0, 14, 9).has_point(cursor):
		var p = center(cursor)
		for d in [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 1)]:
			var c = p + d * (15 + sin(clock * 6))
			draw_polyline([c - Vector2(d.x * 8, 0), c, c - Vector2(0, d.y * 8)], PAPER, 3)
	draw_hud()
	if award:
		draw_gain()
		return
	if clock < heal_flash_until:
		FX.healing(self, heal_flash_pos, 1.0 - (heal_flash_until - clock) / 1.5)
	if inventory_open:
		draw_inventory()
	if gallery:
		draw_gallery()
	if camp:
		draw_camp()
		return
	if lines:
		draw_dialogue()
		return
	if banner:
		box(90, 154, 290, 48)
		label(133, 185, banner, 19, GOLD if game.phase == "player" else RED)
	elif not pending() and not locked:
		draw_rect(Rect2(0, 0, 640, 360), Color("090e23ac"))
		box(136, 98, 368, 162)
		label(233, 142, "CHIẾN THẮNG" if game.can_advance() else "THẤT BẠI", 23, GOLD)
		var reason = {
			"alternate": "Neri đã qua cầu an toàn.",
			"defeat_boss": "Chỉ huy địch đã gục ngã.",
			"": "Đã mất đồng đội hoặc hết lượt."
		}
		var why = reason[game.mission_result().objective_id]
		if game.breach: why="Địch chiếm cổng tây."
		elif game.stage==3 and unit("aren").hp>0 and unit("neri").hp>0: why="Chưa sơ tán đủ hai nhà."
		StoryUI.fit(self,188,181,why,15,281)
		box(244, 204, 152, 36)
		label(289, 227, "Chơi lại", 15)


func draw_hud():
	box(468, 12, 162, 104)
	label(480, 33, "MỤC TIÊU", 14, GOLD)
	var fallen := 0
	if wide:
		for boss in Front.CHIEFS:
			fallen += int(unit(boss).hp<=0)
	if game.stage>1:
		StoryUI.objective(self)
	else:
		label(480,54,"Hạ 3 tướng  %d/3" % fallen if wide else "Hạ chỉ huy địch")
		label(480,73,"hoặc hộ tống Neri")
	label(480, 91, "Bảo vệ Aren và Neri", 12, MINT)
	label(480, 107, "Vàng %d   •   Ấn Sao %d" % [game.gold(),game.seals], 11, GOLD)
	var id = selected if selected != "" else at(cursor)
	if id == "" or unit(id).get("hidden",false):
		id = "aren"
	var u = unit(id)
	box(468, 124, 162, 100)
	portrait(id, 475, 130, 44)
	StoryUI.fit(self,525,149,u.get("progression",{}).get("job",NAMES[id]),14,96,GOLD)
	label(525, 169, "HP  %d / %d" % [u.hp, u.max_hp])
	bar(480, 174, 138, 4, float(u.hp) / u.max_hp, u.side == "enemy")
	var p: Dictionary = u.get("progression", {})
	if not p.is_empty():
		label(477, 192, "LV%d  EXP %d" % [p.level, p.xp], 10, GOLD)
		exp_bar(550,183,68,8,p.xp)
	if selected != "" and not p.is_empty():
		box(471, 197, 156, 24, Color("31485a"))
		label(481, 214, "Chuyển nghề / Đồ" if Progress.CLASSES.has(id) and game.seals>0 and p.level>=2 and not p.has("job") else "Trang bị / Kỹ năng", 12)
	elif p.is_empty():
		label(480, 209, "Đi %d    Tầm %d    Thủ %d" % [u.move, u.min_range, u.def], 12)
	if selected != "":
		var cmd="Đứng chờ"
		if game.stage==4 and selected=="aren" and u.cell in Arc.FLAGS:
			cmd="Chọn Lyr" if u.cell==Arc.FLAGS[0] else "Chọn Vael"
		if game.stage==3 and u.cell in Arc.SHELTERS and not game.visited.has(u.cell): cmd="Sơ tán"
		if game.stage==2 and u.cell==Arc.CACHE: cmd="Lấy bản dập"
		if game.stage==5 and selected=="neri" and u.cell==Arc.BELL and game.second_phase: cmd="Rung chuông"
		if target: cmd="Dùng kỹ năng" if chosen_skill else "Tấn công"
		box(468,232,162,40,Color("843d39" if target else "226456"))
		StoryUI.fit(self,480,257,cmd,15,138)
	elif talk_available():
		box(468, 231, 162, 42, Color("226456"))
		label(478, 257, "Nói chuyện • Rin", 15, GOLD)
	elif game.stage>1:
		box(468,231,162,42,Color("20364c"))
		label(480,249,"Chọn quân để đi",13,MINT)
		label(480,265,"Ô xanh • Tầm đỏ",11)
	else:
		box(468, 231, 162, 42, Color("26334b"))
		label(480, 249, "Qua cầu thứ hai" if wide else "Neri: “Đưa tôi tới")
		label(480, 269, "tới mũi tên xanh" if wide else "mũi tên xanh nhé!”")
	box(468, 280, 162, 42)
	label(500, 306, "Kết thúc lượt" if not selected else "Quay lại", 15, GOLD)
	box(10, 330, 620, 25)
	if clock < progress_until and target == "":
		StoryUI.fit(self,22,347,progress_notice,13,594,GOLD)
	elif target:
		var f = game.forecast(selected, target, chosen_skill)
		if not f.get("attack", {}).get("legal", false):
			label(22, 347, "Mục tiêu không hợp lệ — chọn lại.", 13, RED)
			return
		label(
			22,
			347,
			(
				"%s   •   Sát thương %d    Trúng %d%%    Chí mạng %d%%    Phản công %d"
				% [NAMES[target], f.attack.damage, f.attack.hit, f.attack.crit, f.counter.damage]
			),
			13,
			GOLD
		)
	elif game.stage>1:
		StoryUI.fit(self,19,347,Arc.MAPS[game.stage].hint,13,604)
	else:
		label(
			22,
			347,
			"Chọn quân • Đi tới ô xanh • Chọn địch hoặc Đứng chờ • Hạ lính gác để gặp Rin",
			12
		)



func inventory_click(pos: Vector2) -> void:
	if Rect2(450, 50, 42, 28).has_point(pos):
		inventory_open = false
		return
	if selected == "":
		inventory_open = false
		return
	var p: Dictionary = unit(selected).get("progression", {})
	if p.is_empty():
		inventory_open = false
		return
	if Rect2(160, 282, 320, 33).has_point(pos):
		if game.promote(selected):
			ritual.start(selected,false)
			target = ""
			progress_notice = "%s › %s  •  Tăng công, thủ, HP và thêm 1 lần dùng kỹ năng" % [NAMES[selected], p_job(selected)]
			progress_until = clock + 5
			inventory_open = false
		return
	var ids: Array = p.weapons.keys()
	for i in ids.size():
		if Rect2(160, 107 + i * 36, 320, 32).has_point(pos):
			if game.equip_item(selected, ids[i]):
				target = ""
			return
	if Rect2(160, 183, 320, 32).has_point(pos):
		var before: Dictionary = unit(selected)
		if game.use_item(selected, "salve"):
			heal_flash_pos = center(before.cell)
			heal_flash_until = clock + 1.5
			progress_notice = ("Dược thuật · " if before.id == "neri" and Progress.passive_active(before) else "") + "+%d HP" % (unit(selected).hp - before.hp)
			progress_until = clock + 3.0
			clear_selection()
		return
	if Rect2(160, 222, 320, 36).has_point(pos):
		if Progress.can_skill(unit(selected), p.skill):
			chosen_skill = "" if chosen_skill == p.skill else p.skill
			inventory_open = false

func draw_inventory() -> void:
	var u: Dictionary = unit(selected)
	var p: Dictionary = u.get("progression", {})
	if p.is_empty():
		return
	draw_rect(Rect2(0, 0, 640, 360), Color("080c19bb"))
	box(145, 42, 350, 276)
	label(160, 68, "%s · LV %d" % [NAMES[selected], p.level], 18, GOLD)
	box(450, 50, 42, 28)
	label(461, 70, "×", 18)
	exp_bar(350,85,123,8,p.xp)
	label(160, 94, "EXP %d / 100   ·   HP %d / %d" % [p.xp, u.hp, u.max_hp], 13)
	var ids: Array = p.weapons.keys()
	for i in ids.size():
		var id: String = ids[i]
		box(160, 107 + i * 36, 320, 32, Color("365671") if p.equipped == id else Color("26334b"))
		FX.weapon(self, Vector2(174, 123 + i * 36), id, 0.65)
		label(193, 128 + i * 36, "%s%s · ATK +%d · %d lượt" % ["• " if p.equipped == id else "", Progress.WEAPONS[id].name, Progress.WEAPONS[id].might, p.weapons[id]], 13)
	box(160, 183, 320, 32)
	label(169, 204, "Thuốc hồi %d HP ×%d · tốn hành động" % [Progress.heal_amount(u), p.salves], 13)
	box(160, 222, 320, 36, Color("365671") if chosen_skill == p.skill else Color("26334b"))
	FX.skill_icon(self, Vector2(462, 240), p.skill, 1.0)
	var skill: Dictionary = Progress.skill_stats(u,p.skill)
	label(169, 237, "%s%s · %d lần" % ["• " if chosen_skill == p.skill else "", skill.name, p.charges], 13, GOLD)
	label(169, 251, "Đòn kế: ATK +%d · HIT +%d" % [skill.might, skill.accuracy], 12)
	var passive: Dictionary = Progress.PASSIVES.get(selected, {})
	if not passive.is_empty():
		label(160, 275, "%s · %s · %s" % [passive.name, "Đã mở" if Progress.passive_active(u) else "LV 2", passive.description], 11, GOLD)
	if not Progress.CLASSES.has(selected):
		label(170,301,"Viện binh hoàng gia   •   Nghề cố định",13,GOLD)
		return
	var job: Array = Progress.CLASSES[selected]
	var ready: bool = game.seals > 0 and p.level >= 2 and not p.has("job")
	box(160, 282, 320, 31, Color("216051") if ready else Color("26334b"))
	var info := "Ấn Sao ×%d  ·  LV 2 › %s" % [game.seals, job[0]]
	if ready:
		info = "Dùng Ấn › %s  •  Công +%d  Thủ +%d  HP +%d" % job
	elif p.has("job"):
		info = "%s  •  Công %d   Thủ %d   HP %d" % [p.job, u.power, u.def, u.max_hp]
	label(170, 302, info, 12, GOLD if ready else PAPER)

func draw_battle():
	draw_rect(Rect2(0, 0, 640, 360), Color("101629"))
	var event = fight.event
	var index = fight.index
	var actor = Front.family(fight.pair[index].id)
	var weapon_id: String = event.get("weapon_id", "")
	if weapon_id == "":
		weapon_id = FX.default_weapon(actor)
	var archer = actor in ["lia", "archer"]
	var caster = actor == "neri"
	var spear = actor == "guard"
	var direction = 1 - 2 * index
	var impact = clampf(1 - abs(beat - .5) * 6, 0, 1)
	var travel = Cinema.travel(beat, archer or caster)
	var shake = round(2 * impact * sin(beat * 130)) if event.hit and beat >= .5 else 0
	draw_texture_rect(Stage.SKY,Rect2(-8 + shake + direction * travel * 5,38,656,260),false,[Color.WHITE,Color.WHITE,Color("8cc6c5"),Color("ffbf99"),Color("ffe6b0"),Color("9090cc")][game.stage])
	Cinema.stage(self, beat, event.get("skill_id", "") != "")
	for i in 2:
		var u = fight.pair[i]
		var p = Vector2(140 + i * 360 + shake, 198)
		if i == index:
			var reach: float = {"guard": 168.0, "neri": 0.0, "archer": 0.0, "lia": 0.0, "boss": 174.0}.get(actor, 180.0)
			p.x += direction * (reach * travel - 12 * sin(PI * min(1.0, beat / .22)))
			p.y -= sin(travel * PI) * (4 if spear else 12) + (sin(beat * PI) * 5 if caster else 0)
		else:
			p.x += direction * (Cinema.recoil(beat) * (22 if event.hit else 42))
		var pose := 0
		if i == index:
			pose = Cinema.pose(beat)
		elif event.hit and beat >= .5 and beat < .78:
			pose = 3
		if not Stage.figure(self,u,i,index,beat,event,p):
			battle_figure(u, p, pose, i == 1)
		var hp = u.hp
		if i != index:
			hp = round(lerpf(u.hp,event.get("target_hp",max(0,u.hp-event.damage)),smoothstep(.5,.78,beat)))
		var x = 14 + i * 352
		box(x, 12, 260, 63, Color("512839") if u.side == "enemy" else Color("19365a"))
		portrait(u.id, x + 6, 18, 51, i == 1)
		label(x + 64, 39, NAMES[u.id], 16, GOLD)
		label(x + 151, 39, "HP  %d / %d" % [hp, u.max_hp], 15)
		bar(x + 64, 52, 182, 10, float(hp) / u.max_hp, u.side == "enemy")
	var hit_x = 140 + (1 - index) * 360
	var active_skill: String = event.get("skill_id", "")
	Stage.trail(self,actor,index,beat,event.critical)
	Cinema.strike(self, actor, active_skill, index, beat, bool(event.hit), bool(event.critical), weapon_id)
	FX.passive(self, event.get("actor_passive", ""), Vector2(140 + index * 360, 104), beat)
	FX.passive(self, event.get("target_passive", ""), Vector2(hit_x, 104), beat)
	if beat >= .5:
		label(
			hit_x - 40,
			126 - 30 * (beat - .5),
			"−%d" % event.damage if event.hit else "NÉ",
			31,
			PAPER
		)
	box(12, 298, 616, 48)
	if not preview_fight:
		label(526,330,"Bỏ qua  ››",14,MINT)
	if preview_fight:
		label(254, 92, "DIỄN TẬP · KHÔNG EXP", 11, GOLD)
	var skill = (
		{
			"guard": "ĐÂM THƯƠNG",
			"neri": "TINH QUANG",
			"boss": "TRỌNG KIẾM",
			"lia": "BẮN CUNG",
			"archer": "BẮN CUNG"
		}
		. get(actor, "KIẾM KÍCH")
	)
	if active_skill != "":
		skill = Progress.skill_stats(fight.pair[index],active_skill).name.to_upper()
	FX.weapon(self, Vector2(39, 326), weapon_id, .39)
	label(75, 320, ("PHẢN CÔNG  •  " if index else "") + skill, 16, GOLD)
	label(75, 338, FX.weapon_name(weapon_id), 11, PAPER)
	if beat >= .5:
		label(
			362,
			329,
			"CHÍ MẠNG!" if event.critical else ("TRÚNG ĐÒN" if event.hit else "TRƯỢT"),
			17,
			RED if event.critical else PAPER
		)

# Original procedural overlays, driven only by the resolved strike event.
# On miss, travel effects remain but impact particles are suppressed.
func draw_skill_fx(id: String, index: int, hit_x: float, tip: Vector2, release: float, impact: float, hit: bool) -> void:
	var direction := 1 - 2 * index
	var alpha := clampf(sin(PI * beat), 0.0, 1.0)
	if id == "crescent" and beat > .26 and beat < .72:
		var origin := Vector2(hit_x - direction * (95 - 50 * release), 182)
		var angle := (0.0 if index == 0 else PI) + (.5 - beat) * 5
		for j in 7:
			draw_arc(origin, 62.0 + j * 3, angle - 1.25, angle + 1.05, 40, Color(.35, .82, 1.0, alpha * (1.0 - j * .09)), 3.0, true)
		draw_arc(origin, 72, angle - 1.2, angle + .95, 40, Color(.94, 1, 1, alpha), 2.0, true)
	elif id == "aim" and beat > .18 and beat < .56:
		var center_point := Vector2(hit_x, 182)
		var radius := lerpf(42, 14, release)
		draw_arc(center_point, radius, 0, TAU, 48, Color(1, .77, .32, alpha), 2.0, true)
		for i in 4:
			var ray := Vector2.RIGHT.rotated(i * PI / 2)
			draw_line(center_point + ray * (radius + 6), center_point + ray * (radius - 6), GOLD, 2.0, true)
		if beat > .34:
			draw_line(tip - Vector2(direction * 105, 0), tip, Color(1, .83, .4, alpha), 4.0, true)
	elif id == "starlight" and beat > .12 and beat < .72:
		var center_point := tip if beat < .51 else Vector2(hit_x, 182)
		var radius := 18.0 + 26.0 * alpha
		draw_arc(center_point, radius, 0, TAU, 48, Color(.52, .92, 1, alpha), 2.0, true)
		for i in 5:
			var ray := Vector2.RIGHT.rotated(i * TAU / 5 + beat * 4)
			var next := ray.rotated(2 * TAU / 5)
			draw_line(center_point + ray * radius, center_point + next * radius, Color(.8, .92, 1, alpha), 2.0, true)
	if hit and beat >= .5 and beat < .8:
		for i in 12:
			var ray := Vector2.RIGHT.rotated(i * TAU / 12)
			var start := Vector2(hit_x, 182) + ray * (12 + (beat - .5) * 180)
			draw_line(start, start + ray * (5 + impact * 14), Color(.8, .95, 1, alpha), 2.0, true)

# Explicit training showcase: uses draw_battle, never calls game.attack or awards.
func gallery_click(pos: Vector2) -> void:
	if Rect2(309,38,132,34).has_point(pos):
		ritual.menu = true
		return
	if Rect2(450, 40, 80, 30).has_point(pos):
		gallery = false
		return
	for i in 7:
		if Rect2(112, 78 + i * 33, 416, 30).has_point(pos):
			preview_skill(i)
			return

func draw_gallery() -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color("070d1cdd"))
	box(100, 34, 440, 288)
	label(115, 59, "CHIẾN KỸ", 17, GOLD)
	box(309,38,132,34,Color("235365"))
	label(316,60,"Chuyển nghề  ›",14,MINT)
	label(460, 59, "Đóng ×", 13)
	var names = ["Nguyệt trảm · Kiếm bạc", "Thiện xạ · Chiến cung", "Tinh quang · Trượng sao", "Kiên định · Nội tại LV2", "Mắt ưng · Nội tại LV2", "Dược thuật · Nội tại LV2", "Đâm thương · Lính gác"]
	for i in names.size():
		box(112, 78 + i * 33, 416, 30, Color("253d53"))
		label(150, 98 + i * 33, names[i], 14, PAPER)
		FX.skill_icon(self, Vector2(132, 93 + i * 33), ["crescent", "aim", "starlight", "aren", "lia", "neri", "guard"][i], .8)
	label(115, 315, "Diễn tập tự do · không ảnh hưởng trận đang chơi", 11)

func preview_skill(i: int) -> void:
	if locked:
		return
	locked = true
	var ids = ["aren", "lia", "neri", "aren", "lia", "neri", "guard"]
	var actor_id: String = ids[i]
	if i == 5:
		# The healing passive is not a combat skill.
		gallery = false
		heal_flash_pos = center(unit("neri").cell)
		heal_flash_until = clock + 1.5
		progress_notice = "DIỄN TẬP · Dược thuật +14 HP"
		progress_until = clock + 3.0
		await get_tree().create_timer(1.6).timeout
		gallery = true
		locked = false
		return
	var a: Dictionary = unit(actor_id)
	var foe: Dictionary = unit("aren" if actor_id == "guard" else "guard")
	a.hp = a.max_hp
	foe.hp = foe.max_hp
	var skills = ["crescent", "aim", "starlight", "", "", "", ""]
	var weapons = ["silver_sword", "war_bow", "star_staff", "iron_sword", "hunter_bow", "ash_staff", "guard_spear"]
	var event = {"skill_id": skills[i], "weapon_id": weapons[i], "actor_passive": actor_id if i in [3, 4] else "", "target_passive": "", "damage": 9, "hit": true, "critical": false}
	# Preview uses the same renderer, but synthetic damage is clearly labelled.
	preview_fight = true
	fight = {"pair": [a, foe], "index": 0, "event": event}
	beat = 0.0
	var animation = create_tween()
	animation.tween_property(self, "beat", .32, .65)
	animation.tween_callback(cues.sound.bind("spell" if actor_id == "neri" else ("bow" if actor_id == "lia" else "steel")))
	animation.tween_property(self, "beat", .5, .28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	animation.tween_callback(cues.sound.bind("hit"))
	animation.tween_interval(.09)
	animation.tween_property(self, "beat", 1.0, .95)
	await animation.finished
	fight = {}
	preview_fight = false
	locked = false

func p_job(id: String) -> String:
	return unit(id).progression.job

func talk_available() -> bool:
	return not locked and not selected and not gallery and not inventory_open and game.can_recruit()

func finish_chapter():
	ended = true
	clear_selection()
	if not game.can_advance():
		return
	record = Arc.complete(game,checkpoint)
	saved = Chapter.save_record(record)
	if game.stage>1:
		lines=Arc.closing(record)
		return
	lines = [["neri", "Trạm gác đã treo đèn. Họ nhận được quân lệnh giả.", "Chiếc xe cuối cùng vừa qua cầu."] if record.objective == "alternate" else
		["aren", "Ba tướng đã gục. Vark giấu một con dấu." if wide else "Chỉ huy đã gục. Trong túi hắn có một con dấu.", "Neri, đây là tên cha cô… khắc ngược."]]
	if record.team.has("archer") and record.team.archer.hp > 0:
		lines.append(["archer", "Tôi biết người khắc dấu. Ông ấy ở Rừng Câm.", "Đi theo lối mòn của thợ săn. Tôi dẫn đường."])
	else:
		lines.append(["neri", "Trên sáp còn dính hạt thông đen của Rừng Câm.", "Mai ta đi tìm người đã dùng tên cha tôi."])

func draw_dialogue():
	StoryUI.dialogue(self)

func draw_camp():
	StoryUI.camp(self)

func visible_cell(cell: Vector2i) -> bool:
	return cell.x >= offset and cell.x < offset+14

func set_view(left: int):
	apply_view(left)
	cursor = Vector2i(offset+6,4)
	edge_direction = 0
	edge_elapsed = 0.0

func exp_bar(x,y,w,h,value):
	draw_rect(Rect2(x,y,w,h),Color("071326"))
	var width: float = w * clampf(value/100.0,0,1)
	draw_rect(Rect2(x,y,width,h),Color("c49140"))
	draw_rect(Rect2(x,y,width,h*0.45),GOLD)
	for n in range(1,10):
		draw_line(Vector2(x+w*n/10.0,y),Vector2(x+w*n/10.0,y+h),Color("10223e88"))

func show_gain(before: Dictionary, amount: int):
	var p = before.progression
	var after = unit(before.id).progression
	var leveled: bool = after.level>p.level
	locked = true
	award = {"id":before.id,"amount":amount,"level":p.level,"up":false}
	meter = p.xp
	var t = create_tween()
	t.tween_property(self,"meter",100.0 if leveled else float(after.xp),.56)
	if leveled:
		t.tween_interval(.14)
		t.tween_callback(func():
			award.level = after.level
			award.up = true
			meter = 0
			cues.sound("spell"))
		t.tween_property(self,"meter",float(after.xp),.50)
	t.tween_interval(.94 if leveled else .35)
	await t.finished
	award = {}
	locked = false

func draw_gain():
	draw_rect(Rect2(0,0,640,360), Color("09132b73"))
	box(98,108,444,144,Color("101e35"))
	portrait(award.id,114,129,78)
	label(206,139,"%s   •   LV %d" % [NAMES[award.id],award.level],18,GOLD)
	label(386,139,"LÊN CẤP!" if award.up else "+%d EXP" % award.amount,18,MINT)
	exp_bar(207,155,300,15,meter)
	label(206,192,"KINH NGHIỆM",12,PAPER)
	label(420,192,"%d / 100" % roundi(meter),14,GOLD)
	var note = "Cần 100 EXP để lên cấp."
	if award.up:
		note = "HP +2    Công +1" + ("    Thủ +1" if award.level%2==0 else "")
		if game.seals>0 and not unit(award.id).progression.has("job"):
			note += "    •    Có thể chuyển nghề"
	label(116,232,note,14,MINT)

func draw_stream(col:int):
	var origin = center(Vector2i(col,0))-Vector2(16,16)
	for i in 42:
		var y = fmod(clock*(17+i%5)+i*37,247)+32
		if int(y/32) in [3,6]:
			continue
		var q = origin+Vector2(5+i*7%21+sin(clock*2+i)*2,y)
		draw_line(q,q+Vector2(sin(clock+i),4+i%6),Color("a2f4ff78"),1.2,true)
	for row in [3,6]:
		var edge = origin + Vector2(-6,32*(row+1))
		for j in 7:
			draw_rect(Rect2(edge+Vector2(j*.4,j),Vector2(45-j,1)),Color(.03,.10,.18,.55-j*.065))
		for j in 9:
			var p = edge+Vector2(4+j*4,8+sin(clock*3+j)*1.8)
			draw_line(p,p+Vector2(3,1),Color("caffff95"),1.3)
