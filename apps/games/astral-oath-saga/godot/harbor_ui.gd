extends RefCounted
## Logical coordinates match the 640x360 board. Text renders at canvas resolution.
const Atlas=preload("res://harbor_art.gd")
const FACES = preload("res://character_art.gd")
const CAST = preload("res://assets/harbor_cast.webp")
const AMBER := Color("ffd985")
const PAPER := Color("fff7dc")
const MIST := Color("b9d6d9")
const JADE := Color("70f1c5")
const ROSE := Color("ff937c")
const NIGHT := Color("0a1726")
const COPPER := Color("bf9352")
const NPC := {"Bác lái thuyền":0,"Bà lão":1,"Thợ rèn":2,"Trưởng làng":0,"Thầy thuốc":1}
const SPEAKER := {"Maerin":"maerin","Ilyra":"ilyra","Aren":"aren","Lia":"lia","Neri":"neri","Hai người":"neri","Varen":"captain"}
var canvas: Node2D
var font := ThemeDB.fallback_font
func _init(node: Node2D):
	canvas = node

func text(x:float, y:float, s:String, size:int=14, col:Color=PAPER, w:float=-1, align:=HORIZONTAL_ALIGNMENT_LEFT):
	canvas.draw_string(font,Vector2(x,y),s,align,w,size,col)

func center(r:Rect2, s:String, size:int=14, col:Color=PAPER):
	text(r.position.x,r.get_center().y+size*.35,s,size,col,r.size.x,HORIZONTAL_ALIGNMENT_CENTER)

func diamond(p:Vector2,r:float,col:Color):
	canvas.draw_colored_polygon(PackedVector2Array([p+Vector2(0,-r),p+Vector2(r,0),p+Vector2(0,r),p+Vector2(-r,0)]),col)

func cut(r:Rect2,b:float) -> PackedVector2Array:
	var a:=r.position
	var z:=r.end
	return PackedVector2Array([a+Vector2(b,0),Vector2(z.x-b,a.y),Vector2(z.x,a.y+b),z-Vector2(0,b),z-Vector2(b,0),Vector2(a.x+b,z.y),Vector2(a.x,z.y-b),a+Vector2(0,b),a+Vector2(b,0)])

func frame(r:Rect2,accent:Color=COPPER,hot:=false,b:=6.0):
	var shadow:=Rect2(r.position+Vector2(0,2),r.size)
	canvas.draw_colored_polygon(cut(shadow.grow(1),b),Color("06141fa8"))
	var points:=cut(r,b)
	canvas.draw_colored_polygon(points,Color("f2c070") if hot else Color("102335f9"))
	var hi:=Color("fff1b3") if hot else Color("376068")
	var lo:=Color("dd913f") if hot else Color("0a192b")
	var inner:=r.grow(-1.5)
	var colors:=PackedColorArray()
	var poly:=cut(inner,maxf(1,b-1))
	for v in poly:
		var t:float=(v.y-inner.position.y)/inner.size.y
		colors.append(hi.lerp(lo,t) if hot else hi.lerp(lo,.44+t*.56))
	canvas.draw_polygon(poly,colors)
	canvas.draw_polyline(points,accent,1.25,true)
	canvas.draw_line(r.position+Vector2(b+1,2),Vector2(r.end.x-b-1,r.position.y+2),Color(1,.95,.81,.32),1)
	if r.size.y>64:
		for x in [r.position.x+5,r.end.x-5]:
			diamond(Vector2(x,r.position.y+5),2.5,accent)
			diamond(Vector2(x,r.end.y-5),2.5,accent)

func button(r:Rect2, title:String, key:String,hot:=false):
	var hover:bool=r.has_point(canvas.pointer)
	frame(r,AMBER if hot or hover else Color("93b4ae"),hot,5)
	if hover: canvas.draw_colored_polygon(cut(r.grow(-2),4),Color(1,1,1,.09))
	var color:=NIGHT if hot else PAPER
	var size:=15 if r.size.x>80 else 14
	while size>11 and font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>r.size.x-9: size-=1
	center(r,title,size,color)
	canvas.buttons.append({"rect":r,"action":key})

