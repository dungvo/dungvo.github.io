extends Node2D
const Legacy = preload("res://legacy.gd")
const CAST = preload("res://cast.webp")
const ACTORS = preload("res://actors.webp")
const GEAR = preload("res://gear.webp")
const GOLD = Color("f6d796")
const INK = Color("10152b")
const ICE = Color("83e9ff")
const VIOLET = Color("dfa2ff")
const NAMES = ["Aren", "Lia", "Neri", "Vệ binh", "Xạ thủ", "Chỉ huy Tro"]
const SKILLS = ["Nguyệt Trảm", "Thiên Xạ", "Tinh Quang"]
const ITEMS = [
	"Nguyệt Kiếm",
	"Thiên Cung",
	"Tinh Trượng",
	"Thương Tro",
	"Hồng Dược",
	"Ấn Nguyệt",
	"Bia Tinh Tú",
	"Miện Sao"
]
const INFO = [
	"Kiếm • Cấp 40",
	"Cung • Cấp 45",
	"Trượng • Cấp 50",
	"Thương • Cấp 1",
	"Hồi 30% HP",
	"Di tích I • Trần 45",
	"Di tích II • Trần 50",
	"Cấp 50 • Kháng phép"
]
const TABS = ["Kỹ năng", "Địa hình", "Kho đồ", "Truyền thừa"]
var hero = 0
var tab = 0
var elapsed = 0.0
var playing = true
var legacy = Legacy.new()
var message = "Chọn di tích để mở trần cấp."
var gear_note = "Chọn vũ khí để thử điều kiện cấp."
var item = 0
var focus = 0
var buttons = []
var stamp = 0.0


func _process(delta):
	stamp += delta
	if playing and tab == 0:
		elapsed += delta
		if elapsed >= 3.6:
			elapsed -= 3.6
			hero = (hero + 1) % 3
	queue_redraw()


func _input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for action in buttons:
			if action[0].has_point(event.position):
				choose(action[1])
				break


func choose(id):
	if id < 4:
		tab = id
	elif id < 13:
		hero = id - 10
		elapsed = 0
		playing = true
	elif id == 13:
		playing = not playing
	elif id == 14:
		playing = false
		elapsed = 1.94
	elif id < 26:
		focus = id - 20
	elif id < 38:
		item = id - 30
		gear_note = "Đang dùng   " + ("Chưa chọn" if legacy.equipped == "" else legacy.equipped)
	elif id == 38:
		gear_note = legacy.equip(item)
	elif id < 42:
		message = legacy.inherit_at(id - 40)
	elif id < 44:
		message = legacy.train(39 if id == 42 else 40)
	else:
		legacy = Legacy.new()
		gear_note = "Chọn vũ khí để thử điều kiện cấp."
		message = "Đã đặt lại Aren về cấp 40."


func title(x, y, txt, size = 24, color = GOLD):
	var font = ThemeDB.fallback_font
	draw_string_outline(font, Vector2(x, y), txt, 0, -1, size, 5, Color("0b0d21de"))
	draw_string(font, Vector2(x, y), txt, 0, -1, size, color)


func panel(rect, active = false):
	draw_rect(rect, Color("353466") if active else Color("121831ed"))
	draw_rect(rect, GOLD if active else Color("7c6b5c"), false, 2)
	if active:
		draw_rect(rect.grow(-5), Color("e8d9ff55"), false)


func button(x, y, w, txt, id, active = false):
	var rect = Rect2(x, y, w, 60)
	buttons.append([rect, id])
	panel(rect, active)
	var width = ThemeDB.fallback_font.get_string_size(txt, 0, -1, 23).x
	title(x + (w - width) * .5, y + 39, txt, 23, GOLD if active else Color.WHITE)


func _draw():
	buttons.clear()
	draw_rect(Rect2(0, 0, 1280, 720), INK)
	match tab:
		0:
			duel()
		1:
			terrain()
		2:
			inventory()
		3:
			shrine()
	title(30, 47, "ASTRAL OATH  /  CẦU TRO", 26)
	for i in 4:
		button(464 + i * 202, 9, 192, TABS[i], i, i == tab)


