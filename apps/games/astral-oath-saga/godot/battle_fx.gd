extends RefCounted
# Original procedural weapon art and event-driven VFX; no combat rule changes.
const COLORS := {"crescent": Color("65ddff"), "aim": Color("ffd36c"), "starlight": Color("b6a3ff"), "aren": Color("69e8b4"), "lia": Color("ffce62"), "neri": Color("8dffc7"), "guard": Color("f4a975")}
const NAMES := {"iron_sword":"Kiếm sắt","silver_sword":"Kiếm bạc","hunter_bow":"Cung săn","war_bow":"Chiến cung","ash_staff":"Trượng tro","star_staff":"Trượng sao","guard_spear":"Thương thép","boss_blade":"Trọng kiếm"}
static func default_weapon(actor: String) -> String:
	return {"aren":"iron_sword","lia":"hunter_bow","neri":"ash_staff","archer":"hunter_bow","guard":"guard_spear","boss":"boss_blade"}.get(actor,"iron_sword")
static func weapon_name(id: String) -> String:
	return NAMES.get(id, "Vũ khí")

static func weapon(c: Node2D, pos: Vector2, id: String, scale_factor: float, facing: int = 1, travel: float = 0.0) -> void:
	var rare := id in ["silver_sword","war_bow","star_staff"]
	var tint := Color("91eaff") if rare else Color("d8d1bd")
	c.draw_set_transform(pos, -0.25 - travel * .45 if facing == 1 else .25 + travel * .45, Vector2(facing * scale_factor, scale_factor))
	if "bow" in id:
		c.draw_arc(Vector2(-12,0), 29, -1.1, 1.1, 32, Color("382737"), 8,true)
		c.draw_arc(Vector2(-12,0), 29, -1.1, 1.1, 32, Color("be8b48"), 5,true)
		c.draw_arc(Vector2(-12,0), 30, -1.1, 1.1, 32, tint, 1.5,true)
		c.draw_polyline(PackedVector2Array([Vector2(1,-26),Vector2(-11,0),Vector2(1,26)]),Color("fff0bc"),1.3,true)
	elif "staff" in id:
		c.draw_line(Vector2(-12,28),Vector2(8,-20),Color("3a293b"),7,true)
		c.draw_line(Vector2(-12,28),Vector2(8,-20),Color("bd8b58"),3,true)
		c.draw_arc(Vector2(9,-23),11,0,TAU,32,Color("f4c977"),3,true)
		c.draw_colored_polygon(PackedVector2Array([Vector2(9,-37),Vector2(18,-23),Vector2(9,-10),Vector2(0,-23)]),tint)
		c.draw_line(Vector2(9,-34),Vector2(9,-13),Color.WHITE,1.5,true)
	else:
		var length := 52.0 if id == "guard_spear" else 40.0
		c.draw_line(Vector2(-19,16),Vector2(2,-3),Color("543447"),6,true)
		c.draw_line(Vector2(-19,16),Vector2(2,-3),Color("a7784c"),3,true)
		c.draw_colored_polygon(PackedVector2Array([Vector2(-5,-1),Vector2(3,6),Vector2(length,-length*.65),Vector2(length+5,-length*.85),Vector2(length-8,-length*.82)]),Color("34405c"))
		c.draw_colored_polygon(PackedVector2Array([Vector2(-2,-1),Vector2(3,3),Vector2(length+3,-length*.83),Vector2(length-8,-length*.78)]),tint)
		c.draw_line(Vector2(1,0),Vector2(length+1,-length*.82),Color.WHITE,1.3,true)
		c.draw_line(Vector2(-9,-8),Vector2(10,9),Color("e9b96b"),4,true)
		c.draw_circle(Vector2(-19,16),3,Color("e9b96b"))
	c.draw_set_transform(Vector2.ZERO)

static func skill_icon(c: Node2D, pos: Vector2, id: String, s: float) -> void:
	var color: Color = COLORS.get(id, Color("e5c285"))
	c.draw_circle(pos, 13*s, Color("111a30"))
	c.draw_arc(pos, 13*s, 0, TAU, 28, color, 1.5,true)
	for i in 4:
		var d := Vector2.RIGHT.rotated(i*PI/2)
		c.draw_line(pos+d*8*s,pos+d*11*s,color,1.5,true)
	if id in ["crescent","aren"]:
		c.draw_arc(pos+Vector2(-3,0)*s,7*s,-1.6,1.6,24,color,3,true)
	elif id in ["aim","lia"]:
		c.draw_circle(pos,4*s,color)
	else:
		star(c,pos,8*s,0.0,color)

static func star(c: Node2D, p: Vector2, radius: float, angle: float, color: Color) -> void:
	if radius < 0.5:
		return
	var points := PackedVector2Array()
	for i in 10:
		points.append(p + Vector2.RIGHT.rotated(angle + i*TAU/10)*radius*(1.0 if i%2==0 else .28))
	c.draw_colored_polygon(points,color)

