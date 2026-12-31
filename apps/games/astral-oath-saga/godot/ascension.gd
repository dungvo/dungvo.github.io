extends RefCounted
## Class theatre. Presentation only. Progression and seals remain in TurnController.
const Art = preload("res://assets/ascension.webp")
const Stage = preload("res://battle_cinema.gd")
const Rules = preload("res://progression.gd")
const Order = ["aren","lia","neri","archer","taro","mira"]
# Source coordinates in the atlas's 720-unit design grid.
const Full = [Rect2(0,0,222,339),Rect2(225,0,251,338),Rect2(479,0,241,341),
	Rect2(0,352,222,368),Rect2(224,340,245,380),Rect2(470,348,250,372)]
const Faces = [Rect2(75,12,84,84),Rect2(310,10,86,86),Rect2(551,17,84,84),
	Rect2(88,374,88,88),Rect2(300,356,92,92),Rect2(547,371,88,88)]
const Palette = ["78caff","7ff6d8","ffdd83","bded76","7ae6ff","eda2ff"]
const Verse = [
	"Ta sẽ mở đường bằng thanh kiếm này.",
	"Gió đổi chiều rồi. Đến lượt ta.",
	"Ánh sao sẽ đưa mọi người về nhà.",
	"Từ nay, ta tự chọn đích ngắm.",
	"Cứ đi đi. Ta sẽ giữ cây cầu.",
	"Trăng khuyết vẫn soi được lối về."
]
const Chime = [293.66,392.0,440.0,329.63,196.0,246.94]
const READY = 3.65
var id := ""
var preview := false
var menu := false
var time := 0.0
var glow: GradientTexture2D
var audio: AudioStreamPlayer
var sounds := {}
var index := 0

func init(host):
	audio = AudioStreamPlayer.new()
	host.add_child(audio)
	audio.volume_db = -10
	glow = GradientTexture2D.new()
	glow.width = 128
	glow.height = 128
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(.5,.5)
	glow.fill_to = Vector2(1,.5)
	glow.gradient = Gradient.new()
	glow.gradient.offsets = PackedFloat32Array([0,.17,.48,1])
	glow.gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,.66),Color(1,1,1,.22),Color(1,1,1,0)])

func music(i:int):
	if not sounds.has(i):
		var clip := AudioStreamWAV.new()
		clip.mix_rate = 22050
		clip.format = AudioStreamWAV.FORMAT_16_BITS
		var bytes := PackedByteArray()
		bytes.resize(2*clip.mix_rate*4)
		var notes = [[1,1.5,2,3],[1,1.25,1.5,2],[1,1.5,1.875,2],[2,1.5,1.25,2],[1,1,1.5,2],[2,1.875,1.5,3]][i]
		for n in range(bytes.size()/2):
			var value := 0.0
			for j in 4:
				var t:float = float(n)/clip.mix_rate - [0.02,.49,.97,1.62][j]
				if t < 0: continue
				var a:float = t*TAU*Chime[i]*notes[j]
				value += (sin(a)+.32*sin(a*2.01)+.16*sin(a*3.99))*minf(1,t*70)*exp(-t*(1.8 if j==3 else 3.4))
			bytes.encode_s16(n*2,int(clampf(value,-2,2)*15000))
		clip.data = bytes
		sounds[i] = clip
	audio.stream = sounds[i]
	audio.play()

static func region(r:Rect2) -> Rect2:
	return Rect2(r.position*Art.get_width()/720.0,r.size*Art.get_width()/720.0)

static func face(c,who:String,rect:Rect2):
	c.draw_rect(rect,Color("20344a"))
	c.draw_texture_rect_region(Art,rect,region(Faces[Order.find(who)]))

func start(who:String,demo:bool,with_audio:bool=true):
	if not id.is_empty() or not who in Order: return
	id = who
	index = Order.find(id)
	time = 0
	preview = demo
	if with_audio: music(index)

func click(pos):
	if not id.is_empty():
		if time < READY:
			time = READY
		else:
			audio.stop()
			id = ""
			menu = preview
		return
	if pos.y < 60 and pos.x>480:
		menu = false
		return
	for i in 6:
		if card(i).has_point(pos):
			start(Order[i],true)
			return

static func card(i:int) -> Rect2:
	return Rect2(19+(i%3)*203,68+floori(i/3.0)*137,195,128)

func light(c,p:Vector2,size:Vector2,col:Color,a:float):
	c.draw_texture_rect(glow,Rect2(p-size*.5,size),false,Color(col,clampf(a,0,1)))

func stars(c,accent:Color):
	c.draw_rect(Rect2(0,0,640,360),Color("080f22"))
	light(c,Vector2(430,145),Vector2(740,610),accent,.32)
	for i in 96:
		var p := Vector2(fposmod(127*i+time*2.0,640),fposmod(i*47-time*(3+i%4),360))
		var a := .49+.39*sin(time*2+i)
		c.draw_circle(p,.45+i%3*.24,Color(accent,a))
		if i%9==0:
			light(c,p,Vector2(18,14),accent,a*.55)

