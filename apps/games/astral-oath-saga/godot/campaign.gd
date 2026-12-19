extends RefCounted
## PROPOSED • "Dấu người đã khuất". Definitions and transitions, no rendering.
const Progress = preload("res://progression.gd")
const TITLES = ["", "Cầu Tro", "Rừng Câm", "Thành Thất Thủ", "Hai Ngọn Cờ", "Đêm Phản Bội"]
const IDS = ["","P01-M001","P01-M002","P01-M003","P01-M004","P01-M005"]
const DEPLOY = [Vector2i(1,4),Vector2i(1,5),Vector2i(1,3),Vector2i(2,2),Vector2i(2,6),Vector2i(0,4),Vector2i(2,4)]
const KEEP = Vector2i(2,4)
const SHELTERS = [Vector2i(4,2),Vector2i(5,6),Vector2i(8,4)]
const FLAGS = [Vector2i(10,2),Vector2i(10,6)]
const COTTAGE = Vector2i(12,4)
const BELL = Vector2i(11,2)
const CACHE = Vector2i(6,1)
const MAPS = {
	2: {
		"rows":["ffff..fff...ff","..f.......ff..","...f..f..f....","....ff..f...f.","..............","..f..f..ff....","....f..f...f..","..f..f...ff...","fff....ff...ff"],
		"rounds":7, "goal":"Dẫn Neri tới nhà",
		"hint":"Nhường ô Tích cho Neri. Rừng tốn 2 bước. Dấu ! báo phục binh. Dập vàng cho 1 Ấn.",
		"enemy":[["guard",6,4,18,2,9,2,1],["sentry",9,2,18,2,9,2,2],["scout",10,6,16,3,8,2,1],["warden",12,3,25,0,10,3,1]]
	},
	3: {
		"rows":[".###....##...#","......#.......","......#..##...","...##....#....","..............","...#..##....#.",".........#....","..##...#......","......##....##"],
		"rounds":4, "goal":"Giữ cổng 4 lượt",
		"hint":"Dừng ở nhà để sơ tán. Cứu ít nhất 2 nhà. Đừng để địch kết lượt trên cổng xanh.",
		"enemy":[["guard",10,4,21,3,10,2,1],["scout",8,1,20,3,9,2,1],["sentry",8,7,19,3,10,2,2],["warden",12,4,27,3,11,4,1]]
	},
	4: {
		"rows":["......ff...fff","..f....f....f.","..............",".....##...f...","...f.##.f.....",".....##...f...","..............","..ff....f.....","f.....ff...fff"],
		"rounds":7, "goal":"Aren chọn một cờ",
		"hint":"Đưa Aren tới cờ. Lam nhận Ilyra và thuốc. Đỏ nhận Maerin và Ấn Sao. Có thể hủy bước.",
		"enemy":[["guard",8,2,24,1,11,3,1],["warden",8,6,27,1,12,4,1],["sentry",11,3,18,1,10,2,2],["scout",7,4,17,3,10,2,1]]
	},
	5: {
		"rows":["....#....#....","....#....#....","..............","......##......","..............","......##...#..","..............","...#.....#....","...#.....#...."],
		"rounds":9, "goal":"Phá giáp Doãn",
		"hint":"Giáp vỡ ở 18 HP. Sau đó chọn Neri ở ô Chuông › Rung chuông, hoặc hạ Doãn.",
		"enemy":[["guard",6,4,22,2,11,3,1],["scout",7,2,18,3,10,1,1],["sentry",9,6,21,2,10,2,2],["doan",11,4,40,0,12,4,1]]
	}
}

static func active(record: Dictionary, id: String) -> bool:
	return int(record.team.get(id,{}).get("hp",0))>0

static func next_stage(record: Dictionary) -> int:
	if record.is_empty() or not active(record,"aren") or not active(record,"neri"):
		return 0
	var n := IDS.find(record.get("next",""))
	return n if n >= 2 and n == int(record.get("stage",1))+1 else 0