func star(p, r, c):
	var pts = PackedVector2Array()
	for i in 8:
		pts.append(p + Vector2.RIGHT.rotated(i * PI / 4) * r * (1 if i % 2 == 0 else .22))
	draw_colored_polygon(pts, c)


func beam(a, b, c, size):
	for k in [6, 3, 1]:
		draw_line(a, b, Color(c, .08 if k == 6 else .3 if k == 3 else 1.0), size * k, true)
	draw_line(a, b, Color.WHITE, size * .45, true)


func seal(p, r, tilt, color):
	draw_set_transform(p, 0, Vector2(1, tilt))
	for scale_factor in [1, .94, .77, .47]:
		draw_arc(Vector2.ZERO, r * scale_factor, 0, TAU, 100, Color(color, .27), 10, true)
		draw_arc(Vector2.ZERO, r * scale_factor, 0, TAU, 100, Color.WHITE, 2, true)
	for i in 24:
		var ray = Vector2.RIGHT.rotated(i * TAU / 24 + elapsed)
		draw_line(ray * r * .79, ray * r * .92, color, 3)
		if i % 3 == 0:
			draw_line(ray * r * .77, ray.rotated(PI * .75) * r * .77, GOLD, 2, true)
			star(ray * r, 12, Color.WHITE)
	draw_set_transform(Vector2.ZERO)


func crescent(strength):
	var origin = Vector2(665, 455)
	for layer in 8:
		var points = PackedVector2Array()
		var inner = PackedVector2Array()
		for j in 85:
			var t = j / 84.0
			var a = lerp(-2.48, 0.21, t) + .25 * (elapsed - 1.94)
			var radius = Vector2(cos(a) * 377, sin(a) * 270)
			var p = origin + radius + Vector2(-layer * 7, layer * 3) * sin(PI * t)
			points.append(p)
			if j > 0 and j < 84:
				var thickness = [95, 76, 48, 28, 14, 9, 5, 3][layer]
				inner.append(p - radius.normalized() * thickness * sin(PI * t))
		inner.reverse()
		var color = [
			Color("5742ff"),
			Color("418aff"),
			ICE,
			Color.WHITE,
			Color.WHITE,
			ICE,
			VIOLET,
			Color.WHITE
		][layer]
		var shape = points.duplicate()
		shape.append_array(inner)
		draw_colored_polygon(
			shape, Color(color, strength * [.32, .48, .75, .93, .85, .85, .5, .8][layer])
		)
		draw_polyline(points, Color(color, strength * .78), 2.5, true)
		for j in range(3, 83, 7):
			star(
				points[j] + Vector2(sin(j * 3.2 + layer) * 37, cos(j + layer) * 27),
				3 + j % 8,
				Color(color, strength)
			)