func draw_menu(c):
	stars(c,Color("828aff"))
	c.label(22,32,"Sảnh chuyển nghề",21,c.GOLD)
	c.label(22,53,"Chọn nhân vật để xem thử. Không tiêu hao Ấn Sao.",13)
	c.box(502,14,117,37)
	c.label(534,39,"Đóng ×",15)
	for i in 6:
		var who:String = Order[i]
		var r = card(i)
		var col := Color(Palette[i])
		c.draw_rect(r,Color("111d37"))
		light(c,r.get_center(),Vector2(204,140),col,.29)
		var src:Rect2 = Full[i]
		var size := src.size*108/src.size.y
		c.draw_texture_rect_region(Art,Rect2(r.position+Vector2(4,9),size),region(src))
		c.draw_rect(r,Color(col,.65),false,1)
		c.label(r.position.x+89,r.position.y+49,c.NAMES[who],17,col)
		c.label(r.position.x+89,r.position.y+73,Rules.CLASSES[who][0],13)
		c.label(r.position.x+89,r.position.y+105,"Xem  ›",13,c.GOLD)

func draw(c):
	if id.is_empty():
		draw_menu(c)
		return
	var t := time
	var col := Color(Palette[index])
	var reveal := smoothstep(1.43,2.16,t)
	var hit := exp(-absf(t-1.62)*5)
	var focus := Vector2(320+145*smoothstep(1.66,2.6,t),183)
	var src: Rect2 = Full[index]
	var job: Array = Rules.CLASSES[id]
	stars(c,col)
	light(c,focus,Vector2(380,382),col,.4+hit*.5)
	light(c,focus+Vector2(0,140),Vector2(330,52),col,.86)
	for i in 13:
		var a := i*.48+t*.08
		var p := focus+Vector2.RIGHT.rotated(a)*440
		var w := Vector2.RIGHT.rotated(a+PI*.5)*float(8+i%3*12)
		c.draw_colored_polygon(PackedVector2Array([focus,p-w,p+w]),Color(col,.035+.07*hit))
	effect(c,focus,col,t)
	var rise := sin(PI*clampf(t/1.65,0,1))
	var entry := 1.0-smoothstep(0.0,1.64,t)
	match id:
		"aren": focus.x -= 79*entry*entry
		"lia": focus.y -= 108*entry
		"neri": focus.y += 78*entry
		"archer": focus.x += 142*entry
		"taro": focus.y -= 88*entry + 6*hit*sin(t*67)
		"mira": focus += Vector2.RIGHT.rotated(t*3)*entry*97
	var size := src.size*(300+rise*19+hit*18)/src.size.y
	var dest := Rect2(focus-size*.5-Vector2(0,rise*10),size)
	if t < 2:
		c.draw_texture_rect_region(Art,dest,region(src),Color(.11,.14,.23,1))
	if reveal>0:
		var clip := Vector2(1,reveal)
		var start_at := Vector2.ZERO
		match id:
			"aren": clip = Vector2(reveal,1)
			"lia":
				clip = Vector2(reveal,1)
				start_at.x = (1-reveal)*.5
			"archer":
				clip = Vector2(reveal,1)
				start_at.x = 1-reveal
			"taro": start_at.y = 1-reveal
			"mira": start_at.y = (1-reveal)*.5
		var uv := region(src)
		var window := Rect2(dest.position+dest.size*start_at,dest.size*clip)
		c.draw_texture_rect_region(Art,window,Rect2(uv.position+uv.size*start_at,uv.size*clip))
		if reveal<1:
			var line := Vector2(315,47) if clip.x==1 else Vector2(47,370)
			var edge := window.end
			if clip.x==1:
				edge.x = focus.x
				if id=="taro": edge.y=window.position.y
			else:
				edge.y = focus.y
				if id=="archer": edge.x=window.position.x
			light(c,edge,line,col,1)
			if id in ["lia","mira"]:
				light(c,focus*2-edge,line,col,1)
	if t<2.2:
		light(c,focus,Vector2(138,510)*hit,col,hit)
		Stage.texture(c,Stage.BURST,focus,Vector2(450,450)*(.3+hit),hit,t*.3)
		c.draw_rect(Rect2(0,0,640,360),Color(col,.31*hit))
	for i in 46:
		var delta := fposmod(t*.43+i*.617,1)
		var angle := i*2.4+t*.19
		var r := 45+delta*202
		var p := focus+Vector2(cos(angle)*r,sin(angle)*r*.79)
		var alpha := sin(delta*PI)
		if i%4==0:
			light(c,p,Vector2(28,26),col,alpha*.9)
			c.draw_line(p-Vector2(0,5),p+Vector2(0,5),Color(col,alpha),1,true)
		c.draw_circle(p,1.5,Color(Color.WHITE,alpha))
	if t<2.3:
		c.draw_rect(Rect2(0,295,640,65),Color("081020e0"))
		c.label(175,322,Verse[index],16,c.PAPER)
		c.label(265,346,"Chạm để bỏ qua",12,col)
	else:
		var x := 34-260*(1-smoothstep(2.28,2.68,t))
		c.label(x,49,"X E M   T H Ử" if preview else "C H U Y Ể N   N G H Ề",13,col)
		c.label(x,94,c.NAMES[id],20,c.PAPER)
		c.label(x,137,job[0],32,c.GOLD)
		c.draw_line(Vector2(x,157),Vector2(x+245,157),Color(col,.7),1)
		if t>=2.68:
			c.label(x,187,"Công +%d     Thủ +%d     HP +%d" % [job[1],job[2],job[3]],16,c.PAPER)
		if t>=2.94:
			var skill = Rules.PROFILES[id][2]
			c.label(x,224,Rules.SKILLS[skill].name+" II",20,col)
			c.label(x,250,"+2 công   •   +10 điểm trúng   •   +1 lần",13,c.PAPER)
		if t>=READY:
			c.box(x,286,233,43,Color("203754"))
			c.label(x+22,314,"Xem nhân vật khác  ›" if preview else "Trở lại chiến trận  ›",16,c.GOLD)