static func prepare(record: Dictionary) -> Dictionary:
	var stage := next_stage(record)
	if not MAPS.has(stage):
		return {}
	var m: Dictionary = MAPS[stage]
	var flags: Dictionary = record.get("history",{"crossing":record.objective}).duplicate(true)
	var roster := {}
	var costs := {}
	for y in 9:
		for x in 14:
			costs[Vector2i(x,y)] = {".":1,"f":2,"#":0}[m.rows[y][x]]
	for id in ["aren","neri","lia","taro","mira","archer","ilyra","maerin"]:
		if not active(record,id):
			continue
		var ally: Dictionary = record.team[id].duplicate(true)
		ally.cell = DEPLOY[roster.size()]
		ally.hp = ally.max_hp
		ally.progression.charges = 3 if ally.progression.has("job") else 2
		roster[id] = ally
	for e in m.enemy:
		var u := {"id":e[0],"side":"enemy","cell":Vector2i(e[1],e[2]),"hp":e[3],"max_hp":e[3],
			"move":e[4],"power":e[5],"def":e[6],"uses":50,"min_range":e[7],"max_range":e[7],
			"accuracy":86,"crit":0,"loot_id":"guard" if e[0]!="doan" else "boss"}
		if u.id=="doan":
			u.ward = 18
		roster[u.id]=u
	var hours: int = m.rounds
	if stage==2 and flags.crossing=="alternate":
		hours += 1
	var revealed: bool = roster.has("archer") or flags.crossing=="defeat_boss"
	if stage==2 and not revealed:
		for id in ["scout","sentry"]:
			roster[id].hidden = true
	var obj := {"stage":stage,"required_ids":["aren","neri"],"last_round":hours,
		"exit_cell":COTTAGE if stage==2 else (BELL if stage==5 else Vector2i(-1,-1)),
		"history":flags,"gold":record.gold,"seals":record.seals}
	return {"id":IDS[stage],"title":TITLES[stage],"rows":m.rows,"roster":roster,"costs":costs,"objectives":obj}

static func ally(id: String) -> Dictionary:
	var river := id=="ilyra"
	var u := {"id":id,"side":"player","cell":Vector2i.ZERO,"hp":26 if river else 32,
		"max_hp":26 if river else 32,"move":5,"power":13 if river else 15,"def":3 if river else 5,
		"min_range":2 if river else 1,"max_range":2 if river else 1,"accuracy":98,"crit":6,"magic":river}
	Progress.initialize(u)
	return u

static func complete(game, previous: Dictionary) -> Dictionary:
	if not game.can_advance():
		return {}
	var stage: int = game.stage
	var rec: Dictionary = game.chapter_record()
	rec.stage = stage
	rec.id = IDS[stage]
	rec.next = IDS[stage+1] if stage+1<IDS.size() else ""
	var h: Dictionary = {} if stage==1 else previous.get("history",{"crossing":previous.objective}).duplicate(true)
	if stage>1:
		# Retain the fallen in the record, never on the deployment grid.
		for id in previous.team:
			if not rec.team.has(id):
				rec.team[id]=previous.team[id].duplicate(true)
	match stage:
		1:
			h.crossing=rec.objective
			h.rin=active(rec,"archer")
		2:
			h.rubbing=game.visited.has(CACHE)
			rec.seals+=int(h.rubbing)
			rec.gold+=30
		3:
			h.houses=game.saved_houses()
			rec.gold+=25*h.houses
			if h.houses==3:
				rec.seals+=1
		4:
			h.banner="ilyra" if game.unit_snapshot("aren").cell==FLAGS[0] else "maerin"
			rec.team[h.banner]=ally(h.banner)
			if h.banner=="ilyra":
				for u in rec.team.values():
					if u.hp>0:
						u.progression.salves+=1
			else:
				rec.seals+=1
		5:
			h.bell=rec.objective=="alternate"
			h.witness=h.bell and h.get("houses",0)==3
			rec.gold+=100
	rec.history=h
	return rec

