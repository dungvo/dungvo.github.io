extends RefCounted
## Keep the left/right combatants fixed during counters. Only display committed events.
const Stage=preload("res://counter_stage.gd")
const Cinema=preload("res://battle_cinema.gd")
const Fx=preload("res://battle_fx.gd")
const Art=preload("res://harbor_art.gd")
const Progress=preload("res://progression.gd")
const STAGES=preload("res://assets/coast_stages.webp")
const COLORS={"maerin":"ffcd66","ilyra":"ce97ff","rian":"74ddff","borin":"ffb256","lyra":"60ffc1",
	"kiet":"ff5963","ysa":"55efff","sol":"ff9238","shade02":"ff5eab","shade03":"ffa85a","hunter01":"fb4953",
	"hunter02":"bf78fa","drake":"ff7b25","golem":"ffcf52","hydra":"e27aff","shade_lord":"5df7e8"}
const MOVES={"captain":"Lệnh truy kích","lance_a":"Kỵ thương","lance_b":"Kỵ thương",
	"horse_bow":"Phi tiễn","outrider":"Trọng kích","sable_a":"Chém","sable_b":"Chém","maerin":"Đâm thương","ilyra":"Tinh tú","rian":"Kỵ thương","borin":"Trọng chùy","lyra":"Thương gió",
	"kiet":"Song đao","ysa":"Băng châm","sol":"Hỏa dược","shade01":"Vồ mồi","shade02":"Huyết âm","shade03":"Kẹp giáp",
	"hunter01":"Phá giáp","hunter02":"Tiễn độc","drake":"Hỏa tức","golem":"Địa chấn","hydra":"Độc vụ",
	"shade_lord":"Kiếm hồn","aren":"Kiếm kích","lia":"Bắn cung","neri":"Tinh quang"}

