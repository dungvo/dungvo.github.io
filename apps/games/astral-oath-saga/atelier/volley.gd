extends "res://skill_fx.gd"

const Battle = preload("res://bout.gd")
var fight = Battle.new()


func jewel(p, r, c):
	if r < 1:
		return
	for k in [3.0, 1.8, 1.1]:
		draw_circle(p, r * k, Color(c, .085))
	star(p, r * 1.65, c)
	star(p, r, Color.WHITE)


func crown(p, r, c, t, n = 8):
	if r < 3:
		return
	for a in [r, r * .82]:
		draw_arc(p, a, 0, TAU, 80, Color(c, .24), 6, true)
		draw_arc(p, a, 0, TAU, 80, Color("fff5db"), 1.4, true)
	for j in n:
		var ray = Vector2.from_angle(t + j * TAU / n)
		var perp = ray.orthogonal()
		var q = p + ray * r
		draw_colored_polygon([q + ray * r * .22, q + perp * 5, q - ray * r * .23, q - perp * 5], c)
		draw_line(
			p + ray * r * .82, p + ray.rotated(TAU * 3 / n) * r * .82, Color(c, .7), 1.6, true
		)
		jewel(q, 3.4, c)


# A single curved flight path with tapered wake, fletching and head.
func missile(a, b, bend, u, c, scale_factor, shape):
	if u <= 0 or u > 1.03:
		return
	var prev = a
	var v = Vector2.RIGHT
	for j in 25:
		var f = clampf(u - (24 - j) * .019, 0, 1)
		var q = a.lerp(b, f) + bend * 4 * f * (1 - f)
		if prev.distance_squared_to(q) > .01:
			v = (q - prev).normalized()
			var w = (j + 1) / 25.0
			draw_line(prev, q, Color(c, w * .22), 18 * w * scale_factor, true)
			draw_line(prev, q, Color(c, w), 6 * w * scale_factor, true)
			draw_line(prev, q, Color(Color.WHITE, w), 2 * w * scale_factor, true)
			if j % 5 == 1:
				star(q + v.orthogonal() * sin(j * 7 + u * 13) * 12, 4 * w, c)
		prev = q
	draw_set_transform(prev, v.angle(), Vector2.ONE * scale_factor)
	if shape == 0:
		beam(Vector2(-89, 0), Vector2.ZERO, c, 2.3)
		for side in [-1, 1]:
			draw_colored_polygon(
				[Vector2(3, 0), Vector2(-36, side * 11), Vector2(-24, 0)],
				Color.WHITE if side == 1 else c
			)
			for k in 3:
				var root = Vector2(-58 - k * 8, 0)
				draw_colored_polygon(
					[root, root + Vector2(-21, side * 10), root + Vector2(-11, 0)], c
				)
	elif shape == 1:
		jewel(Vector2.ZERO, 19, c)
		draw_arc(Vector2.ZERO, 21, 0, TAU, 40, c, 2, true)
	else:
		for side in [-1, 1]:
			draw_colored_polygon(
				[Vector2.ZERO, Vector2(-64, 16 * side), Vector2(-90, 0)],
				Color.WHITE if side < 0 else c
			)
		beam(Vector2(-95, 0), Vector2.ZERO, c, 2)
	draw_set_transform(Vector2.ZERO)


