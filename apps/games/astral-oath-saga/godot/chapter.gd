extends RefCounted
# PROPOSED • P01-M001
const OPENING = [
	["neri", "Lệnh đốt cầu có dấu của cha tôi.", "Nhưng ông đã mất ba mùa đông rồi."],
	["aren", "Vậy ta giữ cầu. Neri, mang lệnh giả đến trạm gác.", "Ta sẽ chặn tên chỉ huy."],
	["lia", "Cung thủ bên kia bị ép đánh. Họ giữ em cậu ấy.", "Hạ lính gác, giữ cung thủ sống rồi chọn Nói chuyện."]
]
const PARLEY = [
	["archer", "Con bé chạy sang bờ bên kia rồi…", "Sao anh lại cứu em gái của kẻ vừa bắn anh?"],
	["aren", "Vì nó cũng đang chạy trốn như dân làng tôi.", "Cậu còn muốn giương cung về phía họ không?"],
	["archer", "Tôi là Rin. Cho tôi đi cùng. Anh cầm lấy Ấn Sao.", "Aren +100 EXP  •  Lượt sau chọn Aren › Trang bị › Dùng Ấn"]
]
const SAVE = "user://bridge-v1.cfg"

static func read_record(path := SAVE) -> Dictionary:
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return {}
	var r = cfg.get_value("chapter", "last", {})
	if not (r is Dictionary) or r.get("version")!=1 or not (r.get("team") is Dictionary):
		return {}
	var stage := int(r.get("stage",1))
	if stage<1 or stage>5 or not r.team.has("aren") or not r.team.has("neri"):
		return {}
	if not r.has_all(["objective","gold","seals","round","next"]) or not r.objective in ["alternate","defeat_boss"]:
		return {}
	var h = r.get("history",{})
	if not (h is Dictionary) or (stage>=4 and not h.get("banner","") in ["maerin","ilyra"]):
		return {}
	for id in r.team:
		var u = r.team[id]
		if not (u is Dictionary) or u.get("id")!=id or u.get("side")!="player" or not u.has_all(["hp","max_hp","progression","move","power","def","uses","min_range","max_range"]):
			return {}
		if not (u.progression is Dictionary) or not u.progression.has_all(["level","xp","weapons","equipped","salves","skill","charges"]):
			return {}
	return r

static func save_record(record: Dictionary, path := SAVE) -> bool:
	if record.is_empty():
		return false
	var cfg := ConfigFile.new()
	cfg.load(path)
	if record.get("stage",1)==1:
		cfg.set_value("chapter",record.objective,record)
	else:
		cfg.set_value("story",record.id,record)
	# Retain the last cleared checkpoint across a failed attempt or later replay.
	var last = cfg.get_value("chapter","last",{})
	if last is Dictionary and last.get("stage",0)>record.get("stage",1):
		cfg.set_value("chapter","furthest",last)
	if record.get("stage",1)>=cfg.get_value("chapter","furthest",{}).get("stage",0):
		cfg.set_value("chapter","furthest",record)
	cfg.set_value("chapter", "last", record)
	return cfg.save(path) == OK