func portrait(rect:Rect2,id:String):
	canvas.draw_rect(rect.grow(1.5),COPPER)
	canvas.draw_rect(rect,Color("172442"))
	if id in canvas.NAMES and canvas.game.display_unit(id).get("progression",{}).has("job"):
		canvas.Ascension.face(canvas,id,rect)
	elif Atlas.has(id):
		Atlas.frame(canvas,id,0,Vector2(rect.get_center().x,rect.end.y-2),rect.size.y*.89)
	elif NPC.has(id):
		canvas.draw_texture_rect_region(CAST,rect,Rect2(NPC[id]*512+45,47,422,422))
	elif id.begins_with("shade"):
		canvas.draw_texture_rect_region(CAST,rect,Rect2(45,565,430,430))
	else:
		canvas.draw_texture_rect_region(FACES.FACES,rect,FACES.portrait(canvas.family(id)))

func bar(x:int,y:int,w:int,h:int,value:float,col:Color):
	canvas.draw_rect(Rect2(x-1,y-1,w+2,h+2),Color("060e1a"))
	canvas.draw_rect(Rect2(x,y,w,h),Color("314457"))
	var amount:=roundf(w*clampf(value,0,1))
	canvas.draw_rect(Rect2(x,y,amount,h),col)
	canvas.draw_rect(Rect2(x,y,amount,1),col.lightened(.5))

func talk(line:String):
	var who:=line.get_slice(":",0)
	var content:=line.trim_prefix(who+": ").strip_edges()
	if not line.contains(":"):
		who="Rương gỗ"
		content=line
	var have:=SPEAKER.has(who) or NPC.has(who)
	var offset:=112 if have else 36
	var box:=Rect2(14,251,612,98)
	frame(box,AMBER)
	if have:
		portrait(Rect2(26,262,75,75),SPEAKER.get(who,who))
	text(offset,275,who,17,AMBER)
	text(440,274,"Chạm để tiếp tục",13,JADE,162,HORIZONTAL_ALIGNMENT_RIGHT)
	canvas.draw_line(Vector2(offset,282),Vector2(606,282),Color("8d835c"),1)
	canvas.draw_multiline_string(font,Vector2(offset,303),content,HORIZONTAL_ALIGNMENT_LEFT,598-offset,16,2,PAPER)
	var cue:=Vector2(604,328+sin(canvas.clock*5)*2)
	canvas.draw_colored_polygon(PackedVector2Array([cue+Vector2(-5,-3),cue+Vector2(5,-3),cue+Vector2(0,4)]),AMBER)

func rescue_goal(g) -> String:
	var alive:Array=g.living_runners()
	if alive.size()==1: return "Cứu "+str(g.display_unit(alive[0]).name)
	if alive.is_empty(): return "Mất dấu hai người"
	return "Giải vây cho cả hai" if g.pinned() else "Đuổi kịp hai người"

func header():
	var g=canvas.game
	var remaining:=0
	for id in g.ids():
		var u:Dictionary=g.display_unit(id)
		if u.side=="enemy" and u.hp>0: remaining+=1
	var goal:="Hạ quái   %d/3"%(3-remaining)
	if remaining==0: goal="Thăm làng đến lượt 5"
	if g.branch in ["declined","rescue"]:
		goal="Còn %d địch"%remaining
		if g.branch=="rescue" and not g.rescued: goal=rescue_goal(g)
	if g.branch=="offered": goal="Tiếng kêu cứu"
	frame(Rect2(9,8,343,35))
	diamond(Vector2(25,25),8,COPPER)
	diamond(Vector2(25,25),4,AMBER)
	text(40,31,"Làng Bến Sương",16,AMBER)
	canvas.draw_line(Vector2(178,16),Vector2(178,35),Color("79928c"),1)
	text(190,30,goal,13,PAPER,157)
	var player:bool=g.phase=="player"
	frame(Rect2(461,8,122,35),JADE if player else ROSE)
	diamond(Vector2(476,25),4,JADE if player else ROSE)
	var label:String={"army":"Truy binh","ally":"Đồng minh","beasts":"Quái vật"}.get(g.faction,"Phe địch")
	text(483,31,"Lượt %d"%g.round_number if player else label,15,PAPER)
	if not canvas.locked and canvas.lines.is_empty() and g.branch!="offered" and canvas.mode=="select" and g.mission_result().mission_result=="pending":
		var r:=Rect2(590,7,41,38)
		frame(r)
		for i in 3: canvas.draw_line(Vector2(602,20+i*6),Vector2(619,20+i*6),AMBER,2)
		canvas.buttons.append({"rect":r,"action":"menu"})
		button(Rect2(357,7,98,37),"Bản đồ","atlas")

