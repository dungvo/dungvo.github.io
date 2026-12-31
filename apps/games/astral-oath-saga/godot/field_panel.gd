extends RefCounted
## Read-only views use the same portraits, equipment atlas and command router as the board.
const Art=preload("res://harbor_art.gd")
const Data=preload("res://coastal_data.gd")
const P=preload("res://progression.gd")
const TABS=["Chỉ số","Vũ khí","Túi đồ","Kỹ năng","Lên cấp"]
const GOODS=["Thuốc","Bình lực","Binh thư"]
const ICONS=["salve","tonic","manual"]
var c:Node2D
var h:RefCounted
var previous:=""
var subject:=""
var page:=0
var partner:=0
var list_page:=0
var weapon:=""
var targets:=[]
var entries:=[]
const ORDER_PAGE_SIZE=4
var order_page:=0
var partners:=[]
var map_ids:=[]

func _init(canvas,hud):
	c=canvas
	h=hud

func reset_choices():
	weapon=""
	targets=[]
	order_page=0
	entries=[]
	partners=[]

func open_orders():
	reset_choices()
	var u:Dictionary=c.game.unit_snapshot(c.selected)
	var p:Dictionary=u.progression
	weapon=p.equipped
	var home:Dictionary=c.game.available_visit(c.selected)
	if c.game.can_rescue(u.id): entries.append(["Cứu","rescue"])
	if not home.is_empty(): entries.append([{"house":"Vào nhà","chest":"Mở rương","npc":"Nói chuyện"}[home.type],"visit"])
	for id in c.game.ids():
		var other:Dictionary=c.game.display_unit(id)
		if other.side!="enemy" or other.hp<=0: continue
		for key in p.weapons:
			var f:Dictionary=c.game.projected(u.id,id,key,"")
			if not f.is_empty() and f.attack.legal:
				targets.append(id)
				break
	if not targets.is_empty():
		entries.append(["Tấn công","attack"])
		if P.can_skill(u,p.skill): entries.append([P.skill_stats(u,p.skill).name,"skill"])
	partners=c.game.trade_partners(u.id)
	if partners.size()>0: entries.append(["Trao đổi","trade"])
	entries.append_array([["Túi đồ","item"],["Chờ","wait"]])
	c.mode="action"

func details(id:String,tab:int=0):
	if id=="" or not c.game.ids().has(id): return
	previous=c.mode
	subject=id
	page=tab
	c.mode="profile"

func back() -> bool:
	match c.mode:
		"profile":
			c.mode=previous
		"weapons","trade":
			open_orders()
		"forecast":
			c.mode="target"
		"target":
			c.mode="weapons"
		"atlas":
			c.mode="select"
		"motion":
			c.mode="settings"
		_: return false
	return true

func choose_weapon(key:String):
	var u:Dictionary=c.game.unit_snapshot(c.selected)
	if not P.equip(u,key): return
	var valid:=[]
	for id in c.game.ids():
		var f:Dictionary=c.game.projected(u.id,id,key,c.skill)
		if not f.is_empty() and f.attack.legal: valid.append(id)
	if valid.is_empty() or (c.mode=="forecast" and not c.target in valid): return
	weapon=key
	targets=valid
	if c.mode!="forecast": c.mode="target"

func command(action:String) -> bool:
	var k:=action.get_slice(":",1)
	match action.get_slice(":",0):
		"orders_page":
			if c.mode=="action" and entries.size()>5:
				order_page=(order_page+1)%ceili(entries.size()/float(ORDER_PAGE_SIZE))
		"profile": details(c.selected)
		"tab": page=int(k)
		"open": details(k)
		"weapon": choose_weapon(k)
		"trade":
			partner=0
			c.mode="trade"
		"recipient": partner=(partner+1)%partners.size()
		"give","take":
			if c.mode=="trade" and c.game.transfer(c.selected,partners[partner],k,action.begins_with("give")):
				c.notice="Đã trao "+GOODS[c.game.SUPPLIES.find(k)].to_lower()
				c.notice_time=c.clock+2.4
				c.clear_selection()
		"atlas":
			list_page=0
			map_ids=[]
			for id in c.game.ids():
				if c.game.display_unit(id).hp>0: map_ids.append(id)
			c.mode="atlas"
		"list": list_page=(list_page+1)%ceili(map_ids.size()/4.0)
		"locate":
			c.mode="select"
			c.focus(c.game.display_unit(k).cell)
		"motion": c.mode="motion"
		"walk","show0","show1","show2": c.set_view(action)
		_: return false
	return true

