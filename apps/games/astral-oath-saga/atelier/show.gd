extends "res://volley.gd"
const Definition = preload("res://skill_definition.gd")
var lab = preload("res://moon.tres").duplicate()
var preview = Definition.new()
var note = "Chọn mẫu để thử."
var drag = -1
var lab_open = false

const Legacy = preload("res://legacy.gd")
const CAST = preload("res://cast.webp")
const ACTORS = preload("res://actors.webp")
const GEAR = preload("res://gear.webp")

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
var tab = 4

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
	if tab == 4:
		fight.tick(delta)
	if playing and tab == 0:
		elapsed += delta * (3600.0 / lab.duration_ms if lab_open else 1.0)
		if elapsed >= 3.6:
			elapsed -= 3.6
			if not lab_open:
				hero = (hero + 1) % 3
	queue_redraw()


func _input(event):
	if event is InputEventMouseButton and not event.pressed:
		drag = -1
	if event is InputEventMouseMotion and drag >= 0:
		adjust(event.position.x)
	if (
		lab_open
		and event is InputEventMouseButton
		and event.pressed
		and event.button_index == MOUSE_BUTTON_LEFT
		and Rect2(16, 264, 344, 244).has_point(event.position)
	):
		drag = int((event.position.y - 264) / 61)
		adjust(event.position.x)
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for action in buttons:
			if action[0].has_point(event.position):
				choose(action[1])
				break


func choose(id):
	if id == 4:
		tab = 4
		lab_open = false
		return
	if id >= 80:
		if id <= 82:
			fight.select(id - 80)
		elif id <= 84:
			fight.start(id - 83)
		elif id == 85:
			fight.evade()
		elif id == 86:
			fight = Battle.new()
		return
	if id >= 50:
		edit(id)
		return
	if id < 4:
		lab_open = false
		drag = -1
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
		4:
			arena()
		0:
			duel()
		1:
			terrain()
		2:
			inventory()
		3:
			shrine()
	button(14, 9, 202, "Đấu thử", 4, tab == 4)
	button(230, 9, 216, "Skill & VFX Lab", 50, lab_open)
	for i in 4:
		button(464 + i * 202, 9, 192, TABS[i], i, i == tab and not lab_open)


func duel():
	var t = elapsed
	var skill = lab if lab_open else preview.configure(hero, [0, 4, 0][hero])
	var tint = Definition.COLORS[skill.element]
	var radius = skill.size_pct * .01
	var gain = skill.intensity * .01
	var contact = hit_strength(t)
	var dash = smoothstep(.94, 1.63, t) - smoothstep(2.48, 3.2, t)
	var shake = round(sin(maxf(0, t - HIT - FREEZE) * 100) * contact * 4)
	draw_texture(preload("res://bridge.webp"), Vector2(-8 + shake, 86))
	draw_rect(Rect2(0, 86, 1280, 510), Color("191447", .23 * dash))
	var target = Vector2(1080 + recoil(t), 402)
	var pos = Vector2(502 + [224, 35, 20][hero] * dash, 510)
	if hero == 0:
		pos.y -= sin(PI * smoothstep(.89, 1.58, t)) * 55
	var pose = 0
	if t > .48 and t < 3:
		pose = 1 if t < 1.25 else (2 if t < 2.2 else 3)
	if hero == 2 and t > 1.57 and t < 2.5:
		pose = 3
	if hero == 2 and dash > .01:
		seal(pos, 211 * dash * radius, .21, tint)
		seal(Vector2(674, 196), 202 * dash * radius, .32, tint)
		star(Vector2(674, 196), 56 * dash, GOLD)
	for foot in [Vector2(pos.x, 510), Vector2(target.x, 510)]:
		draw_set_transform(foot, 0, Vector2(1, .16))
		draw_circle(Vector2.ZERO, 97, Color("180f2b88"))
	draw_set_transform(Vector2.ZERO)
	var guard = 0 if t < 1.1 or t > 2.96 else (1 if t < HIT + FREEZE else (2 if t < 2.32 else 3))
	draw_texture_rect_region(
		ACTORS, Rect2(target.x - 125, 281, 248, 248), Rect2(248 * guard, 744, 248, 248)
	)
	var extra = -1
	if hero == 0:
		if t > .25 and t < .63:
			extra = 0
		elif t >= .91 and t < 1.22:
			extra = 1
		elif t >= 1.22 and t < 1.52:
			extra = 2
		elif t >= 2.70 and t < 3.14:
			extra = 3
	var sheet = ACTORS if extra < 0 else preload("res://follow.webp")
	var cell = Vector2(pose, hero) if extra < 0 else Vector2(extra % 2, floor(extra / 2.0))
	draw_texture_rect_region(
		sheet,
		Rect2(pos.x - 124, pos.y - [225, 232, 232][hero], 248, 248),
		Rect2(cell * 248, Vector2(248, 248))
	)
	var flight = smoothstep(1.36, HIT, t)
	if hero == 0 and t > .65 and t < 2.56:
		sword_trail(skill, pos, target, t, pose if extra < 0 else extra + 4)
	if hero == 1 and dash > .02:
		var bow = pos + Vector2(88, -142)
		seal(bow, 72 * dash * radius, 1, tint)
		var point = bow.lerp(target, flight)
		beam(bow, point, tint, 6 * dash * gain)
		star(point, 39 * dash, Color.WHITE)
		if flight > .8:
			seal(target, 96 * dash * radius, 1, tint)
	if hero == 2 and flight > 0 and dash > .01:
		for i in 5:
			var start = Vector2(674, 196) + Vector2(-i * 54, 19 * i)
			var end = target + Vector2(0, 11 * (i - 2))
			beam(start, start.lerp(end, flight), tint if i % 2 == 0 else GOLD, 4 * dash * gain)
	if contact > 0:
		impact(skill, target - Vector2(52, 0), contact)
	if t >= HIT and t < 2.88:
		title(1032, 260 - 40 * (t - HIT), ["−2867", "−1943", "−3249"][hero], 46, Color("ffdf9b"))
	if lab_open:
		controls()
		return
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


