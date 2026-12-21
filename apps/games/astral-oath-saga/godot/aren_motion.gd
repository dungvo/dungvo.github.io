extends RefCounted
## Pose, boot pivot and travel share one combat clock. Events come from CombatRules.
const SHEET = preload("res://assets/aren_motion.webp")
const FRAMES = [
	Rect2(0,3,264,349),Rect2(366,75,278,277),Rect2(718,0,305,352),Rect2(1072,80,362,265),
	Rect2(0,450,418,260),Rect2(394,444,336,270),Rect2(748,364,279,349),Rect2(1119,410,280,304),
	Rect2(0,753,321,299),Rect2(373,812,278,240),Rect2(695,933,410,120),Rect2(1095,734,319,300)]
const ROOT = [183,153,159,201,140,153,174,146,182,141,192,164]

static func pose(t: float, attack: bool, hit: bool, fallen: bool) -> int:
	if attack:
		if t<.09: return 0
		if t<.22: return 1
		if t<.33: return 2
		if t<.45: return 3
		if t<.56: return 4
		if t<.69: return 5
		if t<.86: return 3
		return 6 if t<.96 else 0
	if not hit:
		if t<.23 or t>.92: return 0
		if t<.32 or t>.77: return 1
		if t<.55: return 7
		return 11 if t<.71 else 7
	if t<.5: return 6
	if fallen:
		return 8 if t<.61 else (9 if t<.8 else 10)
	return 8 if t<.69 else (1 if t<.83 else 6)

static func draw(c, u, side: int, actor: int, t: float, event: Dictionary, p: Vector2):
	var attack := actor==side
	var down: bool = not attack and event.hit and event.get("target_hp",1)==0
	var i := pose(t,attack,event.hit,down)
	var src: Rect2=FRAMES[i]
	var k := .46
	var d := 1 if side==0 else -1
	var base := Vector2(p.x,271)
	if attack:
		# Push off after raising the sword. The blade reaches the target at t=.50.
		var push := smoothstep(.32,.465,t)-smoothstep(.69,.88,t)
		base.x = 140+side*360+d*(238*push-8*sin(PI*minf(1,t/.32)))
		base.y -= 15*sin(PI*clampf((t-.32)/.145,0,1))+10*sin(PI*clampf((t-.69)/.19,0,1))
	elif not event.hit:
		var hop := clampf((t-.55)/.16,0,1)
		base.y-=36*sin(PI*hop)
		base.x=140+side*360-d*31*(smoothstep(.54,.67,t)-smoothstep(.72,.9,t))
	elif down:
		base.x=140+side*360-d*minf(22,smoothstep(.5,.64,t)*22)
	c.draw_set_transform(Vector2(base.x,272),0,Vector2(1,.14))
	c.draw_circle(Vector2.ZERO,68 if down else 53,Color("100c26a0"))
	c.draw_set_transform(base.round(),0,Vector2(d,1))
	var tint := Color("ff9894") if not attack and event.hit and t>=.5 and t<.566 else Color.WHITE
	if u.get("progression",{}).has("job"):
		c.draw_texture_rect_region(SHEET,Rect2(Vector2(-ROOT[i],-src.size.y)*k+Vector2(-3,-2),src.size*k),src,Color("60daffc0"))
	c.draw_texture_rect_region(SHEET,Rect2(Vector2(-ROOT[i],-src.size.y)*k,src.size*k),src,tint)
	c.draw_set_transform(Vector2.ZERO)