static func draw(c, state: Dictionary):
	var event: Dictionary=state.event
	var t: float=state.beat
	var pair: Array=state.pair
	var index: int=state.index
	var a: Dictionary=pair[index]
	var d:=1-2*index
	var special: bool=event.skill_id!="" or a.get("boss",false)
	var ranged: bool=a.magic or a.min_range>1 or state.distance>1
	var advance:=Cinema.travel(t,ranged)
	var kick:float=sin(t*128.0)*maxf(0,1.0-absf(t-.54)*12.0)*(5 if special else 2) if event.hit else 0.0
	if not c.full_fx: kick=0.0
	var flare:=smoothstep(.17,.44,t)-smoothstep(.64,.94,t)
	var zoom:=flare*(12 if special else 5)
	c.draw_rect(Rect2(0,0,640,360),Color("071823"))
	var stage_rect:=Rect2(-9+kick+d*advance*5-zoom,39-zoom*.6,658+zoom*2,264+zoom)
	backdrop(c,stage_rect,state.places,state.distance)
	Cinema.stage(c,t,special)
	# Ambient light carries across the wind-up, hit stop, recoil and reply.
	if c.full_fx:
		for i in 23:
			var k:=.55+float(i%9)/9
			var p:=Vector2(fposmod(i*67+c.clock*16*k,640),284-fposmod(i*47+c.clock*18*k,204))
			c.draw_line(p,p+Vector2(1,1.5)*k,Color(1,.86,.53,.32+.24*sin(c.clock*3+i)),1.4,true)
	# A warm rim at the horizon and a cooler near plane separate the fighters.
	if c.full_fx:
		var ground:=PackedVector2Array([Vector2(0,208),Vector2(640,208),Vector2(640,295),Vector2(0,295)])
		var near:=Color("11153368")
		c.draw_polygon(ground,PackedColorArray([Color.TRANSPARENT,Color.TRANSPARENT,near,near]))
		if special:
			var halo:=Color("ffca77")
			halo.a=.26*flare
			Cinema.texture(c,Cinema.BURST,Vector2(140+index*360+d*advance*226,198),Vector2(295,270),halo.a,t*.56,d,halo)
	for i in [1-index,index]:
		var u: Dictionary=pair[i]
		var acting: bool=i==index
		var dir:=1-2*int(i)
		var x: float=140+360*i+kick
		if acting:
			x+=d*(advance*226.0-sin(PI*minf(t/.24,1))*13)
		else:
			x+=d*Cinema.recoil(t)*(18 if event.hit else 38)
		if u.id in Stage.HEROES:
			Stage.figure(c,u,i,index,t,event,Vector2(x,198))
			continue
		var dead: bool=not acting and event.target_hp==0
		var collapse:=smoothstep(.62,.96,t) if dead else 0.0
		var lift:=sin(advance*PI)*(33 if u.id in ["shade01","lyra","kiet"] else 10) if acting else 0.0
		if not acting and not event.hit: lift=sin(Cinema.recoil(t)*PI)*22
		if u.get("flying",false): lift+=10+sin(t*TAU)*7
		c.shadow(Vector2(x,271),45,Color("53273855"))
		var feet:=Vector2(x,271-lift+collapse*14)
		var tint:=Color("ff9380") if not acting and event.hit and t>=.5 and t<.61 else Color.WHITE
		tint.a=1.0-collapse
		var pose:=0
		if acting and t>.11 and t<.83: pose=2 if t<.36 else (3 if t<.68 else 1)
		if u.id=="shade01":
			c.draw_set_transform(feet,collapse*.36,Vector2(dir,1))
			c.wolf(Rect2(-87,-134,174,134),0 if pose==0 else (1 if pose==2 else 2),tint)
			c.draw_set_transform(Vector2.ZERO)
		else:
			var size:=183.0 if u.get("boss",false) else 150.0
			if c.full_fx and acting and special and advance>0:
				Art.frame(c,u.id,pose,feet-Vector2(d*25,0),size,dir,Color(1,.83,.64,.25*advance))
			Art.frame(c,u.id,pose,feet,size,dir,tint,-dir*collapse*.6)
	var family: String=a.id
	if a.id in ["hunter02","horse_bow"]: family="archer"
	elif a.id not in Stage.HEROES:
		family="neri" if ranged else ("guard" if a.id in ["maerin","lyra","rian","lance_a","lance_b"] else "boss")
	Stage.trail(c,a.id,index,t,event.critical)
	Cinema.strike(c,family,event.skill_id,index,t,event.hit,event.critical,event.weapon_id)
	Fx.passive(c,event.get("actor_passive",""),Vector2(140+360*index,103),t)
	var dst:=Vector2(500-index*360,186)
	var color:=Color(COLORS.get(a.id,"ffd594"))
	if c.full_fx and Art.has(a.id) and t>.27 and t<.73:
		var q:=smoothstep(.32,.52,t)
		var src:=Vector2(140+360*index,171)
		var opacity:=smoothstep(.27,.38,t)-smoothstep(.51,.73,t)
		if a.id=="horse_bow": pass
		elif ranged:
			var count:=3 if a.id in ["hydra","ysa"] else 1
			for k in count:
				var pos:=src.lerp(dst,q)+Vector2(0,sin(q*PI)*(k*30-32))
				Cinema.texture(c,Cinema.BURST,pos,Vector2(100,100),opacity,3*t,d,color)
		elif a.id in ["borin","golem"]:
			Cinema.texture(c,Cinema.BURST,dst+Vector2(0,54),Vector2(216,128)*q,opacity,0,d,color)
		else:
			Cinema.texture(c,Cinema.SLASH,dst-Vector2(d*48,0),Vector2(172,175),opacity,.4-q,d,color)
			if a.id=="kiet": Cinema.texture(c,Cinema.SLASH,dst-Vector2(d*60,0),Vector2(164,154),opacity,q+.5,-d,color)
	if c.full_fx and event.hit and t>.47 and t<.90:
		var flight:=clampf((t-.47)/.43,0,1)
		for i in 23:
			var velocity:=Vector2.from_angle(PI*2*i/23.0)*float(38+i*23%91)
			var point:=dst+velocity*flight+Vector2(0,74*flight*flight)
			var spark:=Color("ffdc8e").lerp(color,.34)
			spark.a=(1-flight)*.93
			c.draw_line(point,point+velocity*.065*(1-flight),spark,1.6,true)
	if t>=.5:
		var label: String=("−%d"%event.damage if event.hit else "NÉ")
		var point:=dst+Vector2(-23,-64-27*smoothstep(.5,.9,t))
		c.draw_string_outline(c.font,point,label,HORIZONTAL_ALIGNMENT_LEFT,-1,28,7,Color("14142b"))
		c.draw_string(c.font,point,label,HORIZONTAL_ALIGNMENT_LEFT,-1,28,c.GOLD if event.critical else c.CREAM)
	var h=c.hud
	for i in 2:
		var unit: Dictionary=pair[i]
		var hp:=int(unit.hp)
		if i!=index: hp=roundi(lerpf(hp,event.target_hp,smoothstep(.5,.77,t)))
		var x:=8+i*360
		var accent: Color=h.JADE if i==0 else h.ROSE
		h.frame(Rect2(x,7,264,58),accent)
		h.portrait(Rect2(x+8,14,44,44),unit.id)
		h.text(x+61,31,unit.name,15,h.AMBER,114)
		h.text(x+176,31,"%d / %d"%[hp,unit.max_hp],14)
		h.bar(x+61,41,190,10,float(hp)/unit.max_hp,accent)
		if i!=index and event.hit and t>.5 and t<.96:
			var trail:=lerpf(float(unit.hp),float(event.target_hp),smoothstep(.68,.96,t))
			var width:float=190.0*maxf(0,trail-hp)/unit.max_hp
			if width>0: c.draw_rect(Rect2(x+61+190.0*hp/unit.max_hp,41,width,10),Color("ffe1a1"))
	h.frame(Rect2(8,295,624,58))
	var name: String=MOVES.get(a.id,"Công kích")
	if event.skill_id!="": name=Progress.skill_stats(a,event.skill_id).name
	if event.weapon_id!="": Art.item(c,event.weapon_id,Rect2(21,302,44,44))
	else: h.portrait(Rect2(21,302,44,44),a.id)
	h.text(77,320,("Phản đòn   ·   " if event.side=="defender" else "")+name,17,h.AMBER)
	h.text(77,340,Progress.WEAPONS[event.weapon_id].name if event.weapon_id!="" else a["class"],13,h.MIST)
	h.text(417,329,("Chí mạng!" if event.critical else ("Trúng đòn" if event.hit else "Né đòn")) if t>=.5 else "Chuẩn bị",15,h.PAPER)
	h.text(521,329,"Bỏ qua  ›",14,h.JADE)

static func region_rect(id:int) -> Rect2:
	var size:=Vector2(STAGES.get_size())/Vector2(2,4)
	return Rect2(Vector2(id%2,id/2)*size+Vector2(4,4),size-Vector2(8,8))

static func backdrop(c:Node2D,area:Rect2,places:Array,distance:int):
	var left:=region_rect(places[0][7])
	var right:=region_rect(places[1][7])
	# Keep the same ground through counters. Blend two environments only
	# for cross-terrain ranged shots. Adjacent fights use the defender's ground.
	if distance<=1 or left==right:
		c.draw_texture_rect_region(STAGES,area,right)
		return
	c.draw_texture_rect_region(STAGES,area,left)
	# A short feather avoids a hard seam across the horizon.
	for i in 17:
		var x:=.36+i*.0175
		var width:=.0175 if i<16 else 1.0-x
		var dst:=Rect2(area.position+Vector2(area.size.x*x,0),Vector2(area.size.x*width+.25,area.size.y))
		var src:=Rect2(right.position+Vector2(right.size.x*x,0),Vector2(right.size.x*width,right.size.y))
		c.draw_texture_rect_region(STAGES,dst,src,Color(1,1,1,smoothstep(.36,.64,x)))