static func opening(n: int, r: Dictionary) -> Array:
	var h: Dictionary = r.get("history",{"crossing":r.objective})
	match n:
		2:
			var lead = ["neri","Đoàn xe qua cầu sớm hơn họ tính.","Ta có thêm một lượt trước khi rừng khép lối.",0] if h.crossing=="alternate" else ["aren","Ta tìm thấy sơ đồ mai phục trong túi Vark.","Tôi đã đánh dấu cả hai toán phục binh.",0]
			return [lead,["archer","Em tôi buộc dải vải ở những chỗ có bẫy.","Nhìn kìa. Có người nấp sau lùm cây.",0] if active(r,"archer") else ["neri","Chim ngừng hót cả hai bên đường.","Nơi có dấu đỏ, quân nấp sẽ ra ở lượt hai.",1],
				["neri","Đốm vàng phía bắc là bàn dập của cha.","Đưa tôi tới nhà bác Tích ở mé đông.",2]]
		3:
			return [["tich","Ta khắc dấu cho người giữ đài tên Doãn.","Ông ta đem cả sổ hộ tịch đi đốt rồi."],
				["lia","Còn người trong ấy! Họ gõ thìa vào bát.","Tôi đếm được ba căn nhà.",2] if active(r,"lia") else ["aren","Tôi nghe tiếng gõ từ ba mái nhà.","Vẫn còn người trong thành.",2],
				["aren","Giữ cổng tây hết bốn lượt. Cứu ít nhất hai nhà.","Dừng tại mỗi nhà. Đừng để địch chiếm cổng.",2]]
		4:
			return [["ilyra","Ta có thuyền chở dân và thuốc cho cả đội.","Dựng cờ lam phía bắc, ta sẽ theo anh."],
				["maerin","Thuyền sẽ lộ dưới đèn đài. Ta biết đường núi.","Chọn cờ đỏ phía nam. Ta mang theo Ấn Sao."],
				["aren","Chỉ còn một cột hiệu. Ai thấy cờ sẽ lên đài.","Tôi phải tự tay kéo nó.",0]]
		5:
			var who: String=h.banner
			return [[who,"Ta đã cho thuyền áp bờ. Mọi người ở dưới." if who=="ilyra" else "Ta đã mở đường núi. Mọi người ở dưới.","Đèn trên đài đang chiếu thẳng vào họ."],
				["doan","Ta đã hứa với cha con sẽ giữ thành.","Nếu để đoàn xe vào, quân địch sẽ theo sau."],
				["neri","Vậy nên bác dùng tên cha để đốt cầu?","Con muốn cả thành nghe chính bác trả lời.",1],
				["aren","Giáp vỡ ở 18 HP. Ông ấy sẽ đánh xa hai ô.","Hạ ông ấy hoặc đưa Neri tới chuông vàng.",2]]
	return []

static func closing(r: Dictionary) -> Array:
	var h: Dictionary=r.history
	match r.stage:
		2:
			return [["tich","Con đóng dấu lên giấy đi, Neri. Thấy gì chưa?","Ngôi sao thứ bảy không có bóng."],
				["neri","Bản dập cũng thiếu ngôi sao ấy. Ta giữ nó." if h.rubbing else "Cha luôn khắc ngôi sao ấy sau cùng.","Đây là bản thử. Ai có chìa khóa vào xưởng?",1],
				["tich","Kẻ cầm chìa khóa vừa ra lệnh đốt kho giấy.","Nhanh lên! Lửa bén sang nhà dân rồi."]]
		3:
			return [["neri","Cả ba nhà đã ra. Bà giữ sổ còn sống!" if h.houses==3 else "Chỉ hai nhà ra kịp. Tôi đã đợi ở cổng.","Tôi vẫn nghe tiếng thìa gõ vào bát.",1],
				["aren","Cả Lyr và Vael đều đưa quân đến đón dân.","Hai lá cờ. Chỉ còn một dây kéo.",0]]
		4:
			return [[h.banner,"Thuyền đi lúc nước lên. Thuốc ta đã chia." if h.banner=="ilyra" else "Cất Ấn Sao đi. Ta sẽ che lưng cho anh.","Đài vẫn phát lệnh cũ. Đó là giọng của Doãn."],
				["neri","Chính bác ấy dạy tôi đánh chuông.","Ba tiếng ngắn là gọi người về nhà.",1]]
		5:
			var end := []
			if h.bell:
				end.append(["doan","Tôi là Doãn. Tôi đã ký bằng tên người chết.","Xin ghi lời khai này dưới tên thật của tôi."])
				end.append(["neri","Bà giữ sổ đã ký làm chứng. Bác sẽ ra tòa." if h.witness else "Chỉ còn lời bác. Tôi sẽ chép lại từng chữ.","Ba tiếng chuông. Lần này mọi người được về.",3])
			else:
				end.append(["aren","Doãn đã ngã. Ngọn đèn cũng tắt.","Chúng ta giữ được người, mất lời khai.",1])
				end.append(["neri","Ta còn bản dập. Tôi sẽ đưa nó tới Lyr." if h.get("rubbing",false) else "Ta sẽ cần người biết nhận mặt chữ của cha.","Tên ông sẽ không nằm dưới quân lệnh này.",2])
			end.append(["archer","Em tôi vừa đếm được bảy đốm sáng trên núi.","Mọi đài đều đã tắt. Vậy ai đáp lời ta?"] if active(r,"archer") else ["neri","Bên kia núi, bảy đốm sáng vừa bật lên.","Có người trả lời bằng mật hiệu của cha.",0])
			return end
	return []