func party():
	var x:=9
	for id in canvas.game.ids():
		var u:Dictionary=canvas.game.display_unit(id)
		if u.side!="player" or u.hp<=0: continue
		var ready:bool=u.state==0
		var area:=Rect2(x,301,51,51)
		frame(area,AMBER if ready else Color("647075"))
		var face:=Rect2(x+6,306,39,37)
		portrait(face,id)
		if not ready:
			canvas.draw_rect(face,Color(.01,.05,.1,.65))
			canvas.draw_polyline(PackedVector2Array([Vector2(x+17,325),Vector2(x+24,332),Vector2(x+36,317)]),PAPER,2,true)
		canvas.buttons.append({"rect":area,"action":"unit:"+id})
		bar(x+5,345,41,4,float(u.hp)/u.max_hp,JADE)
		x+=56
	button(Rect2(513,307,118,44),"Kết lượt","end",true)
	var message:String="Chọn quân để di chuyển"
	if canvas.game.round_number>1: message="Chạm địch xem tầm đánh"
	if canvas.game.branch=="rescue" and not canvas.game.rescued:
		var alive:Array=canvas.game.living_runners()
		message="Đến cạnh "+str(canvas.game.display_unit(alive[0]).name)+" để cứu" if alive.size()==1 else "Đến sát họ để cứu"
	if canvas.game.round_number<5 and canvas.game.ids().all(func(k): return canvas.game.display_unit(k).side=="player" or canvas.game.display_unit(k).hp<=0):
		message="Thăm nhà hoặc kết lượt"
	if canvas.notice_time>canvas.clock: message=canvas.notice
	if canvas.clock<12 or canvas.notice_time>canvas.clock or canvas.game.branch=="rescue":
		var rect:=Rect2(x+4,312,499-x,34)
		frame(rect,Color("61888c"))
		center(rect,message,11 if x>310 else 13,MIST)

func info(u:Dictionary):
	var p:Dictionary=u.get("progression",{})
	frame(Rect2(8,294,219,60))
	portrait(Rect2(15,301,46,46),u.id)
	text(70,314,u.name,15,AMBER)
	text(166,314,"Lv. %d"%p.get("level",1),13)
	text(70,331,"HP",11,JADE)
	bar(96,324,68,5,float(u.hp)/u.max_hp,JADE)
	text(171,332,"%d/%d"%[u.hp,u.max_hp],12)
	text(70,347,"EXP",11,AMBER)
	bar(96,340,68,4,float(p.get("xp",0))/100.0,AMBER)
	text(171,347,"%d/100"%p.get("xp",0),11)

func menu():
	frame(Rect2(151,48,338,300),AMBER)
	text(175,87,"Hành trình",20,AMBER)
	text(353,85,"%d vàng"%canvas.game.gold(),15)
	var marks:Array=canvas.game.honors()
	for i in 3:
		var y:=111+i*23
		var label:String=["Thăm 2 nhà trước lượt 5","Giữ toàn đội sống sót","Thắng trong 10 lượt"][i]
		diamond(Vector2(182,y-4),5,AMBER if marks[i] else MIST)
		text(197,y,label,14,JADE if marks[i] else MIST)
	button(Rect2(174,182,140,43),"Lưu trận","save",true)
	if FileAccess.file_exists(canvas.SAVE): button(Rect2(325,182,140,43),"Tải lại","load")
	else: center(Rect2(323,182,141,43),"Chưa có bản lưu",13,MIST)
	button(Rect2(174,238,140,44),"Tiếp viện","roster")
	button(Rect2(325,238,140,44),"Quay lại","cancel")

	if FileAccess.file_exists("user://aos-coastal-clear.save"):
		button(Rect2(174,293,140,43),"Cài đặt","settings")
		button(Rect2(325,293,140,43),"Chiến tích","clear_record")
	else: button(Rect2(174,293,291,43),"Cài đặt","settings")