func orders(u:Dictionary):
	var pos:Vector2=c.center(u.cell)
	var left:float=clampf(pos.x+26 if pos.x<423 else pos.x-194,8,464)
	# Four full-height orders plus a fixed page control. Short menus keep
	# their original hit targets, including the first-turn sword tutorial.
	if entries.size()>5:
		var start:=order_page*ORDER_PAGE_SIZE
		var pages:=ceili(entries.size()/float(ORDER_PAGE_SIZE))
		var top_y:=56.0
		h.frame(Rect2(left-5,top_y-5,178,237),h.AMBER)
		for i in mini(ORDER_PAGE_SIZE,entries.size()-start):
			var row:Array=entries[start+i]
			h.button(Rect2(left,top_y+i*46,168,43),row[0],row[1],i==0)
		var label:="Lệnh khác" if order_page+1<pages else "Lệnh đầu"
		h.button(Rect2(left,top_y+184,168,43),"%s   %d/%d"%[label,order_page+1,pages],"orders_page")
		return
	var top:float=clampf(pos.y-65,53,286-40*entries.size())
	h.frame(Rect2(left-5,top-5,178,entries.size()*40+7),h.AMBER)
	for i in entries.size():
		var row:Array=entries[i]
		h.button(Rect2(left,top+40*i,168,37),("›   " if i==0 else "")+row[0],row[1],i==0)

func summary(u:Dictionary):
	h.info(u)
	c.buttons.append({"rect":Rect2(8,294,220,61),"action":"profile"})
	var p:Dictionary=u.progression
	var zone:=Data.region(u.cell)
	h.frame(Rect2(232,294,281,60))
	Art.item(c,p.equipped,Rect2(237,303,40,40))
	h.text(282,316,"%s  ·  %d lượt   ·   Đi %d"%[P.WEAPONS[p.equipped].name,u.uses,u.move],14,h.AMBER)
	h.text(282,339,"%s   /   %s"%[p.get("job",u["class"]),zone[0]],14,h.MIST)
	h.button(Rect2(520,299,112,49),"Quay lại","cancel")

func window(title:String):
	c.draw_rect(Rect2(0,0,640,360),Color("0613239f"))
	h.frame(Rect2(24,14,592,332),h.AMBER)
	h.diamond(Vector2(49,44),6,h.AMBER)
	h.text(65,51,title,20,h.AMBER)
	h.button(Rect2(478,26,123,39),"Quay lại","cancel")

