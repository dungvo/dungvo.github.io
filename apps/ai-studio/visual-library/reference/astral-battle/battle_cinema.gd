extends RefCounted
## Texture-based original battle art. Pure timing helpers; no simulation mutations.
const SLASH = preload("res://assets/fx/moon_blade.svg")
const ARROW = preload("res://assets/fx/sun_arrow.svg")
const BURST = preload("res://assets/fx/impact_bloom.svg")
const MAGIC = preload("res://assets/fx/astral_sigil.svg")

static func travel(beat: float, ranged: bool) -> float:
	if ranged:
		return 0.0
	return smoothstep(.24,.48,beat) - smoothstep(.64,.94,beat)

static func recoil(beat: float) -> float:
	return smoothstep(.50,.59,beat) - smoothstep(.64,.85,beat)

static func pose(beat: float) -> int:
	if beat < .12 or beat > .84:
		return 0
	if beat < .39:
		return 1
	return 2

static func texture(c: Node2D, tex: Texture2D, p: Vector2, size: Vector2, alpha: float, rotation: float = 0.0, flip: int = 1, tint: Color = Color.WHITE) -> void:
	if alpha <= 0.0:
		return
	c.draw_set_transform(p.round(), rotation, Vector2(flip,1))
	var color := Color(tint.r,tint.g,tint.b,clampf(alpha,0,1))
	c.draw_texture_rect(tex,Rect2(-size*.5,size),false,color)
	c.draw_set_transform(Vector2.ZERO)

static func stage(c: Node2D, beat: float, special: bool) -> void:
	if special:
		var dark := (smoothstep(.10,.33,beat)-smoothstep(.59,.90,beat))*.22
		c.draw_rect(Rect2(0,0,640,298),Color(.035,.045,.12,dark))
	for i in 9:
		var x := fmod(float(i*97)+beat*38,640.0)
		var y := 120.0+float(i*43%140)
		c.draw_circle(Vector2(x,y),1.0,Color(1,.78,.42,.30))

static func strike(c: Node2D, actor: String, skill: String, index: int, beat: float, hit: bool, critical: bool, weapon_id: String) -> void:
	var d := 1-2*index
	var src := Vector2(140+360*index,181)
	var dst := Vector2(140+360*(1-index),182)
	var special := skill != ""
	var q := smoothstep(.32,.50,beat)
	var charge := smoothstep(.10,.30,beat)*(1-smoothstep(.38,.51,beat))
	var release := smoothstep(.32,.42,beat)*(1-smoothstep(.51,.72,beat))
	if actor == "neri":
		if charge > 0.0:
			texture(c,MAGIC,src+Vector2(38*d,1),Vector2(112,112),charge*.85,-beat*2)
			texture(c,MAGIC,src+Vector2(0,80),Vector2(116,31),charge*.7)
		if beat >= .30 and beat < .56:
			var p := (src+Vector2(48*d,-28)).lerp(dst,q)
			for i in range(3,0,-1):
				texture(c,MAGIC,p-Vector2(d*i*22,0),Vector2(54,54)*(.5+i*.13),.13,beat*5)
			texture(c,MAGIC,p,Vector2(100,100) if special else Vector2(65,65),.96,beat*5)
	elif actor in ["lia","archer"]:
		if special and charge > 0.0:
			texture(c,BURST,src+Vector2(43*d,0),Vector2(72,72),charge*.48,beat)
			c.draw_arc(dst,lerpf(35,13,smoothstep(.15,.34,beat)),0,TAU,40,Color(1,.8,.46,charge*.55),1.2,true)
		if beat >= .33 and beat < .56:
			var p := (src+Vector2(55*d,-34 if actor=="lia" else -4)).lerp(dst,q)
			texture(c,ARROW,p-Vector2(55*d,0),Vector2(166,63) if special else Vector2(115,37),1,0,d)
	elif actor == "guard":
		if release > 0.0:
			texture(c,ARROW,dst-Vector2(68*d,0),Vector2(155,49),release,.02,d,Color("f6d4a8"))
	else:
		if charge > 0.0 and special:
			var hand := src+Vector2(d*(46+180*travel(beat,false)),0)
			texture(c,BURST,hand,Vector2(66,66),charge*.6)
		if release > 0.0 and actor != "aren":
			var slash_center := dst-Vector2(d*54,8)
			var tint := Color("bcecff") if weapon_id=="silver_sword" or special else Color("ffe4ba")
			texture(c,SLASH,slash_center,Vector2(198,198) if special else Vector2(128,128),release,lerpf(-.45,.2,q)*d,d,tint)
			if special:
				texture(c,SLASH,slash_center+Vector2(-d*22,12),Vector2(235,235),release*.39,lerpf(-.65,.1,q)*d,d,Color("6095df"))
	if hit and beat >= .50 and beat < .88:
		var elapsed := clampf((beat-.5)/.38,0,1)
		var fade := 1.0-elapsed
		var s := (112.0 if special else 74.0)*(1+elapsed*.8)*(1.3 if critical else 1.0)
		texture(c,BURST,dst,Vector2(s,s),fade*.92,elapsed*.3,1,Color("d4c0ff") if actor=="neri" else Color.WHITE)
		if actor=="neri" and special:
			texture(c,MAGIC,dst,Vector2(s*1.3,s*1.3),fade*.6,-elapsed)
		for i in 10:
			var ray := Vector2.RIGHT.rotated(i*2.399)
			var p := dst+ray*(12+elapsed*(35+i%4*12))
			c.draw_line(p,p+ray*9*fade,Color(1,.88,.64,fade*.75),1.2,true)
