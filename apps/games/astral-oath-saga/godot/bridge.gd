extends Node2D
const Art = preload("res://art.gd")
const Characters = preload("res://character_art.gd")
const Turns = preload("res://turn_controller.gd")
const Grid = preload("res://tactical_grid.gd")
const GOLD = Color("f6cd7c")
const PAPER = Color("fff1cd")
const MINT = Color("85efbe")
const RED = Color("ff8972")
const START = Vector2(10, 36)
const NAMES = {
	"aren": "Aren",
	"lia": "Lia",
	"neri": "Neri",
	"guard": "Lính gác",
	"archer": "Cung thủ",
	"boss": "Chỉ huy"
}
var data = JSON.parse_string(FileAccess.get_file_as_string("res://map.json"))
var game: Turns
var images := {}
var selected := ""
var target := ""
var cursor := Vector2i(2, 3)
var options := {}
var moving := ""
var walking := Vector2.ZERO
var locked := false
var banner := ""
var fight := {}
var beat := 0.0
var clock := 0.0


func _ready():
	var costs = Art.landscape($Ground, data)
	var roster := {}
	for u in data.units:
		images[u.id] = Characters.map_frame(u.id, false)
		u.cell = Vector2i(u.cell[0], u.cell[1])
		u.max_hp = u.hp
		u.uses = 50
		u.power = {"aren": 12, "lia": 10, "neri": 5, "boss": 9}.get(u.id, 7)
		u.def = 3 if u.id in ["aren", "boss"] else 1
		u.accuracy = 96 if u.side == "player" else 86
		u.crit = 5
		u.min_range = 2 if u.id in ["lia", "archer"] else 1
		u.max_range = u.min_range
		roster[u.id] = u
	var goal = data.objectives
	goal.exit_cell = Vector2i(goal.exit_cell[0], goal.exit_cell[1])
	game = Turns.new(Vector2i(data.width, data.height), costs, roster, goal, 377)
	await announce("LƯỢT ĐỒNG MINH")


func unit(id):
	return game.unit_snapshot(id)


func at(cell):
	for id in images:
		if unit(id).hp > 0 and unit(id).cell == cell:
			return id
	return ""


func center(cell):
	return START + Vector2(cell) * 32 + Vector2(16, 16)


func pending():
	return game.mission_result().mission_result == "pending"


func _process(delta):
	clock += delta
	queue_redraw()


func announce(message):
	locked = true
	banner = message
	await get_tree().create_timer(.68).timeout
	banner = ""
	locked = false


func clear_selection():
	selected = ""
	target = ""
	options = {}


func _unhandled_input(event):
	if locked or not game:
		return
	if event is InputEventMouseMotion:
		if event.position.x < 458:
			cursor = Vector2i(((event.position - START) / 32).floor())
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			click(event.position)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			cancel()


func cancel():
	if target != "":
		target = ""
	elif selected != "":
		game.cancel_move(selected)
		clear_selection()


func click(pos):
	if locked:
		return
	if not pending():
		if Rect2(244, 204, 152, 36).has_point(pos):
			get_tree().reload_current_scene()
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
	cursor = Vector2i((pos - START) / 32)
	var id = at(cursor)
	if selected != "" and game.forecast(selected, id).get("attack", {}).get("legal", false):
		target = id
	elif options.get("stops", {}).has(cursor):
		target = ""
		options = {}
		await walk(selected, cursor)
	elif id != "" and not game.movement(id).is_empty():
		selected = id
		target = ""
		options = game.movement(id)


func walk(id, dest):
	var action = game.move_unit(id, dest)
	locked = true
	moving = id
	walking = center(action.path[0])
	for cell in action.path.slice(1):
		var tween = create_tween()
		tween.tween_property(self, "walking", center(cell), .105)
		await tween.finished
	moving = ""
	game.finish_animation(action.animation_id)
	locked = false


func duel(a, b):
	var pair = [unit(a), unit(b)]
	var result = game.attack(a, b)
	locked = true
	for event in result.events:
		var index = 0 if event.side == "attacker" else 1
		fight = {"pair": pair, "index": index, "event": event}
		beat = 0
		await create_tween().tween_property(self, "beat", 1.0, 1.18).finished
		pair[1 - index].hp = event.target_hp
	fight = {}
	game.finish_animation(result.animation_id)
	locked = false