func duel():
	var t = elapsed
	var contact = clampf(1 - abs(t - 1.94) * 2.4, 0, 1)
	var dash = smoothstep(.94, 1.63, t) - smoothstep(2.48, 3.2, t)
	var shake = round(sin(t * 100) * contact * 4)
	draw_texture(preload("res://bridge.webp"), Vector2(-8 + shake, 86))
	draw_rect(Rect2(0, 86, 1280, 510), Color("191447", .23 * dash))
	var target = Vector2(1080 + 34 * contact, 402)
	var pos = Vector2(502 + [224, 35, 20][hero] * dash, 510)
	var pose = 0
	if t > .48 and t < 3:
		pose = 1 if t < 1.25 else (2 if t < 2.2 else 3)
	if hero == 2 and t > 1.57 and t < 2.5:
		pose = 3
	if hero == 2 and dash > .01:
		seal(pos, 211 * dash, .21, VIOLET)
		seal(Vector2(674, 196), 202 * dash, .32, VIOLET)
		star(Vector2(674, 196), 56 * dash, GOLD)
	for foot in [pos, Vector2(target.x, 510)]:
		draw_set_transform(foot, 0, Vector2(1, .16))
		draw_circle(Vector2.ZERO, 97, Color("180f2b88"))
	draw_set_transform(Vector2.ZERO)
	var guard = 0 if t < 1.1 or t > 2.96 else (1 if t < 1.84 else (2 if t < 2.1 else 3))
	draw_texture_rect_region(
		ACTORS, Rect2(target.x - 125, 281, 248, 248), Rect2(248 * guard, 744, 248, 248)
	)
	draw_texture_rect_region(
		ACTORS,
		Rect2(pos.x - 124, pos.y - [225, 232, 232][hero], 248, 248),
		Rect2(pose * 248, hero * 248, 248, 248)
	)
	var flight = smoothstep(1.36, 1.87, t)
	if hero == 0 and t > 1.17 and t < 2.45:
		crescent(smoothstep(1.17, 1.7, t) * (1 - smoothstep(2.05, 2.45, t)))
	if hero == 1 and dash > .02:
		var bow = pos + Vector2(88, -142)
		seal(bow, 72 * dash, 1, GOLD)
		var point = bow.lerp(target, flight)
		beam(bow, point, GOLD, 6 * dash)
		star(point, 39 * dash, Color.WHITE)
		if flight > .8:
			seal(target, 96 * dash, 1, GOLD)
	if hero == 2 and flight > 0 and dash > .01:
		for i in 5:
			var start = Vector2(674, 196) + Vector2(-i * 54, 19 * i)
			var end = target + Vector2(0, 11 * (i - 2))
			beam(start, start.lerp(end, flight), VIOLET if i % 2 == 0 else GOLD, 4 * dash)
	if contact > 0:
		for i in 38:
			var ray = Vector2.RIGHT.rotated(i * 2.4)
			var spark = target + ray * (1 - contact) * (70 + i % 6 * 21)
			beam(spark, spark + ray * (10 + i % 7 * 12) * contact, [ICE, GOLD, VIOLET][hero], 2)
		star(target, 111 * contact, Color.WHITE)
	if t >= 1.88 and t < 2.88:
		title(1032, 260 - 40 * (t - 1.88), ["−2867", "−1943", "−3249"][hero], 46, Color("ffdf9b"))
	var x = -360 * (1 - smoothstep(0, .43, t))
	draw_texture_rect_region(CAST, Rect2(x, 195, 340, 262), Rect2(hero * 400 + 1, 0, 398, 308))
	panel(Rect2(x, 448, 340, 65))
	title(x + 25, 482, NAMES[hero] + "    Lv. %d" % [28, 27, 26][hero], 27, Color.WHITE)
	draw_rect(Rect2(x + 23, 491, 290, 9), GOLD)
	draw_rect(Rect2(x + 25, 493, 286, 5), Color("86f38f"))
	draw_rect(Rect2(x, 195, 340, 253), GOLD, false, 2)
	panel(Rect2(x, 511, 368, 68), true)
	title(x + 24, 557, SKILLS[hero].to_upper(), 32)
	for i in 3:
		button(12 + i * 292, 625, 282, NAMES[i] + "  /  " + SKILLS[i], 10 + i, i == hero)
	button(890, 625, 202, "Điểm chạm", 14)
	button(1100, 625, 164, "Tạm dừng" if playing else "Tiếp tục", 13)