func profile():
	var u:Dictionary=c.game.display_unit(subject)
	var p:Dictionary=u.get("progression",{})
	var zone:=Data.region(u.cell)
	window("Hồ sơ   /   "+u.name)
	h.frame(Rect2(40,82,145,148),h.COPPER)
	h.portrait(Rect2(49,91,127,130),u.id)
	h.center(Rect2(36,233,154,28),p.get("job",u["class"]),15,h.AMBER)
	h.bar(45,269,134,7,float(u.hp)/u.max_hp,h.JADE)
	h.center(Rect2(35,277,156,26),"HP %d/%d"%[u.hp,u.max_hp],14)
	h.center(Rect2(35,302,156,28),("Lv. %d   EXP %d"%[p.level,p.xp] if not p.is_empty() else "Quân địch"),14,h.JADE)
	for i in TABS.size():
		h.button(Rect2(198+81*i,80,78,42),TABS[i],"tab:"+str(i),page==i)
	var stats:Dictionary=c.game.battle_stats(u,"")
	var x:=207
	match page:
		0:
			var pairs:=[["Sức mạnh" if not u.magic else "Ma lực",u.power],["Kỹ thuật",u.skill],["Tốc độ",u.speed],["May mắn",u.luck],["Phòng thủ",stats.def],["Kháng phép",u.res],["Di chuyển",u.move],["Tầm đánh","%d–%d"%[u.min_range,u.max_range] if u.min_range!=u.max_range else "%d"%u.min_range]]
			for i in pairs.size():
				var a:=x+(i%2)*199
				var y:=151+(i/2)*34
				h.text(a,y,pairs[i][0],15,h.MIST)
				h.text(a+133,y,str(pairs[i][1]) if i==7 else "%d"%pairs[i][1],16,h.PAPER)
			h.text(x,292,zone[0]+"   ·   Thủ +%d     Né +%d%%"%[zone[5],zone[6]],15,h.JADE)
			var goal:String=c.game.enemy_target(u.id) if u.side=="enemy" else ""
			h.text(x,320,"Mục tiêu   "+c.game.display_unit(goal).name if goal!="" else "Địa hình đã được tính vào dự báo.",14,h.AMBER)
		1:
			for i in p.get("weapons",{}).size():
				var key:String=p.weapons.keys()[i]
				Art.item(c,key,Rect2(x,137+i*62,46,46))
				h.text(x+53,156+i*62,P.WEAPONS[key].name+("  •  Đang cầm" if key==p.equipped else ""),15,h.AMBER)
				h.text(x+53,178+i*62,"Công +%d    ·    Còn %d lượt"%[P.WEAPONS[key].might,p.weapons[key]],14,h.MIST)
			if p.is_empty():
				h.text(x,166,c.Duel.MOVES.get(u.id,"Tấn công"),18,h.AMBER)
				h.text(x,197,"Lực đánh %d   ·   Còn %d lượt"%[u.power,u.uses],15)
			else: h.text(x,304,"Đổi vũ khí trong Túi đồ hoặc khi tấn công.",14,h.JADE)
		2:
			if p.is_empty():
				var loot:Dictionary=P.LOOT.get(u.get("loot_id",""),{})
				h.text(x,170,"Chiến lợi phẩm   ·   %d vàng"%loot.get("gold",0),17,h.AMBER)
				return
			for i in 3:
				Art.item(c,ICONS[i],Rect2(x,139+60*i,46,46))
				h.text(x+60,157+60*i,GOODS[i]+"   ×"+str(p.get(c.game.SUPPLIES[i],0)),16,h.AMBER)
				h.text(x+60,178+60*i,["Hồi %d HP"%P.heal_amount(u),"Hồi một lần dùng chiêu","Nhận 40 EXP"][i],14,h.MIST)
		3:
			if p.is_empty():
				h.text(x,160,c.Duel.MOVES.get(u.id,"Tấn công"),18,h.AMBER)
				h.text(x,196,"Cuồng nộ   ·   Công +3 khi HP ≤ 50%" if u.get("boss",false) else "Đòn đánh thường",15)
				return
			var sk:=P.skill_stats(u,p.skill)
			h.text(x,157,sk.name+"   ·   Còn %d lần"%p.charges,18,h.AMBER)
			h.text(x,185,"Công %+d   Trúng %+d%%   Chí mạng %+d%%"%[sk.might,sk.accuracy,sk.crit],15)
			h.text(x,214,"Tiêu hao một lượt dùng khi ra đòn.",14,h.MIST)
			if P.PASSIVES.has(u.id):
				h.text(x,260,P.PASSIVES[u.id].name+("   ·   Đã học" if P.passive_active(u) else "   ·   Mở ở cấp 2"),16,h.JADE)
				h.text(x,290,P.PASSIVES[u.id].description,15)
			else: h.text(x,265,"Không có kỹ năng bị động.",15,h.MIST)
		4:
			if p.is_empty():
				h.text(x,169,"Địch không nhận EXP.",16)
				return
			h.text(x,159,"Cấp %d   ·   %d / 100 EXP"%[p.level,p.xp],18,h.AMBER)
			h.bar(x,179,360,9,p.xp/100.0,h.AMBER)
			h.text(x,225,"Đã đạt cấp tối đa" if p.level>=P.LEVEL_CAP else "Cấp sau    HP +2    Công +1"+("    Thủ +1" if p.level%2==1 else ""),16)
			if P.CLASSES.has(u.id):
				h.text(x,267,"Hướng phát triển   ·   "+P.CLASSES[u.id][0],15,h.JADE)
			h.text(x,308,"Không bắt buộc chuyển nghề ở Bến Sương.",14,h.MIST)