func enemy_phase():
	if not game.end_phase("player"):
		return
	await announce("LƯỢT ĐỐI PHƯƠNG")
	for id in images:
		var moves = game.movement(id)
		if moves.is_empty():
			continue
		var best = 999
		var dest = unit(id).cell
		var victim = ""
		for cell in moves.stops:
			for ally in images:
				var friend = unit(ally)
				if friend.side != "player" or friend.hp <= 0:
					continue
				var gap = (cell - friend.cell).abs()
				var score = abs(gap.x + gap.y - unit(id).min_range) * 10 + moves.stops[cell]
				if score < best:
					best = score
					dest = cell
					victim = ally
		await walk(id, dest)
		if game.forecast(id, victim).attack.legal:
			await duel(id, victim)
		else:
			game.wait_unit(id)
		if not pending():
			return
	game.end_phase("enemy")
	if pending():
		await announce("LƯỢT ĐỒNG MINH")


func box(x, y, w, h, fill = Color("16233c")):
	var rect = Rect2(x, y, w, h)
	draw_rect(rect.grow(2), Color("0c1023"))
	draw_rect(rect, fill)
	draw_rect(rect, GOLD, false, 1)
	draw_rect(rect.grow(-3), Color("ffffff26"), false, 1)
	for corner in [rect.position, rect.end, Vector2(x + w, y), Vector2(x, y + h)]:
		draw_rect(Rect2(corner - Vector2(1, 1), Vector2(3, 3)), GOLD)


func label(x, y, message, size = 13, color = PAPER):
	draw_string(
		ThemeDB.fallback_font, Vector2(x, y), message, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color
	)


func bar(x, y, w, h, ratio, enemy):
	draw_rect(Rect2(x - 1, y - 1, w + 2, h + 2), Color("141126"))
	draw_rect(Rect2(x, y, w * ratio, h), RED if enemy else MINT)
	draw_rect(Rect2(x, y, w * ratio, 1), Color("ffffff88"))


func figure(u, p, s, flip = false):
	var direction = -1 if flip else 1
	var walking_frame = moving == u.id and int(clock * 10) % 2 == 1
	var tex = Characters.map_frame(u.id, walking_frame)
	draw_set_transform(p, 0, Vector2(direction * s, s))
	draw_texture_rect(
		tex,
		Rect2(-8, -17, 16, 24),
		false,
		Color("89899b") if u.state == Turns.UnitState.SPENT else Color.WHITE
	)
	draw_set_transform(Vector2.ZERO)


func battle_figure(u, p: Vector2, pose: int, flip: bool):
	var tex = Characters.battle_frame(u.id, pose)
	draw_set_transform(p, 0, Vector2(-1 if flip else 1, 1))
	draw_texture_rect(tex, Rect2(-64, -80, 128, 160), false)
	draw_set_transform(Vector2.ZERO)