func settings():
	frame(Rect2(104,42,432,290),AMBER)
	text(129,76,"Cài đặt",21,AMBER)
	text(128,119,"Tốc độ giao chiến",15)
	text(128,171,"Hiệu ứng",15)
	text(128,223,"Góc nhìn bản đồ",15)
	var speed:String=["Điện ảnh","Vừa","Nhanh"][canvas.tempo]
	var zoom:String=["Toàn cảnh","Rộng","Gần"][canvas.zoom_index]
	button(Rect2(300,91,210,44),speed+"   ›","tempo",true)
	button(Rect2(300,143,210,44),("Đầy đủ" if canvas.full_fx else "Giảm chuyển động")+"   ›","fx")
	button(Rect2(300,195,210,44),zoom+"   ›","zoom")
	text(128,264,"Chạm từng mục để đổi. Tự lưu trên thiết bị.",14,MIST)
	button(Rect2(129,275,166,43),"Chuyển động","motion")
	button(Rect2(305,275,205,43),"Quay lại","cancel")

func roster():
	var rows: Array=canvas.reserve.values()
	var pos:int=canvas.recruit_index
	var u:Dictionary=rows[pos]
	var p:Dictionary=u.progression
	var t:=fmod(float(canvas.clock),2.4)
	var pose:=int(t*9)%2 if t<1.25 else (2 if t<1.75 else (3 if t<2.13 else 0))
	frame(Rect2(39,49,562,302),AMBER)
	text(58,80,"Đồng minh ở bến",19,AMBER)
	text(503,80,"%d / %d"%[pos+1,rows.size()],16)
	var extra:float=24*(smoothstep(1.69,1.86,t)-smoothstep(2.02,2.37,t))
	var bob:=absf(sin(t*9*PI))*4 if t<1.25 else 0.0
	if u.flying: bob+=7+sin(t*6)*6
	canvas.shadow(Vector2(150,247),52,Color("766b55"))
	Atlas.frame(canvas,u.id,pose,Vector2(144+extra,249-bob),142)
	text(260,112,u.name+"  ·  "+u["class"],19,AMBER)
	text(260,137,"HP %d   Công %d   Thủ %d   Đi %d"%[u.hp,u.power,u.def,u.move],14)
	text(260,162,canvas.Data.read().traits[u.id],14,JADE)
	Atlas.item(canvas,p.equipped,Rect2(258,175,43,43))
	text(312,193,canvas.Progress.WEAPONS[p.equipped].name,14)
	text(312,214,canvas.Progress.SKILLS[p.skill].name+"  ·  Tầm %d–%d"%[u.min_range,u.max_range],14,MIST)
	var ally:String=canvas.game.recruit_id()
	text(260,245,"Chọn một người cho trận này." if ally=="" else canvas.reserve[ally].name+" đã gia nhập đội.",14,AMBER)
	button(Rect2(58,280,78,48),"Trước","previous")
	button(Rect2(143,280,78,48),"Sau","next")
	if ally=="": button(Rect2(233,280,193,48),"Mời "+u.name,"enlist",true)
	button(Rect2(437,280,141,48),"Quay lại","cancel")

func inventory(u:Dictionary):
	var p:Dictionary=u.progression
	frame(Rect2(79,47,482,302),AMBER)
	portrait(Rect2(95,58,48,48),u.id)
	text(156,77,"%s   ·   %s"%[u.name,p.get("job",u["class"])],16,AMBER)
	text(156,99,"Công %d    Thủ %d    Kháng %d    Đi %d"%[u.power+u.might,u.def,u.res,u.move],13)
	var i:=0
	for key in p.weapons:
		var item:String=canvas.Progress.WEAPONS[key].name
		Atlas.item(canvas,key,Rect2(99,115+i*43,39,39))
		button(Rect2(151,114+i*43,391,40),"%s  ·  %d lượt%s"%[item,p.weapons[key],"   •   Đang cầm" if p.equipped==key else ""],"equip:"+key,p.equipped==key)
		i+=1
	var counts: Array=[p.salves,p.get("tonic",0),p.get("manual",0)]
	var can_use: Array=[u.hp<u.max_hp,p.charges<2,p.level<canvas.Progress.LEVEL_CAP]
	for j in 3:
		var x:=96+j*150
		var label: String=["Hồi %d HP"%canvas.Progress.heal_amount(u),"+1 kỹ năng","+40 EXP"][j]
		Atlas.item(canvas,["salve","tonic","manual"][j],Rect2(x+49,201,36,36))
		var r:=Rect2(x,237,143,42)
		var title:=label+" ×%d"%counts[j]
		if counts[j]>0 and can_use[j]: button(r,title,["heal","tonic","manual"][j])
		else: center(r,title,13,MIST)
	text(96,314,"%s ×%d"%[canvas.Progress.skill_stats(u,p.skill).name,p.charges],13,JADE,145)
	if u.id in canvas.NAMES and not p.has("job"):
		button(Rect2(243,289,138,44),"Chuyển nghề","ascend",canvas.game.can_ascend(u.id))
	button(Rect2(389,289,151,44),"Quay lại","cancel")