func adjust(x):
	var key = Definition.LIMITS.keys()[drag]
	var limits = Definition.LIMITS[key]
	lab.set(key, roundi(lerpf(limits[0], limits[1], clampf((x - 34) / 300.0, 0, 1))))
	note = "Đã chỉnh • Lưu để dùng lại"


func edit(id):
	note = ""
	match id:
		50:
			lab_open = true
			tab = 0
		51, 52, 53:
			lab.configure(id - 51, lab.element)
		54, 55, 56, 57, 58, 59:
			lab.configure(lab.form, id - 54)
		60:
			note = "Đã lưu trên máy" if lab.save_slot() else "Lỗi lưu"
			return
		61:
			note = "Đã nạp" if lab.load_slot() else "Chưa có bản lưu"
		62, 63:
			var raw = JSON.stringify(lab.config() if id == 62 else lab.variants(), "  ")
			if OS.has_feature("web"):
				JavaScriptBridge.download_buffer(
					raw.to_utf8_buffer(), "skills.json", "application/json"
				)
				note = "Đã yêu cầu tải JSON"
			else:
				DisplayServer.clipboard_set(raw)
				note = "Đã sao chép JSON"
			return
		64:
			playing = true
			elapsed = 0
			return
	hero = lab.form
	playing = false
	elapsed = 1.94


func controls():
	panel(Rect2(12, 98, 352, 484))
	for i in 3:
		button(20 + i * 114, 106, 110, ["Kiếm", "Cung", "Phép"][i], 51 + i, lab.form == i)
	for i in 6:
		button(15 + i * 208, 625, 200, Definition.ELEMENTS[i], 54 + i, lab.element == i)
	button(21, 184, 161, "Phát lại", 64)
	button(187, 184, 162, "Điểm chạm", 14)
	for i in 4:
		var y = 290 + i * 61
		var key = Definition.LIMITS.keys()[i]
		var limits = Definition.LIMITS[key]
		var value = lab.get(key)
		title(30, y, ["Cường độ", "Kích thước", "Mật độ hạt", "Thời gian"][i], 20)
		title(249, y, "%.2f s" % (value * .001) if i == 3 else "%d%%" % value, 20, Color.WHITE)
		draw_rect(Rect2(34, y + 13, 300, 6), Color("506080"))
		var width = 300 * inverse_lerp(limits[0], limits[1], value)
		draw_rect(Rect2(34, y + 13, width, 6), ICE)
		draw_circle(Vector2(34 + width, y + 16), 10, GOLD)
	title(25, 554, note, 19, ICE)
	for i in 4:
		button(
			386 + i * 222, 526, 214, ["Lưu mẫu", "Nạp mẫu", "Xuất JSON", "Xuất 6 mẫu"][i], 60 + i
		)