func weapons(u:Dictionary):
	var p:Dictionary=u.progression
	window("Chọn vũ khí   /   "+(P.skill_stats(u,c.skill).name if c.skill!="" else "Tấn công"))
	for i in p.weapons.size():
		var key:String=p.weapons.keys()[i]
		var y:int=86+i*85
		var delta:int=P.WEAPONS[key].might-u.might
		h.frame(Rect2(43,y,552,78),h.JADE if p.equipped==key else h.COPPER)
		Art.item(c,key,Rect2(54,y+10,56,56))
		h.text(121,y+30,P.WEAPONS[key].name,17,h.AMBER)
		h.text(121,y+58,"Còn %d lượt   ·   Tầm %d–%d"%[p.weapons[key],u.min_range,u.max_range],14,h.MIST)
		h.text(322,y+32,"Công %d"%[u.power+P.WEAPONS[key].might],15)
		h.text(322,y+56,"Đang cầm" if delta==0 else "%+d Công"%delta,14,h.JADE if delta>=0 else h.ROSE)
		if p.weapons[key]>0:
			h.button(Rect2(434,y+13,146,51),"Chọn   ›","weapon:"+key,p.equipped==key)
		else: h.text(449,y+44,"Đã hỏng",15,h.ROSE)
	h.text(54,285,"Trúng %d   ·   Chí mạng %d   ·   Chỉ tiêu hao khi ra đòn."%[u.accuracy,u.crit],15,h.MIST)
	h.text(54,315,"Chọn mục tiêu để xem sát thương và khả năng phản đòn.",14,h.JADE)

# HP after ordinary hits. Show counter odds separately if a miss could
# leave the target alive, but do not subtract a lethal target's counter.
func preview_hp(f:Dictionary,initial:int,opponent:int) -> Array:
	var final_hp:=maxi(0,opponent-f.attack.damage)
	var reply:int=f.counter.damage if final_hp>0 and f.counter.legal else 0
	return [maxi(0,initial-reply),final_hp]

func preview(u:Dictionary):
	var b:Dictionary=c.game.display_unit(c.target)
	var f:Dictionary=c.game.projected(u.id,b.id,weapon,c.skill)
	if f.is_empty(): return
	var projected:=preview_hp(f,u.hp,b.hp)
	c.draw_rect(Rect2(0,0,640,360),Color("02102088"))
	h.frame(Rect2(52,28,536,302),h.AMBER)
	h.center(Rect2(62,36,516,29),"Dự báo   ·   "+("Đánh thường" if c.skill=="" else P.skill_stats(u,c.skill).name),17,h.AMBER)
	for i in 2:
		var a:Dictionary=[u,b][i]
		var hit:Dictionary=[f.attack,f.counter][i]
		var x:=72+i*260
		var z:=Data.region(a.cell)
		var col:Color=h.JADE if i==0 else h.ROSE
		h.portrait(Rect2(x,74,47,47),a.id)
		h.text(x+58,91,a.name,16,col)
		h.text(x+58,114,"HP %d"%a.hp,15)
		c.draw_line(Vector2(x+112,109),Vector2(x+127,109),h.MIST,2)
		c.draw_colored_polygon(PackedVector2Array([Vector2(x+124,104),Vector2(x+131,109),Vector2(x+124,114)]),h.MIST)
		h.text(x+137,114,"%d"%projected[i],15,col)
		h.bar(x,133,227,6,float(a.hp)/a.max_hp,col.darkened(.52))
		h.bar(x,133,227,6,float(projected[i])/a.max_hp,col)
		h.text(x,160,z[0]+"   ·   Thủ +%d   Né +%d%%"%[z[5],z[6]],13,h.MIST)
		if hit.legal:
			h.text(x,186,"Sát thương %d     Trúng %d%%"%[hit.damage,hit.hit],15)
			h.text(x,207,"Chí mạng %d%%"%hit.crit,14,h.AMBER)
		else: h.text(x,186,"Không phản đòn",15,h.JADE)
	var n:=0
	for k in u.progression.weapons:
		if u.progression.weapons[k]<=0: continue
		h.button(Rect2(71+168*n,218,161,39),P.WEAPONS[k].name+"  ·  "+str(u.progression.weapons[k]),"weapon:"+k,weapon==k)
		n+=1
	h.text(70,280,"HP nếu trúng, chưa tính chí mạng.",13,h.MIST)
	h.text(70,302,"Chỉ phản đòn nếu ta đánh trượt." if projected[1]==0 and f.counter.legal and f.attack.hit<100 else "Hạ gục sẽ chặn đòn phản công.",13,h.MIST)
	h.button(Rect2(406,267,161,48),"Tấn công","confirm",true)
	h.button(Rect2(409,218,158,39),"Quay lại","cancel")