func volley(id, t, origin, end, c):
	var charge = smoothstep(.18, .87, t) * (1 - smoothstep(1.55, 1.86, t))
	if charge <= 0:
		return
	var travel = smoothstep(.86, 1.55, t)
	var apex = Vector2(780, 210)
	if id < 2:
		if t < .86:
			return
		var p = origin.lerp(end, travel)
		for i in 3 if id == 0 else 2:
			var turn = (1 - travel) * (-.9) + ([.1, .59, -.19][i] if id == 0 else [.04, .56][i])
			var s = charge * (.28 + travel * .65 - i * .095)
			draw_set_transform(p, turn, Vector2(s, s if i % 2 == 0 else -.62 * s))
			draw_texture_rect_region(
				ATLAS,
				Rect2(-584, -298, 665, 346),
				Rect2(603 if id == 0 else 3, 4, 594, 392),
				Color(Color.WHITE, .85 * charge)
			)
			draw_set_transform(Vector2.ZERO)
		if travel > .01:
			for j in [-1, 1]:
				var edge = PackedVector2Array()
				for k in 25:
					var u = k / 24.0
					edge.append(
						origin.lerp(p, u) + Vector2(0, sin(PI * u) * travel * (37 + j * 13))
					)
				draw_polyline(edge, Color(c, .4 * charge), 9, true)
				draw_polyline(edge, Color(Color.WHITE, charge), 2, true)
		jewel(p, 18 * charge, c)
	elif id == 2:
		crown(origin, 66 * charge, c, t * 1.8, 8)
		for i in range(-2, 3):
			missile(
				origin,
				end + Vector2(0, i * 13),
				Vector2(0, i * 79),
				clampf((t - .84 - abs(i) * .04) / .71, 0, 1.1),
				c,
				1.35 if i == 0 else .78,
				0
			)
	elif id == 3:
		missile(origin, Vector2(645, 85), Vector2(-48, -24), (t - .43) / .42, c, 1.2, 0)
		var rise = smoothstep(.55, .96, t) * charge
		if rise > .02:
			seal(Vector2(945, 179), 245 * rise, .25, c)
		for i in range(-3, 4):
			missile(
				Vector2(930 + 66 * i, 164),
				end + Vector2(25 * i, 30),
				Vector2(-42, 0),
				(t - .92 - .035 * abs(i)) / .63,
				c,
				.92,
				0
			)
	else:
		if charge > .02:
			seal(Vector2(454, 509), 170 * charge, .16, c)
		crown(apex, 94 * charge, c, t, 10)
		jewel(apex, 29 * charge, c)
		for i in range(-3, 4):
			var source = apex + Vector2.from_angle(i * .69 + t * .5) * 115
			if id == 5:
				source = Vector2(790 + i * 43, 165 + abs(i) * 41)
			var u = (t - .89 - abs(i) * .03) / .66
			if u < 0:
				jewel(source, 10 * charge, c)
				draw_line(apex, source, Color(c, .53), 2, true)
			else:
				missile(
					source,
					end + Vector2(0, i * 10),
					Vector2(-38, 48 * i if id == 4 else -42),
					u,
					c,
					.94,
					1 if id == 4 else 2
				)
	if t >= Battle.HIT:
		burst(end, t - Battle.HIT, c)


func burst(p, t, c):
	var u = clampf(t / .36, 0, 1)
	if u >= 1:
		return
	jewel(p, 52 * (1 - u), c)
	draw_arc(p, 22 + u * 105, 0, TAU, 64, Color(c, 1 - u), 3, true)
	for i in 32:
		var ray = Vector2.from_angle(i * 2.4)
		var q = p + ray * (12 + u * (92 + i % 5 * 24))
		draw_line(
			q,
			q + ray * (1 - u) * (16 + i % 7 * 8),
			Color(c if i % 2 else Color.WHITE, 1 - u),
			2.8,
			true
		)
		star(q, 5 * (1 - u), Color.WHITE)


const FRAMES = [
	[
		Rect2(18, 115, 265, 162),
		Rect2(340, 20, 259, 250),
		Rect2(631, 54, 321, 184),
		Rect2(958, 55, 259, 226)
	],
	[
		Rect2(23, 360, 234, 240),
		Rect2(340, 312, 246, 227),
		Rect2(624, 315, 296, 279),
		Rect2(961, 372, 255, 231)
	],
	[
		Rect2(20, 660, 278, 262),
		Rect2(360, 618, 240, 250),
		Rect2(649, 619, 274, 284),
		Rect2(945, 671, 282, 238)
	],
	[
		Rect2(40, 971, 264, 245),
		Rect2(341, 934, 255, 292),
		Rect2(596, 981, 336, 230),
		Rect2(942, 1022, 306, 190)
	]
]


func acrobat(row, phase, foot, alpha = 1.0):
	var box = FRAMES[row][phase]
	var size = box.size * [.91, .84, .8, .85][row]
	draw_texture_rect_region(
		preload("res://riposte.png"),
		Rect2(foot - Vector2(size.x * .5, size.y - 4), size),
		box,
		Color(Color.WHITE, alpha)
	)


func answer(h, t, pos):
	var u = (t - 3.34) / .49
	var target = Vector2(1028, 395)
	var color = [Color("85deff"), Color("ffe688"), Color("eb96ff")][h]
	if u >= 0 and u < 1:
		if h == 0:
			var edge = pos + Vector2(122, -64)
			for j in 3:
				var tail = pos + Vector2(-235 - j * 48, -38 - j * 18)
				beam(tail, edge, color, 2 + j)
			draw_texture_rect_region(
				ATLAS, Rect2(edge - Vector2(390, 212), Vector2(444, 245)), Rect2(3, 4, 594, 392)
			)
		elif h == 1:
			for i in range(-1, 2):
				missile(
					Vector2(397, 252),
					target + Vector2(0, i * 15),
					Vector2(24, i * 117),
					u,
					color,
					1.22,
					0
				)
		else:
			crown(Vector2(890, 294), 90, color, t * 3, 8)
			for i in 6:
				var p = Vector2(890, 294) + Vector2.from_angle(i * TAU / 6 + t * 3) * 105
				missile(p, target, Vector2(0, -115), u, color, .8, 1)
	if t >= Battle.COUNTER and t < 4.24:
		burst(target, t - Battle.COUNTER, color)