func arena():
	var b = fight
	var t = b.clock
	var h = b.active
	var id = b.move_id
	var c = Color(Battle.KIT[id if id >= 0 else h * 2][2])
	var danger = Color("ff594e")
	var impact_time = t - Battle.HIT
	var shift = recoil(impact_time + HIT)
	var counter = b.perfect and id >= 0
	if counter:
		shift += recoil(t - Battle.COUNTER + HIT)
	var enemy = Vector2(1080 + shift, 510)
	var pos = Vector2(443, 510)
	var action = smoothstep(.22, .89, t) - smoothstep(1.71, 2.04, t)
	var dodge = (smoothstep(2.64, 3.13, t) - smoothstep(3.29, 3.76, t)) if b.avoided else 0.0
	var stagger = recoil(t - Battle.RETURN + HIT) if not b.avoided else 0.0
	var pose = 0
	if action > .02:
		pose = 1 if t < .61 else (2 if t < .9 else 3)
		if h == 0:
			pos.x += 198 * action
			pos.y -= sin(PI * smoothstep(.29, .92, t)) * 63
			pose = 1 if t < .86 else (2 if t < 1.69 else 3)
	if counter:
		dodge = smoothstep(2.71, 3.17, t) - smoothstep(3.68, 4.18, t)
	if dodge > 0:
		if h == 0:
			pose = 3
			pos.x += 62 * dodge
			pos.y += 16 * dodge
		elif h == 1:
			pose = 1
			pos += Vector2(-125, -148) * dodge
		else:
			pose = 2
			pos += Vector2(220, -28) * smoothstep(.42, .72, dodge)
	if counter and h == 0:
		pos.x += 490 * (smoothstep(3.26, 3.83, t) - smoothstep(3.98, 4.48, t))
		pos.y -= 115 * sin(PI * smoothstep(3.22, 4.0, t))
	pos.x -= stagger
	var shake = sin(t * 112) * (stagger + shift) * .09
	draw_texture(preload("res://bridge.webp"), Vector2(-8 + shake, 86))
	draw_rect(Rect2(0, 86, 1280, 510), Color("120c34", .26 * action))
	for p in [enemy, pos]:
		draw_set_transform(Vector2(p.x, 508), 0, Vector2(1, .145))
		draw_circle(Vector2.ZERO, 92, Color("180f2b88"))
	draw_set_transform(Vector2.ZERO)
	var guard = 0 if t < .36 or t > 3.41 else (1 if t < 1.62 else (2 if t < 1.91 else 3))
	if b.enemy == 0:
		acrobat(3, 3, enemy)
	elif t >= 1.99 and t < 3.4:
		acrobat(3, 0 if t < 2.28 else (1 if t < 2.57 else 2), enemy)
	else:
		if shift > 10:
			guard = 2
		draw_texture_rect_region(
			ACTORS, Rect2(enemy.x - 125, 281, 248, 248), Rect2(248 * guard, 744, 248, 248)
		)
	if h == 2 and dodge > .02:
		for x in [443, 663]:
			crown(Vector2(x, 400), 94 * dodge, VIOLET, t * 3, 6)
	var fade = 1.0 - .92 * dodge if h == 2 else 1.0
	var sheet = ACTORS
	var cell = Vector2(pose, h)
	if h == 0 and t > .59 and t < .86:
		sheet = preload("res://follow.webp")
		cell = Vector2(0, 1)
	if b.avoided and t >= 2.7 and t < (4.43 if counter else 3.92):
		var phase = (
			0 if t < 2.93 else (1 if t < 3.34 else (2 if t < (3.99 if counter else 3.59) else 3))
		)
		if h == 0 and t < 3.23:
			phase = 0
		if h == 0 and not counter:
			phase = 0 if t < 3.6 else 3
		acrobat(h, phase, pos, 1.0 if h != 2 or t > 3.25 else fade)
	else:
		draw_texture_rect_region(
			sheet,
			Rect2(pos - Vector2(124, 225 if h == 0 else 232), Vector2(248, 248)),
			Rect2(cell * 248, Vector2(248, 248)),
			Color(1, 1 - stagger * .014, 1 - stagger * .016, fade)
		)
	if counter:
		answer(h, t, pos)
		if t >= Battle.COUNTER:
			title(1010, 242, "−%d" % Battle.BONUS[h], 40, GOLD)
	if id >= 0:
		var origin = pos + [Vector2(121, -58), Vector2(72, -142), Vector2(84, -148)][h]
		volley(id, t, origin, Vector2(1028, 397), c)
		if t >= Battle.HIT and t < 2.02:
			title(1030, 248 - 80 * impact_time, "−%d" % Battle.KIT[id][1], 48)
		if t >= Battle.WARN and t < 3.85 and b.enemy > 0:
			var src = Vector2(994, 369)
			var dest = Vector2(443, 369)
			var f = (t - 2.57) / .63
			crown(src, 56 * (1 - smoothstep(2.56, 2.98, t)), danger, -t * 2, 6)
			if f < 1:
				missile(src, dest, Vector2.ZERO, f, danger, 1.32, 2)
			elif b.avoided:
				missile(dest, Vector2(40, 369), Vector2.ZERO, (t - 3.2) / .42, danger, 1.32, 2)
				if not counter:
					title(396, 242, "NÉ THÀNH CÔNG", 28, ICE)
			else:
				burst(dest, t - 3.2, danger)
				title(411, 250, "−1", 45, danger)
	var slide = smoothstep(2.36, 2.72, t) - smoothstep(3.62, 4.0, t)
	if counter:
		slide = smoothstep(2.36, 2.72, t) - smoothstep(4.13, 4.6, t)
	draw_set_transform(Vector2(-308 * slide, 0), 0)
	panel(Rect2(16, 188, 280, 277))
	draw_texture_rect_region(CAST, Rect2(19, 191, 274, 208), Rect2(400 * h + 1, 0, 398, 308))
	title(32, 435, NAMES[h], 27)
	title(196, 435, "%d / 2" % b.hp[h], 24, Color("96ffca"))
	draw_rect(Rect2(28, 447, 256 * b.hp[h] / 2, 6), Color("8df8ae"))
	for corner in [Vector2(16, 188), Vector2(296, 188), Vector2(16, 465), Vector2(296, 465)]:
		star(corner, 11, GOLD)
	draw_set_transform(Vector2(-909 if id in [3, 4, 5] and t < 2.05 else 0, 0), 0)
	panel(Rect2(925, 99, 335, 68))
	title(941, 130, "Vệ binh Tro    %d / %d" % [b.enemy, Battle.MAX_HP], 23)
	draw_rect(Rect2(941, 144, 300, 8), INK)
	draw_rect(Rect2(941, 144, 300.0 * b.enemy / Battle.MAX_HP, 8), danger)
	draw_set_transform(Vector2.ZERO)
	var hint = "Chọn chiêu   •   Đỏ để né   •   Vàng để phản kích"
	if id >= 0:
		hint = Battle.KIT[id][0].to_upper()
		if b.can_evade():
			hint = "PHẢN ĐÒN   •   CHẠM NÉ"
			c = danger
			if t >= Battle.PERFECT:
				c = GOLD
				hint = "CHẠM NÉ   •   PHẢN KÍCH"
			draw_rect(
				Rect2(0, 526, 1280 * (Battle.RETURN - t) / (Battle.RETURN - Battle.WARN), 7), c
			)
		elif b.avoided:
			hint = (
				("PHẢN KÍCH   •   " + Battle.REPLY[h].to_upper())
				if counter
				else Battle.EVADE[h].to_upper()
			)
		elif t >= Battle.RETURN:
			hint = "Trúng đòn"
	if b.done():
		hint = ("CHIẾN THẮNG" if b.enemy == 0 else "THẤT BẠI") + "   •   %d lượt" % b.rounds
	draw_rect(Rect2(0, 535, 1280, 61), Color("0e1028e8"))
	var width = ThemeDB.fallback_font.get_string_size(hint, 0, -1, 28).x
	for side in [-1, 1]:
		var x = 640 + side * (width * .5 + 38)
		draw_line(Vector2(x, 565), Vector2(640 + side * 563, 565), Color(GOLD, .55), 1.5, true)
		star(Vector2(x, 565), 13, GOLD)
		star(Vector2(x + side * 19, 565), 5, c)
	title(640 - width * .5, 576, hint, 28, c)
	if id < 0 and b.done():
		button(860, 612, 394, "Đấu lại", 86, true)
		return
	for i in 3:
		button(12 + i * 135, 621, 128, NAMES[i] if b.hp[i] > 0 else "Gục", 80 + i, i == h)
	for j in 2:
		var k = Battle.KIT[h * 2 + j]
		var label = k[0] + "  ·  " + str(k[1])
		if j == 1 and b.cooldown[h] and id < 0:
			label = "Dùng chiêu 1 để hồi"
		button(432 + 275 * j, 621, 265, label, 83 + j, id == h * 2 + j)
	button(992, 621, 275, "Né  ·  " + Battle.EVADE[h], 85, b.can_evade())