func ascension_card(u:Dictionary):
	var p:Dictionary=u.progression
	var job:Array=canvas.Progress.CLASSES[u.id]
	var ready:bool=canvas.game.can_ascend(u.id)
	frame(Rect2(60,46,520,291),AMBER)
	canvas.Ascension.face(canvas,u.id,Rect2(86,75,107,107))
	text(214,89,"%s   ·   Cấp %d"%[u.name,p.level],16,MIST)
	text(214,124,job[0],24,AMBER)
	text(214,153,"Công +%d     Thủ +%d     HP +%d"%[job[1],job[2],job[3]],15)
	text(214,179,canvas.Progress.SKILLS[p.skill].name+" II   ·   +1 lần dùng",14,JADE)
	center(Rect2(72,194,496,26),"Ấn Sao dùng chung   ×%d    •    Yêu cầu cấp 2"%canvas.game.seals,15,AMBER)
	var tip:String="Dùng 1 Ấn và kết thúc hành động của "+u.name+"."
	if not ready:
		tip="Đến nhà trưởng làng phía nam để nhận Ấn." if not canvas.game.visited.has("elder") else ("Ấn Sao đã được dùng." if canvas.game.seals==0 else "Hãy đạt cấp 2 rồi trở lại.")
	center(Rect2(70,226,500,27),tip,15,PAPER)
	button(Rect2(96,269,210,47),"Quay lại","cancel")
	if ready: button(Rect2(332,269,210,47),"Dùng Ấn Sao","ascend_confirm",true)

func rescue_ending(g) -> String:
	var alive:Array=g.living_runners()
	if alive.size()==1: return "Chỉ "+str(g.display_unit(alive[0]).name)+" thoát khỏi vòng vây."
	return "Cả hai đã gục ngã trong trận." if alive.is_empty() else "Maerin và Ilyra thoát khỏi vòng vây."

