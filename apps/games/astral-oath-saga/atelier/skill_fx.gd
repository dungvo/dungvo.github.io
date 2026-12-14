extends Node2D
const GOLD = Color("f6d796")
const ATLAS = preload("res://arcs.webp")
var elapsed = 0.0


func star(p, r, c):
	if r < .85:
		return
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


const HIT = 1.94
const FREEZE = .08
# Guard and tip in 248px atlas cells relative to Aren's feet.
const GUARDS = [
	Vector2(51, -72),
	Vector2(10, -181),
	Vector2(61, -70),
	Vector2(17, -36),
	Vector2(-33, -79),
	Vector2(25, -174),
	Vector2(57, -117),
	Vector2(34, -87)
]
const TIPS = [
	Vector2(114, -30),
	Vector2(-62, -211),
	Vector2(123, -57),
	Vector2(102, -9),
	Vector2(-91, -39),
	Vector2(-39, -202),
	Vector2(116, -167),
	Vector2(101, -57)
]


static func hit_strength(t):
	return 0.0 if t < HIT else 1.0 - smoothstep(HIT + FREEZE, 2.44, t)


static func recoil(t):
	var u = t - HIT - FREEZE
	return 48 * smoothstep(0, .14, u) - 53 * smoothstep(.16, .58, u) + 5 * smoothstep(.58, .81, u)


func sword_trail(skill, pos, target, t, frame):
	var color = skill.COLORS[skill.element]
	var guard = pos + GUARDS[frame]
	var tip = pos + TIPS[frame]
	var energy = smoothstep(.65, 1.28, t) * (1 - smoothstep(2.02, 2.55, t)) * skill.intensity * .01
	beam(guard, tip, color, 4 * energy)
	star(tip, energy * (10 + 14 * sin(PI * smoothstep(.83, 1.27, t))), Color.WHITE)
	if t <= 1.52:
		return
	var progress = smoothstep([1.52, 1.56, 1.53, 1.66, 1.54, 1.52][skill.element], HIT, t)
	var center = tip.lerp(target - Vector2(52, 0), progress)
	center.y -= sin(progress * PI) * (44 if skill.element != 1 else -22)
	if progress < .01:
		return
	slash(skill, center, t, progress)
	# Return edge of the crescent follows the blade as it drops.
	var path = PackedVector2Array()
	for i in 33:
		var u = i / 32.0
		path.append(
			tip.bezier_interpolate(
				tip + Vector2(76, 16) * progress, center + Vector2(-56, 91) * progress, center, u
			)
		)
	for layer in [32, 16, 8, 3]:
		draw_polyline(
			path,
			Color(color if layer > 3 else Color.WHITE, clampf(energy * 3.0 / layer, 0, 1)),
			layer * skill.size_pct * .01,
			true
		)
	for strand in [-1, 1]:
		var edge = PackedVector2Array()
		for j in path.size():
			var u = j / 32.0
			var lift = sin(PI * u) * progress * (13 + 8 * sin(t * 13 + u * 5 + strand))
			edge.append(path[j] + Vector2(-lift, lift * strand))
		draw_polyline(edge, Color(color, .57 * energy), 3.5, true)
		draw_polyline(edge, Color(Color.WHITE, .7 * energy), 1.1, true)
	for i in int(skill.density * .2):
		var u = fposmod(t * 1.7 + i * .618, 1.0)
		var point = path[int(u * 32)] + Vector2(0, sin(13 * i + t * 6) * 24 * progress)
		star(point, (2 + i % 5) * energy, Color.WHITE if i % 3 else color)
	draw_set_transform(Vector2(center.x - 65, 505), 0, Vector2(1, .08))
	for i in 6:
		draw_circle(Vector2.ZERO, (150 - 18 * i) * progress, Color(color, .065 * energy))
	draw_set_transform(Vector2.ZERO)


func slash(skill, center, t, progress):
	var kind = skill.element
	var power = skill.intensity * .01 * minf(1.0, progress * 3) * (1 - smoothstep(2.03, 2.45, t))
	var size = skill.size_pct * .01
	var frame = [0, 1, 2, 3, 0, 0][kind]
	var source = Rect2(300 * 2 * (frame % 2) + 3, 400 * floor(frame / 2.0) + 4, 594, 392)
	if kind == 3:
		power *= .78 + .22 * cos(t * 85)
	if kind == 4:
		seal(center, 85 * size * progress, 1, GOLD)
	for i in 2 if kind == 5 else 1:
		var turn = (progress - 1) * .56 + i * .32
		draw_set_transform(center, turn, Vector2.ONE * size * (.25 + progress * .75 - i * .22))
		var modulate_color = Color("ffdf93") if kind == 4 else Color.WHITE
		modulate_color.a = clampf(power, 0, 1)
		draw_texture_rect_region(ATLAS, Rect2(-584, -303, 665, 346), source, modulate_color)
		draw_set_transform(Vector2.ZERO)


func impact(skill, center, contact):
	if contact < .04:
		return
	var kind = skill.element
	var tint = skill.COLORS[kind]
	var power = skill.intensity * .01
	for i in int(skill.density * .32):
		var ray = Vector2.RIGHT.rotated(i * 2.4)
		if kind == 1:
			ray.y = -abs(ray.y)
		var p = center + ray * (1 - contact * .76) * (85 + i % 6 * 16)
		var tip = p + ray * (10 + i % 7 * 9) * contact
		if kind == 2:
			var edge = ray.orthogonal() * 6 * contact
			draw_colored_polygon([p - edge, p + edge, tip], Color(tint, .85))
		elif kind == 3 and i % 3 == 0:
			var elbow = p.lerp(tip, .5) + ray.orthogonal() * 17
			beam(p, elbow, tint, 2)
			beam(elbow, tip, tint, 2)
		else:
			beam(p, tip, tint, power * 1.6)
	star(center, 52 * contact * power, Color.WHITE)
