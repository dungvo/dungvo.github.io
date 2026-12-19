extends RefCounted
const Arc = preload("res://campaign.gd")
const PORTRAITS = preload("res://assets/cast.webp")
const LAND = preload("res://assets/fields.webp")
const FACE = {"aren":0,"lia":4,"neri":8,"ilyra":12,"maerin":13,"doan":14,"tich":15}
const TEAL = Color("88e4cb")
const INK = Color("101c30")
const AMBER = Color("ffd587")

static func fit(c, x, y, msg, size, width, ink=Color("fff1dc")):
	var font=ThemeDB.fallback_font
	while size>10 and font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width:
		size-=1
	c.label(x,y,msg,size,ink)

static func face(c, id, rect, mood=0):
	var i: int = FACE[id]
	if i<12: i+=clampi(mood,0,3)
	var unit := PORTRAITS.get_width()/4.0
	var source := Rect2(Vector2(i%4,floori(i/4.0))*unit+Vector2(4,4),Vector2.ONE*(unit-8))
	c.draw_texture_rect_region(PORTRAITS,rect,source)

static func stage(c):
	var n: int=c.game.stage
	var src: Rect2=[Rect2(3,3,762,474),Rect2(771,3,762,474),Rect2(3,483,762,538),Rect2(771,483,762,538)][n-2]
	c.draw_texture_rect_region(LAND,Rect2(10,36,448,288),src)
	for y in 9:
		for x in 14:
			if c.data.rows[y][x]=="#":
				var q = c.center(Vector2i(x,y))-Vector2(16,16)
				c.draw_rect(Rect2(q+Vector2(0,4),Vector2(32,28)),Color("15182adb"))
				for row in 3:
					for col in 2:
						var at=q+Vector2(col*16+1,row*8+3)
						c.draw_rect(Rect2(at,Vector2(15,7)),Color("63526a") if n==5 else Color("886349"))
						c.draw_line(at,at+Vector2(14,0),Color("ffe5a587"))
				for col in 3:
					c.draw_rect(Rect2(q+Vector2(col*12,1),Vector2(8,6)),Color("bbb3a1"))
	if n==2:
		for i in 9:
			var p=Vector2(44+fposmod(86*i+5*c.clock,368),70+i*26)
			c.ritual.light(c,p,Vector2(122,46),Color("9de6ed"),.17)
	markers(c)

static func marker(c, cell, caption, color):
	var p=c.center(cell)
	var here: bool = c.at(cell)!=""
	var x=p.x-15
	var y=p.y-15
	c.draw_rect(Rect2(x,y,30,30),Color(color,.21))
	c.draw_rect(Rect2(x,y,30,30),color,false,2)
	var w=maxi(30,roundi(ThemeDB.fallback_font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,11).x)+8)
	var origin=p+Vector2(-w*.5,-36 if here else -9)
	c.draw_rect(Rect2(origin,Vector2(w,17)),Color("10182cf4"))
	c.draw_rect(Rect2(origin,Vector2(w,1)),color)
	fit(c,origin.x+4,origin.y+13,caption,11,w-6,color)

static func markers(c):
	var g = c.game
	match g.stage:
		2:
			marker(c,Arc.COTTAGE,"Tích",TEAL)
			if not g.visited.has(Arc.CACHE): marker(c,Arc.CACHE,"Dập",AMBER)
			for who in ["sentry","scout"]:
				if c.unit(who).has("hidden"): marker(c,c.unit(who).cell," ! ",c.RED)
		3:
			marker(c,Arc.KEEP,"Cổng",TEAL)
			for cell in Arc.SHELTERS:
				var safe = g.visited.has(cell)
				marker(c,cell,"An" if safe else "Cứu",TEAL if safe else AMBER)
		4:
			for j in 2:
				var p=c.center(Arc.FLAGS[j])
				var ink=Color("65eaff") if j==0 else Color("ff775d")
				c.draw_line(p+Vector2(-11,-29),p+Vector2(-11,2),AMBER,2)
				c.draw_colored_polygon(PackedVector2Array([p+Vector2(-10,-29),p+Vector2(16,-24+2*sin(c.clock*4)),p+Vector2(-10,-16)]),ink)
				marker(c,Arc.FLAGS[j],"Lyr" if j==0 else "Vael",ink)
		5:
			marker(c,Arc.BELL,"Chuông",AMBER if g.second_phase else Color("bdc5dc"))
			if c.unit("doan").hp>0:
				marker(c,c.unit("doan").cell,"Pha II" if g.second_phase else "Giáp",c.RED)

static func objective(c):
	var g=c.game
	var extra=""
	match g.stage:
		2: extra="Có bản dập" if g.visited.has(Arc.CACHE) else "Phụ • tìm bản dập"
		3: extra="Đã cứu %d/3 · cần 2" % g.saved_houses()
		4: extra="Lyr ↑   ·   Vael ↓"
		5: extra="hoặc rung chuông" if g.second_phase else "Giáp vỡ ở 18 HP"
	fit(c,478,54,"Hạ Doãn" if g.second_phase else Arc.MAPS[g.stage].goal,14,146)
	fit(c,478,73,extra,13,146,AMBER)

