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
	if r is Dictionary and r.get("version") == 1 and r.get("team", {}) is Dictionary and r.get("team", {}).has("aren"):
		return r
	return {}

static func save_record(record: Dictionary, path := SAVE) -> bool:
	if record.is_empty():
		return false
	var cfg := ConfigFile.new()
	cfg.load(path)
	cfg.set_value("chapter", record.objective, record)
	cfg.set_value("chapter", "last", record)
	return cfg.save(path) == OK