func terrain():
	draw_texture_rect(preload("res://valley.webp"), Rect2(16, 104, 784, 504), false)
	for x in 15:
		draw_line(Vector2(16 + x * 56, 104), Vector2(16 + x * 56, 608), Color("14173577"))
	for y in 10:
		draw_line(Vector2(16, 104 + y * 56), Vector2(800, 104 + y * 56), Color("14173577"))
	var cells = [
		Vector2(2, 3), Vector2(2, 5), Vector2(1, 6), Vector2(8, 3), Vector2(9, 5), Vector2(12, 3)
	]
	for i in 6:
		var p = cells[i] * 56 + Vector2(16, 104)
		buttons.append([Rect2(p, Vector2(56, 56)), 20 + i])
		draw_rect(
			Rect2(p, Vector2(56, 56)),
			GOLD if focus == i else (ICE if i < 3 else Color.SALMON),
			false,
			3
		)
		draw_texture_rect_region(
			preload("res://march.webp"), Rect2(p, Vector2(56, 56)), Rect2(i * 32, 0, 32, 32)
		)
	panel(Rect2(820, 104, 440, 504))
	title(850, 153, NAMES[focus], 32)
	if focus < 3:
		draw_texture_rect_region(CAST, Rect2(842, 182, 396, 303), Rect2(focus * 400, 0, 399, 308))
	else:
		draw_texture_rect_region(
			preload("res://enemy.webp"),
			Rect2(824, 187, 428, 275),
			Rect2(224 * int(stamp * 1.3) % 672, focus * 144, 224, 144)
		)
	title(
		850,
		535,
		["Kiếm sĩ", "Cung thủ", "Tinh thuật sư", "Bộ binh", "Phục kích", "Thủ lĩnh"][focus],
		24,
		Color.WHITE
	)
	title(
		850,
		577,
		["Nguyệt Trảm", "Thiên Xạ", "Tinh Quang", "Đâm thương", "Tên ghim", "Trọng kiếm"][focus],
		25
	)
	for i in 6:
		button(16 + i * 209, 631, 200, NAMES[i], 20 + i, focus == i)


func inventory():
	for i in 8:
		var p = Vector2(24 + i % 4 * 312, 96 + floor(i / 4.0) * 231)
		var rect = Rect2(p, Vector2(296, 216))
		buttons.append([rect, 30 + i])
		panel(rect, item == i)
		draw_texture_rect_region(
			GEAR,
			Rect2(p + Vector2(28, 6), Vector2(240, 150)),
			Rect2(i % 4 * 240 + 2, floor(i / 4.0) * 155 + 2, 236, 151)
		)
		title(p.x + 24, p.y + 192, ITEMS[i], 24)
	title(35, 603, INFO[item], 27)
	title(35, 656, gear_note if item < 4 else "Vật phẩm mẫu", 23, Color.WHITE)
	if item < 4:
		button(862, 580, 370, "Thử trang bị • Lv. %d" % legacy.level, 38, true)


func shrine():
	draw_texture(preload("res://shrine.webp"), Vector2(0, 86))
	star(Vector2(640, 161), 21 + sin(stamp * 3) * 8, Color.WHITE)
	title(35, 350, "Di tích Truyền Thừa", 39)
	panel(Rect2(20, 402, 1240, 200))
	title(
		45,
		449,
		(
			"Aren   Lv. %d / %d   •   Công %d"
			% [legacy.level, legacy.cap, 80 + (legacy.level - 40) * 2]
		),
		28
	)
	title(45, 496, "EXP   %d / %d" % [legacy.xp, legacy.required()], 23, Color.WHITE)
	draw_rect(Rect2(44, 512, 500, 12), Color("3b3951"))
	draw_rect(Rect2(44, 512, 500.0 * legacy.xp / legacy.required(), 12), ICE)
	title(645, 449, "Lv. 45   Nguyệt Ảnh", 24, ICE if legacy.level >= 45 else GOLD)
	title(645, 489, "Lv. 50   Thiên Thệ", 24, ICE if legacy.level >= 50 else GOLD)
	title(
		645,
		528,
		"Trang bị   " + ("Chưa chọn" if legacy.equipped == "" else legacy.equipped),
		22,
		Color.WHITE
	)
	title(44, 578, message, 23, ICE)
	for i in 5:
		button(
			20 + i * 249,
			627,
			238,
			["Di tích I • 45", "Di tích II • 50", "Đấu Lv. 39", "Đấu Lv. 40", "Đặt lại"][i],
			40 + i,
			i == 0 and legacy.cap == 40
		)