static func dialogue(c):
	var line: Array=c.lines[0]
	var t: int = c.game.stage
	var id: String=line[0]
	var emotion: int = line[3] if line.size()>3 else (1 if c.opening and id=="neri" else 0)
	c.draw_rect(Rect2(0,0,640,360),Color("070e2080"))
	if c.opening and t==1:
		c.box(14,12,211,42,Color("245566"))
		fit(c,26,38,"Đổi sang bản nhỏ 14 × 9" if c.wide else "Đổi sang bản lớn 22 × 9",14,190,TEAL)
		c.box(232,12,162,42,Color("644224"))
		c.label(244,38,"Xem chuyển nghề",15,AMBER)
		if c.record:
			c.box(402,12,222,42,Color("255044"))
			c.label(420,38,"Mở trại đã lưu    ›",16,TEAL)
	if c.opening:
		c.box(14,136,612,39,Color("10213bea"))
		var brief = ("Hạ ba tướng hoặc đưa Neri sang bờ đông." if c.wide else "Hạ Korr hoặc hộ tống Neri qua cầu.") if t==1 else Arc.MAPS[t].hint
		fit(c,28,161,brief,14,580,AMBER)
	c.box(14,187,612,161,INK)
	c.draw_rect(Rect2(23,196,140,142),Color("071121"))
	if FACE.has(id):
		face(c,id,Rect2(25,198,136,138),emotion)
	else:
		c.portrait(id,25,198,136)
	c.draw_rect(Rect2(24,197,138,140),AMBER,false)
	c.label(178,218,c.NAMES[id],19,AMBER)
	fit(c,386,217,"%02d   /   %s" % [t,Arc.TITLES[t].to_upper()],13,220,TEAL)
	c.draw_line(Vector2(178,229),Vector2(607,229),Color("3c5369"))
	for j in 2:
		fit(c,178,253+j*24,line[j+1],16,427)
	if c.parley and c.lines.size()==1:
		c.box(172,298,154,40,Color("226456"))
		c.label(186,324,"Kết nạp Rin",15,AMBER)
		c.box(338,298,250,40)
		c.label(356,324,"Để sau • Rin vẫn là địch",14)
	else:
		var prompt = "Tiếp tục" if c.lines.size()>1 else ("Đến trại" if c.ended else ("Vào trận" if c.opening else "Tiếp tục"))
		c.label(178,323,"Chuẩn bị…" if c.locked else prompt+"   ›",15,TEAL)
		if not c.locked: c.label(466,323,"Chạm  /  Enter",12,Color("b9c6d9"))

static func camp(c):
	var r:Dictionary=c.record
	var n:int=r.get("stage",1)
	var h:Dictionary=r.get("history",{})
	c.draw_rect(Rect2(0,0,640,360),Color("081226e6"))
	c.box(23,11,594,338)
	fit(c,44,40,("HẾT HỒI I" if n==5 else "QUA MÀN %02d"%n)+"    /    "+Arc.TITLES[n].to_upper(),20,432,AMBER)
	c.label(510,39,"Chưa lưu" if c.ended and not c.saved else "Đã lưu",13,TEAL)
	var note = "Hộ tống Neri" if r.objective=="alternate" else "Hạ chỉ huy"
	match n:
		2: note="Bản dập +1 Ấn" if h.rubbing else "Cứu thợ khắc"
		3: note="Cứu %d/3 nhà"%h.houses
		4: note=c.NAMES[h.banner]+" gia nhập"
		5: note="Lời khai có nhân chứng" if h.witness else ("Doãn đầu thú" if h.bell else "Doãn đã ngã")
	fit(c,45,63,"%s   •   %d lượt    •    %d vàng    •    Ấn Sao ×%d"%[note,r.round,r.gold,r.seals],14,550)
	var i=0
	for id in r.team:
		var u:Dictionary=r.team[id]
		var x=43+(i%2)*280
		var y=76+floori(i/2.0)*42
		c.draw_rect(Rect2(x,y,268,39),Color("1d3249"))
		c.portrait(id,x+2,y+2,35)
		fit(c,x+44,y+16,c.NAMES[id]+"   ·   "+u.progression.get("job","Đồng minh"),13,218,AMBER)
		fit(c,x+44,y+32,"LV %d   EXP %d    HP %d/%d"%[u.progression.level,u.progression.xp,u.hp,u.max_hp] if u.hp>0 else "Đã ngã xuống",12,218,TEAL if u.hp>0 else c.RED)
		i+=1
	fit(c,45,264,"Đội còn sống hồi HP và lượt kỹ năng. Giữ trang bị, cấp, vàng và Ấn." if n<5 else "Đài thứ bảy vừa đáp lời. Câu chuyện sẽ tiếp diễn sau màn 05.",13,551,TEAL)
	c.box(45,280,293,45)
	c.label(112,308,"Về đầu Cầu Tro",15)
	c.box(353,280,242,45,Color("245e57"))
	fit(c,365,308,"Tới "+Arc.TITLES[n+1]+"  ›" if n<5 else "Xem lại hồi kết   ›",16,218,AMBER)
