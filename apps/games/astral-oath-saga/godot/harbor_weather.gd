extends RefCounted
## Wind and light stay attached to the 40 x 30 landscape as the cursor pans.
const CHIMNEYS=[Vector2(367,236),Vector2(557,243),Vector2(406,512),Vector2(631,512)]
const STREAM=[Vector2(1016,90),Vector2(1021,305),Vector2(1047,561),Vector2(1016,803)]

static func draw(c: Node2D, origin: Vector2, t: float, route: String, scale: float=1.0):
	var storm:=route=="rescue"
	var wind:=1.7 if storm else 1.0
	for chimney in CHIMNEYS:
		var base:Vector2=origin+chimney*scale
		if not Rect2(-60,0,740,430).has_point(base): continue
		for n in 9:
			var s:=fmod(t*.24+float(n)/9.0+chimney.x*.13,1.0)
			var p:=base+Vector2((s*s*29+sin(s*9+t)*s*6)*wind,-s*68)
			c.draw_circle(p,2.0+11*s,Color(.98,.93,.87,(1-s)*.19),true,-1,true)
	for i in 40:
		var xy:=Vector2(7+(i*43)%95,(i*71)%959)
		if i<16:
			xy=STREAM[i/4]+Vector2(9*sin(i*356.0),i%4*14)
		var p:=origin+xy*scale
		if not Rect2(-15,24,670,285).has_point(p): continue
		var q:=sin(t*2.6+i*37.3)
		var a:=maxf(0,q)
		p+=Vector2(2.5*sin(t+i*4.2),sin(t*2+i))
		c.draw_line(p-Vector2(4+a*3,0),p+Vector2(5+a,0),Color(1,.99,.86,.25+a*.7),1.1,true)
		if q>.5: c.draw_line(p-Vector2(0,3*a),p+Vector2(0,3*a),Color(1,1,.96,(a-.5)*1.7),1.1,true)
	# Long shadows and petals for the village, squalls on the rescue route.
	if route=="declined": c.draw_rect(Rect2(0,36,640,264),Color("ba55271d"))
	if storm: c.draw_rect(Rect2(0,36,640,264),Color("1825593a"))
	var rain:=PackedVector2Array()
	for i in (84 if storm else 22):
		var speed:=.66+float(i%7)/9
		var x:=fposmod(127*i+origin.x+t*speed*(66 if storm else 18),656.0)-8
		var y:=fposmod(1021*i+origin.y+t*speed*(197 if storm else 9),264.0)+36
		if storm:
			rain.append(Vector2(x,y))
			rain.append(Vector2(x+2,y+7))
		else:
			var a:=t*speed+i*.43
			var p:=Vector2(x,y+5*sin(a*3))
			var d:=Vector2(1.9*cos(a*2.4),sin(a*3))
			var hue:=Color("ffef94bc") if i%2==0 else Color("ffbed1e3")
			c.draw_line(p-d,p+d,hue,1.7,true)
	if storm: c.draw_multiline(rain,Color(.74,.88,1,.27),.85,true)