func trade():
	var u:Dictionary=c.game.display_unit(c.selected)
	var b:Dictionary=c.game.display_unit(partners[partner])
	window("Trao đổi   /   "+u.name+" và "+b.name)
	if partners.size()>1: h.button(Rect2(331,26,141,39),"Đổi người   ›","recipient")
	for i in 3:
		var key:String=c.game.SUPPLIES[i]
		var y:=92+i*63
		Art.item(c,ICONS[i],Rect2(53,y,47,47))
		h.text(108,y+29,GOODS[i],16,h.AMBER)
		var a:=int(u.progression.get(key,0))
		var z:=int(b.progression.get(key,0))
		if a: h.button(Rect2(242,y,160,47),"Cho 1   ·   Có %d"%a,"give:"+key,true)
		else: h.text(261,y+30,"Đã hết",14,h.MIST)
		if z: h.button(Rect2(415,y,161,47),"Nhận 1   ·   Có %d"%z,"take:"+key)
		else: h.text(444,y+30,"Đã hết",14,h.MIST)
	h.text(54,310,"Chuyển một vật phẩm sẽ kết thúc lượt của "+u.name+".",15,h.MIST)

func atlas():
	window("Toàn cảnh   /   Làng Bến Sương")
	var box:=Rect2(42,84,296,222)
	c.draw_texture_rect(c.LANDSCAPE,box,false)
	for place in c.homes:
		if not c.game.visited.has(place.id):
			h.diamond(box.position+(Vector2(Data.cell(place.cell))+Vector2(.5,.5))*7.4,4,h.AMBER)
	for id in map_ids:
		var u:Dictionary=c.game.display_unit(id)
		var pt:=box.position+(Vector2(u.cell)+Vector2(.5,.5))*7.4
		c.draw_circle(pt,4.8,h.NIGHT)
		c.draw_circle(pt,3.4,h.ROSE if u.side=="enemy" else (h.JADE if u.side=="player" else Color("79d5ff")))
	c.draw_rect(Rect2(box.position+c.camera/c.tile*7.4,c.VIEW/c.tile*7.4),h.PAPER,false,1.5)
	h.diamond(Vector2(49,321),5,h.AMBER)
	h.text(62,326,"Điểm chưa ghé     ·     Đỏ là địch",13,h.AMBER)
	for i in 4:
		var index:=list_page*4+i
		if index>=map_ids.size(): break
		var id:String=map_ids[index]
		var u:Dictionary=c.game.display_unit(id)
		h.button(Rect2(352,84+i*49,145,44),u.name,"open:"+id)
		h.button(Rect2(502,84+i*49,98,44),"Tìm ô","locate:"+id)
	if map_ids.size()>4: h.button(Rect2(352,286,248,43),"Trang %d / %d      ›"%[list_page+1,ceili(map_ids.size()/4.0)],"list",true)

func motion():
	window("Di chuyển và cảnh đấu")
	h.text(58,112,"Tốc độ di chuyển",16)
	h.button(Rect2(334,81,244,44),["Thường","Nhanh","Rất nhanh"][c.walk_speed]+"   ›","walk",true)
	for i in 3:
		h.text(58,167+i*55,["Ta chủ động tấn công","Địch và đồng minh","Trận đấu với chỉ huy"][i],16)
		h.button(Rect2(334,136+i*55,244,44),"Đầy đủ" if c.animate_side[i] else "Tóm tắt trên bản đồ","show"+str(i))
	h.text(59,319,"Thay đổi áp dụng từ hành động tiếp theo.",14,h.MIST)