func _draw():
	if not game:
		return
	if fight:
		draw_battle()
		return
	label(12, 24, "CẦU TRO", 18, GOLD)
	label(296, 23, "LƯỢT   %02d / 12" % game.round_number, 14, PAPER)
	draw_rect(Rect2(START, Vector2(448, 288)), GOLD, false, 2)
	for i in 26:
		var y = fmod(clock * 11 + i * 19, 256) + 32
		if int(y / 32) not in [3, 6]:
			draw_rect(Rect2(206 + (i * 7) % 19, 36 + y, 3 + i % 5, 1), Color("c5f5f4a0"))
	for y in 9:
		for x in 14:
			var cell = Vector2i(x, y)
			var rect = Rect2(center(cell) - Vector2(16, 16), Vector2(32, 32))
			draw_rect(rect, Color("15223b38"), false)
			if cell in options.get("stops", {}):
				draw_rect(rect.grow(-1), Color("388aff93"))
			if selected != "":
				var distance = (unit(selected).cell - cell).abs()
				if distance.x + distance.y == unit(selected).min_range and data.rows[y][x] != "~":
					draw_rect(rect.grow(-2), Color("ff513a94"))
					draw_rect(rect.grow(-2), RED, false)
	var exit = center(data.objectives.exit_cell)
	draw_circle(exit, 13, Color("173a39"))
	draw_line(exit - Vector2(9, 0), exit + Vector2(8, 0), MINT, 3)
	draw_polyline([exit + Vector2(1, -7), exit + Vector2(8, 0), exit + Vector2(1, 7)], MINT, 3)
	if options:
		var points = Grid.path(options, unit(selected).cell, cursor).map(center)
		if points.size() > 1:
			draw_polyline(points, Color("443240"), 5)
			draw_polyline(points, GOLD, 3)
	for id in images:
		var u = unit(id)
		if u.hp <= 0:
			continue
		var p = walking if moving == id else center(u.cell)
		var hostile = u.side == "enemy"
		draw_circle(p + Vector2(0, 4), 12, Color("17223c99"))
		figure(u, p + Vector2(0, -3 + round(sin(clock * 4))), 1.75, hostile)
		bar(p.x - 12, p.y + 11, 24, 3, u.hp / u.max_hp, hostile)
	if Rect2i(0, 0, 14, 9).has_point(cursor):
		var p = center(cursor)
		for d in [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 1)]:
			var c = p + d * (15 + sin(clock * 6))
			draw_polyline([c - Vector2(d.x * 8, 0), c, c - Vector2(0, d.y * 8)], PAPER, 3)
	draw_hud()
	if banner:
		box(90, 154, 290, 48)
		label(133, 185, banner, 19, GOLD if game.phase == "player" else RED)
	elif not pending():
		draw_rect(Rect2(0, 0, 640, 360), Color("090e23ac"))
		box(136, 98, 368, 162)
		label(233, 142, "CHIẾN THẮNG" if game.can_advance() else "THẤT BẠI", 23, GOLD)
		var reason = {
			"alternate": "Neri đã qua cầu an toàn.",
			"defeat_boss": "Chỉ huy địch đã gục ngã.",
			"": "Đã mất đồng đội hoặc hết lượt."
		}
		label(204, 181, reason[game.mission_result().objective_id], 15)
		box(244, 204, 152, 36)
		label(289, 227, "Chơi lại", 15)


func draw_hud():
	box(468, 12, 162, 104)
	label(480, 33, "MỤC TIÊU", 14, GOLD)
	label(480, 54, "Hạ chỉ huy địch")
	label(480, 73, "hoặc hộ tống Neri")
	label(480, 99, "Bảo vệ Aren và Neri", 12, MINT)
	var id = selected if selected != "" else at(cursor)
	if id == "":
		id = "aren"
	var u = unit(id)
	box(468, 124, 162, 100)
	figure(u, Vector2(495, 154), 2.6)
	label(525, 149, NAMES[id], 16, GOLD)
	label(525, 169, "HP  %d / %d" % [u.hp, u.max_hp])
	bar(480, 180, 138, 5, u.hp / u.max_hp, u.side == "enemy")
	label(480, 209, "Đi %d    Tầm %d    Thủ %d" % [u.move, u.min_range, u.def], 12)
	if selected != "":
		box(468, 232, 162, 40, Color("365671"))
		label(503, 257, "Tấn công" if target else "Đứng chờ", 16)
	else:
		box(468, 231, 162, 42, Color("26334b"))
		label(480, 249, "Neri: “Đưa tôi tới")
		label(480, 269, "mũi tên xanh nhé!”")
	box(468, 280, 162, 42)
	label(500, 306, "Kết thúc lượt" if not selected else "Quay lại", 15, GOLD)
	box(10, 330, 620, 25)
	if target:
		var f = game.forecast(selected, target)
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
	else:
		label(
			22,
			347,
			"Chọn quân xanh  •  Chọn ô để đi  •  Chọn địch trong tầm để đánh  •  Chờ để chốt vị trí",
			12
		)