static func crescent(c: Node2D, p: Vector2, radius: float, direction: int, angle: float, color: Color, opacity: float) -> void:
	var points := PackedVector2Array()
	for i in 37:
		var t := float(i)/36.0
		var a := angle + lerpf(-1.35,1.35,t)
		points.append(p + Vector2(cos(a)*direction,sin(a))*radius)
	for i in range(35,0,-1):
		var t := float(i)/36.0
		var a := angle + lerpf(-1.35,1.35,t)
		points.append(p + Vector2(cos(a)*direction,sin(a))*(radius-25*sin(PI*t)))
	c.draw_colored_polygon(points,Color(color.r,color.g,color.b,opacity))
	var edge := PackedVector2Array()
	for i in 37:
		var a := angle + lerpf(-1.35,1.35,float(i)/36)
		edge.append(p+Vector2(cos(a)*direction,sin(a))*radius)
	c.draw_polyline(edge,Color(1,1,1,opacity),2,true)

static func strike(c: Node2D, actor: String, skill: String, index: int, beat: float, hit: bool, critical: bool) -> void:
	var d := 1-2*index
	var source := Vector2(140+index*360,182)
	var dest := Vector2(140+(1-index)*360,182)
	var t := smoothstep(.30,.50,beat)
	var fade := sin(PI*clampf((beat-.12)/.72,0,1))
	var color: Color = COLORS.get(skill, Color("f2c587"))
	if actor == "neri":
		color = COLORS.starlight if skill != "" else Color("72dfec")
		if beat < .48:
			for j in 3:
				c.draw_arc(source+Vector2(0,79), (26+j*10)*fade, 0,TAU,56,Color(color,.68),2,true)
			for i in 8:
				star(c,source+Vector2.RIGHT.rotated(i*TAU/8+beat*5)*48*fade,5+8*fade,beat*4,Color(color,fade))
		if beat > .25 and beat < .56:
			var projectile := source.lerp(dest,t)
			for j in 4:
				c.draw_circle(projectile-Vector2(d*j*11,0),18-j*3,Color(color,.13*(4-j)))
			star(c,projectile,25 if skill != "" else 13,beat*8,Color.WHITE)
	elif actor in ["lia","archer"]:
		if beat < .45 and skill != "":
			c.draw_arc(dest,lerpf(65,19,t),0,TAU,56,Color(color,fade),3,true)
			for i in 4:
				var ray := Vector2.RIGHT.rotated(i*PI/2)
				c.draw_line(dest+ray*25,dest+ray*43,color,2,true)
		if beat >= .31 and beat < .55:
			var projectile := source.lerp(dest,t)
			for j in 4:
				c.draw_line(projectile-Vector2(d*(105-j*16),j-2),projectile,Color(color,.18+j*.16),10-j*2,true)
			star(c,projectile,13,0,Color.WHITE)
	elif beat > .27 and beat < .72:
		if actor == "guard":
			c.draw_line(dest-Vector2(d*130,0),dest,Color("f2b56a"),8*fade,true)
			c.draw_line(dest-Vector2(d*100,0),dest,Color(1,1,1,fade),2,true)
		else:
			var p := dest-Vector2(d*78,0)
			var a := lerpf(-.9,.8,t)
			crescent(c,p,92 if skill!="" else 65,d,a,color,fade*.78)
			if skill!="":
				crescent(c,p+Vector2(-d*26,17),116,d,a-.32,Color("4486e9"),fade*.55)
	if hit and beat >= .5 and beat < .88:
		var q := clampf((beat-.5)/.38,0,1)
		var intensity := (1-q)*(1.25 if critical else 1.0)
		c.draw_arc(dest,18+q*98,0,TAU,56,Color(color,intensity*.8),3,true)
		if skill != "":
			c.draw_arc(dest,8+q*75,0,TAU,56,Color(1,1,1,intensity*.65),2,true)
		for i in 18:
			var ray := Vector2.RIGHT.rotated(i*2.399)
			var point := dest+ray*(12+q*(45+i%5*12))
			star(c,point,5*intensity, q*4+i,Color(color,intensity))
		star(c,dest, (40 if skill!="" else 23)*intensity, .35,Color(1,1,1,intensity))

static func passive(c: Node2D, id: String, pos: Vector2, beat: float) -> void:
	if id not in ["aren","lia"] or beat > .46:
		return
	var color: Color = COLORS[id]
	var y := pos.y - beat*16
	c.draw_rect(Rect2(pos.x-70,y-14,140,28),Color("0a172be8"))
	c.draw_rect(Rect2(pos.x-70,y-14,140,28),color,false,1)
	skill_icon(c,Vector2(pos.x-53,y),id,.8)
	c.draw_string(ThemeDB.fallback_font,Vector2(pos.x-38,y+4),"Kiên định +2 THỦ" if id=="aren" else "Mắt ưng +10 HIT",HORIZONTAL_ALIGNMENT_LEFT,-1,11,color)
	c.draw_arc(pos+Vector2(0,88),52+sin(beat*TAU)*6,0,TAU,48,Color(color,.65),2,true)

static func healing(c: Node2D, pos: Vector2, t: float) -> void:
	var q := clampf(t,0,1)
	var a := 1-q
	c.draw_arc(pos,10+q*35,0,TAU,48,Color(.4,1,.7,a),2,true)
	for i in 8:
		star(c,pos+Vector2.RIGHT.rotated(i*TAU/8+q*2)*(12+q*22)+Vector2(0,-q*20),5*a,0,Color(.7,1,.8,a))
