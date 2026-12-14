extends Node2D
const GOLD = Color("f6d796")
const ATLAS = preload("res://arcs.webp")
var elapsed = 0.0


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


func slash(skill, target, t):
	var kind = skill.element
	var progress = smoothstep([1.17, 1.30, 1.18, 1.56, 1.25, 1.12][kind], 1.87, t)
	var power = skill.intensity * .01 * minf(1.0, progress * 3) * (1 - smoothstep(2.03, 2.45, t))
	var anchor = target - Vector2(52, 0)
	var size = skill.size_pct * .01
	var frame = [0, 1, 2, 3, 0, 0][kind]
	var source = Rect2(300 * 2 * (frame % 2) + 3, 400 * floor(frame / 2.0) + 4, 594, 392)
	var offset = (1 - progress) * 190
	var center = anchor - Vector2(offset, 0)
	if kind == 3:
		power *= .78 + .22 * cos(t * 85)
	if kind == 1:
		center.y += offset * .45
	if kind == 4:
		seal(center, 85 * size * progress, 1, GOLD)
	for i in 2 if kind == 5 else 1:
		var turn = (progress - 1) * .56 + i * .32
		draw_set_transform(center, turn, Vector2.ONE * size * (.60 + progress * .4 - i * .22))
		var modulate_color = Color("ffdf93") if kind == 4 else Color.WHITE
		modulate_color.a = clampf(power, 0, 1)
		draw_texture_rect_region(ATLAS, Rect2(-584, -303, 665, 346), source, modulate_color)
		draw_set_transform(Vector2.ZERO)


func impact(skill, center, contact):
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