func draw():
	header()
	var g=canvas.game
	if canvas.locked:
		if not canvas.show_caption.is_empty():
			frame(Rect2(94,300,452,48),AMBER)
			center(Rect2(101,300,438,48),canvas.show_caption,16,AMBER)
		return
	if g.mission_result().mission_result!="pending":
		var win:bool=g.can_advance()
		var accent:=AMBER if win else ROSE
		canvas.draw_rect(Rect2(0,0,640,360),Color("05111bb0"))
		frame(Rect2(54,22,532,316),accent)
		center(Rect2(100,32,440,22),"TINH THỆ KÝ     /     CHƯƠNG  I     •     BẾN SƯƠNG",12,accent)
		center(Rect2(82,54,476,38),"Bến Sương đã an toàn" if win else "Thất bại",26,accent)
		var outcome:=rescue_ending(g) if g.rescued else "Cả nhóm ở lại bảo vệ làng."
		if not win: outcome="Không kịp cứu hai người." if g.failed_rescue() else "Aren đã gục ngã trong trận chiến."
		center(Rect2(66,94,508,24),outcome,16)
		var faces:=["aren","lia","neri"]
		if g.rescued: faces.append_array(["maerin","ilyra"])
		for i in faces.size():
			var x:=320.0+(i-(faces.size()-1)*.5)*76
			var u:Dictionary=g.display_unit(faces[i])
			portrait(Rect2(x-24,128,48,48),faces[i])
			center(Rect2(x-37,179,74,20),u.name if u.hp>0 else "Đã ngã",12,JADE if u.hp>0 else ROSE)
		var marks:Array=g.honors()
		if win:
			for i in 3:
				var x:=99+i*153
				diamond(Vector2(x,214),5,AMBER if marks[i] else MIST)
				text(x+11,219,["Thăm hai nhà","Toàn đội sống","Trong 10 lượt"][i],13,AMBER if marks[i] else MIST)
		else: center(Rect2(66,202,508,24),"Che đường kỵ binh bằng kiếm sĩ và giữ cung thủ phía sau.",14,MIST)
		var summary:="Lượt %d   •   %d vàng"%[g.round_number,g.gold()]
		if win: summary+="   •   Đã mở khóa bản đồ 2"
		center(Rect2(66,228,508,22),summary,14,JADE)
		if canvas.notice_time>canvas.clock: center(Rect2(74,249,492,20),canvas.notice,12,MIST)
		button(Rect2(76,275,147,44),"Chơi lại","retry")
		if not canvas.fork_state.is_empty(): button(Rect2(235,275,170,44),"Trở về lượt 5","fork",true)
		if win: button(Rect2(417,275,147,44),"Lưu chiến dịch","save")
		elif FileAccess.file_exists(canvas.SAVE): button(Rect2(417,275,147,44),"Tải lại","load")
	elif not canvas.lines.is_empty(): talk(canvas.lines[0])
	elif g.branch=="offered":
		frame(Rect2(86,184,468,159),AMBER)
		text(109,215,"Tiếng vó ngựa bên cầu",19,AMBER)
		text(109,241,"Varen dẫn bảy quân đuổi bắt hai người lạ.",15)
		text(109,262,"Đi cứu họ hay ở lại chặn quái trong làng?",15)
		button(Rect2(108,282,204,44),"Đi giải cứu","accept",true)
		button(Rect2(328,282,204,44),"Ở lại làng","decline")
	elif canvas.mode=="ascend": ascension_card(g.display_unit(canvas.selected))
	elif canvas.mode=="profile": canvas.panel.profile()
	elif canvas.mode=="trade": canvas.panel.trade()
	elif canvas.mode=="atlas": canvas.panel.atlas()
	elif canvas.mode=="motion": canvas.panel.motion()
	elif canvas.mode=="menu": menu()
	elif canvas.mode=="settings": settings()
	elif canvas.mode=="roster": roster()
	elif canvas.mode=="select": party()
	elif canvas.mode=="inspect":
		var u:Dictionary=g.display_unit(canvas.selected)
		var power:int=canvas.Progress.combat_projection(u,"").power
		frame(Rect2(8,294,506,60),ROSE)
		portrait(Rect2(15,301,46,46),u.id)
		text(73,317,u.name+"   ·   HP %d/%d   ·   Đi %d   ·   Tầm %d–%d"%[u.hp,u.max_hp,u.move,u.min_range,u.max_range],15,AMBER)
		var stat:="Phép" if u.magic else "Công"
		var extra:="   ·   %s %d    Thủ %d    Kháng %d"%[stat,power,u.def,u.res]
		if u.get("boss",false): extra+="    +3 ở ½ HP" if u.hp*2>u.max_hp else "    Cuồng nộ!"
		var info_line:="Vùng nguy hiểm"+extra
		if u.get("quarry","")!="":
			var who:String=g.enemy_target(u.id)
			info_line="Đuổi "+g.display_unit(who).get("name","…")+extra
		text(73,339,info_line,13,ROSE)
		canvas.buttons.append({"rect":Rect2(8,294,506,60),"action":"profile"})
		button(Rect2(527,303,105,44),"Đóng","cancel")
	else:
		var u:Dictionary=g.display_unit(canvas.selected)
		if canvas.mode=="inventory": inventory(u)
		elif canvas.mode=="forecast": canvas.panel.preview(u)
		elif canvas.mode=="weapons": canvas.panel.weapons(u)
		else:
			canvas.panel.summary(u)
			if canvas.mode=="action": canvas.panel.orders(u)
			elif canvas.mode=="target":
				frame(Rect2(171,48,298,33),ROSE)
				center(Rect2(171,48,298,33),"Chọn địch   ·   "+canvas.Progress.WEAPONS[canvas.panel.weapon].name,14,AMBER)
