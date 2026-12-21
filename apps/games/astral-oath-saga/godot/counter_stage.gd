extends RefCounted

const HEROES = ["aren", "lia", "neri"]
const POSES = preload("res://assets/riposte.png")
const BASE = preload("res://assets/actors.webp")
const SKY = preload("res://assets/bridge.webp")
const ARCS = preload("res://assets/arcs.webp")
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


static func phase(t):
	if t < .24:
		return 0
	if t < .34:
		return 1
	if t < .63:
		return 2
	return 3


static func lift(row, t, attacking, hit):
	if not attacking and hit:
		return 0.0
	var weight = smoothstep(.21, .38, t) - smoothstep(.57, .74, t)
	return weight * ([29, 50, 34, 0][row] if attacking else [0, 63, 38, 0][row])


static func figure(c, u, i, actor, t, event, p):
	if u.id=="aren":
		preload("res://aren_motion.gd").draw(c,u,i,actor,t,event,p)
		return true
	var family = preload("res://frontier.gd").family(u.id)
	var row = HEROES.find(family)
	if family == "boss":
		row = 3
	if row < 0:
		if u.id == "guard" and not actor == i and event.get("target_hp", 1) == 0 and t > .66:
			c.draw_set_transform(Vector2(p.x, 272), 0, Vector2(1 if i == 1 else -1, 1))
			c.draw_texture_rect_region(POSES, Rect2(-85, -106, 170, 106), FRAMES[3][3])
			c.draw_set_transform(Vector2.ZERO)
			return true
		return false
	var striking = i == actor
	var evade = not striking and not event.hit
	var feet = Vector2(p.x, 271)
	if striking and family=="lia":
		feet.x-=(1-2*i)*36*(smoothstep(.11,.32,t)-smoothstep(.60,.88,t))
	if striking and family=="neri":
		feet.x+=(1-2*i)*18*(smoothstep(.12,.4,t)-smoothstep(.61,.85,t))
	var face = 1 if i == 0 else -1
	if row == 3:
		face *= -1
	var src = Rect2(0, 248 * row, 248, 248)
	var size = Vector2(165, 165)
	var alpha = 1.0
	if (striking or evade) and t >= .10 and t < .84:
		var frame = phase(t)
		if evade and row == 0:
			frame = 0 if t < .62 else 3
		if evade and row == 2:
			alpha = 1 - .8 * sin(PI * clampf((t - .22) / .54, 0, 1))
		feet.y -= lift(row, t, striking, event.hit)
		if striking and family=="neri":
			feet.y+=sin(t*PI*3)*4
		src = FRAMES[row][frame]
		size = src.size * [.61, .56, .53, .55][row]
		if striking and row == 0:
			feet.x += face * 69 * smoothstep(.28, .5, t) * (1 - smoothstep(.57, .82, t))
		if striking and row == 3:
			feet.x -= face * 60 * smoothstep(.28, .5, t) * (1 - smoothstep(.57, .82, t))
	elif not striking and event.hit and t >= .5 and (t < .78 or event.get("target_hp", 1) == 0):
		src = FRAMES[row][3]
		size = src.size * .56
	else:
		feet.y += 14
	c.draw_set_transform(Vector2(feet.x, 271), 0, Vector2(1, .15))
	c.draw_circle(Vector2.ZERO, 56, Color("160e2e99"))
	# Keep the boot anchor fixed while the upper silhouette reacts.
	var lean := 0.0
	if not striking:
		if evade:
			lean = -float(face) * .24 * (smoothstep(.32, .49, t) - smoothstep(.58, .84, t))
		elif event.hit:
			lean = -float(face) * .18 * (smoothstep(.49, .56, t) - smoothstep(.66, .82, t))
	c.draw_set_transform(feet.round(), lean, Vector2(face, 1))
	var tint = (
		Color(1, .62, .62, alpha)
		if not striking and event.hit and t >= .5 and t < .57
		else Color(1, 1, 1, alpha)
	)
	c.draw_texture_rect_region(
		BASE if src.size == Vector2(248, 248) else POSES,
		Rect2(Vector2(-size.x * .5, -size.y), size),
		src,
		tint * preload("res://frontier.gd").tint(u.id)
	)
	c.draw_set_transform(Vector2.ZERO)
	return true


static func trail(c, id, i, t, critical):
	if id != "aren" or t < .29 or t > .72:
		return
	var d = 1 - 2 * i
	var f = smoothstep(.29, .5, t)
	var tip = Vector2(140 + 360 * i + d * (125 + 214 * f), 205)
	c.draw_set_transform(tip, 0, Vector2(d, 1))
	var scale_factor = .52 + .48 * f
	c.draw_texture_rect_region(
		ARCS,
		Rect2(Vector2(-301, -143) * scale_factor, Vector2(337, 170) * scale_factor),
		Rect2(603 if critical else 3, 4, 594, 392),
		Color(1, 1, 1, f * (1 - smoothstep(.52, .72, t)))
	)
	c.draw_set_transform(Vector2.ZERO)