func effect(c,p:Vector2,col:Color,t:float):
	var power := smoothstep(0,1.6,t)
	match id:
		"aren":
			for i in 5:
				var u := fposmod(t*.74+.2*i,1)
				var q := p+Vector2(-215+i*96+135*u,-230+455*u)
				c.draw_line(q-Vector2(42,145),q,Color(col,sin(PI*u)),2,true)
				light(c,q,Vector2(28,42),col,1)
			for side in [-1,1]:
				Stage.texture(c,Stage.SLASH,p,Vector2(395,356),.88,.5*t+side*1.3,side)
		"lia":
			for side in [-1,1]:
				for i in 12:
					var a:float = -.96+i*.102+.15*sin(t*3)-.6*(1-power)
					var v := Vector2(cos(a)*side,sin(a))
					var q := p+Vector2(33*side,-31)
					var tip := q+v*(174-i*6)*(.5+.5*power)
					var mid := q.lerp(tip,.6)
					var w := v.orthogonal()*9
					c.draw_colored_polygon(PackedVector2Array([q,mid-w,tip,mid+w]),Color(col,.32+i*.025))
					c.draw_line(q,tip,Color("fff8d4ac"),1,true)
		"neri":
			Stage.texture(c,Stage.MAGIC,p,Vector2.ONE*(225+power*132),.9,t*.39)
			for i in 8:
				var q := p+Vector2.RIGHT.rotated(t*.58+i*PI/4)*(102+power*56)
				Stage.texture(c,Stage.BURST,q,Vector2(57,57),.88,t)
				light(c,q,Vector2(54,54),col,1)
		"archer":
			for i in 4:
				var u := fposmod(t*.66+i*.25,1)
				var q := p+Vector2(-260+520*u,100-i*65+40*sin(u*PI))
				Stage.texture(c,Stage.ARROW,q,Vector2(190,47),sin(u*PI),.22-.44*u)
			for i in 32:
				var a := t*2+i*2.4
				var q := p+Vector2(173*cos(a),165-fposmod(t*125+i*31,330))
				var v := Vector2.RIGHT.rotated(a*2)*10
				var w := v.orthogonal()*.35
				c.draw_colored_polygon(PackedVector2Array([q-v,q-w,q+v,q+w]),Color(col,.7))
		"taro":
			for side in [-1,1]:
				for i in 4:
					var h := (240-33*i)*smoothstep(.2*i,1.5,t)
					var q := p+Vector2((83+24*i)*side,143-h)
					c.draw_rect(Rect2(q,Vector2(17,h)),Color("1d4268"))
					c.draw_line(q,q+Vector2(0,h),col,2)
					light(c,q,Vector2(35,60),col,.9)
			for i in 40:
				var u := fposmod(i*.418+t*.74,1)
				var q := p+Vector2((i%2*2-1)*u*(160+i%90),142-sin(PI*u)*(70+i*4))
				c.draw_line(q,q+Vector2(2,5),Color(c.GOLD,1-u),2)
		"mira":
			var q := p+Vector2(-34,-36)
			c.draw_circle(q,134*power,Color("ebc4ff"))
			c.draw_circle(q+Vector2(47,-14),127*power,Color("332d58"))
			for i in 3:
				c.draw_arc(q,140+i*14,t+i*2,t+i*2+2.6,50,Color(col,.75),1.5,true)
			for i in 5:
				var a := t*.77+i*TAU/5
				light(c,p+Vector2(cos(a)*158,sin(a)*145),Vector2(50,50),col,.9)