func draw_battle():
	draw_rect(Rect2(0, 0, 640, 360), Color("101629"))
	var event = fight.event
	var index = fight.index
	var archer = fight.pair[index].min_range == 2
	var direction = 1 - 2 * index
	var impact = clampf(1 - abs(beat - .5) * 6, 0, 1)
	var travel = smoothstep(.18, .49, beat) - smoothstep(.63, .93, beat)
	var shake = round(3 * impact * sin(beat * 120)) if event.hit else 0
	for y in range(0, 220, 4):
		draw_rect(Rect2(0, y, 640, 4), Color("493e71").lerp(Color("ffb673"), y / 220.0))
	draw_circle(Vector2(330, 154), 41, Color("ffe3a1"))
	for layer in 3:
		for x in range(0, 640, 4):
			var top = round(
				151 + layer * 24 + sin(x * .026 + layer) * 14 + cos(x * .053) * 8 + sin(x * 1.3) * 4
			)
			draw_rect(Rect2(x, top, 4, 232 - top), Color(["986078", "593f62", "293452"][layer]))
	draw_rect(Rect2(0, 222, 640, 60), Color("364969"))
	for i in 88:
		draw_rect(Rect2(fmod(i * 81 + clock * 14, 640), 223 + i % 52, 12, 2), Color("bc8e9077"))
	for x in range(-8, 640, 32):
		draw_rect(Rect2(x + shake, 272, 31, 16), Color("a56a53"))
		draw_rect(Rect2(x + shake, 272, 31, 3), GOLD)
	for i in 2:
		var u = fight.pair[i]
		var p = Vector2(140 + i * 360 + shake, 198)
		if i == index:
			p.x += direction * (20 if archer else 246) * travel
			p.y -= sin(travel * PI) * 24
		else:
			p.x += direction * impact * (10 if event.hit else 55)
		var pose := 0
		if i == index:
			pose = 1 if beat < .28 else (2 if beat < .65 else 0)
		elif event.hit and beat >= .5 and beat < .78:
			pose = 3
		battle_figure(u, p, pose, i == 1)
		var hp = u.hp
		if i != index:
			hp -= round(event.damage * smoothstep(.5, .78, beat))
		var x = 14 + i * 352
		box(x, 12, 260, 63, Color("512839") if u.side == "enemy" else Color("19365a"))
		label(x + 14, 40, NAMES[u.id], 19, GOLD)
		label(x + 151, 39, "HP  %d / %d" % [hp, u.max_hp], 15)
		bar(x + 14, 52, 232, 10, hp / u.max_hp, u.side == "enemy")
	var hit_x = 140 + (1 - index) * 360
	if archer and beat > .2 and beat < .52:
		var tip = Vector2(hit_x - direction * 300 * (1 - travel), 198)
		draw_line(tip, tip - Vector2(direction * 54, 0), GOLD, 3)
		draw_circle(tip, 5, PAPER)
	elif not archer and impact > 0:
		draw_arc(
			Vector2(hit_x - direction * 75, 182),
			98,
			-1.2 if index == 0 else 1.94,
			1 if index == 0 else 4.14,
			30,
			PAPER,
			impact * 12
		)
	if beat >= .5:
		if event.hit:
			draw_rect(Rect2(0, 0, 640, 360), Color(1, .85, .6, impact * .26))
			for i in 14:
				var ray = Vector2.RIGHT.rotated(i * 2.69)
				var spark = Vector2(hit_x, 192) + ray * (1 - impact) * 82
				draw_line(spark, spark + ray * impact * 30, GOLD, 4)
		label(
			hit_x - 40,
			126 - 30 * (beat - .5),
			"−%d" % event.damage if event.hit else "NÉ",
			31,
			PAPER
		)
	box(12, 298, 616, 48)
	label(40, 329, "PHẢN CÔNG" if index else ("BẮN CUNG" if archer else "XUNG KÍCH"), 18, GOLD)
	if beat >= .5:
		label(
			362,
			329,
			"CHÍ MẠNG!" if event.critical else ("TRÚNG ĐÒN" if event.hit else "TRƯỢT"),
			17,
			RED if event.critical else PAPER
		)
