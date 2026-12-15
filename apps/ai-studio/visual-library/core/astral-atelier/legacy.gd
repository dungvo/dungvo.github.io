extends RefCounted
# Proposed progression sandbox, deliberately separate from campaign saves.
var level := 40
var cap := 40
var xp := 0
var equipped := ""
const WEAPONS = ["Nguyệt Kiếm", "Thiên Cung", "Tinh Trượng", "Thương Tro"]
const REQUIREMENTS = [40, 45, 50, 1]


func required():
	return 100 + (level - 40) * 20


func inherit_at(site: int):
	if site == 0 and cap == 40 and level == 40:
		cap = 45
		return "Đã mở giới hạn 45. Thử đấu với địch cấp 40."
	if site == 1 and cap == 45 and level == 45:
		cap = 50
		return "Đã mở giới hạn 50."
	return "Cần đạt cấp 45 ở di tích thứ nhất." if cap < 50 else "Đã nhận cả hai truyền thừa."


func train(enemy: int):
	if enemy < 40:
		return "Địch dưới cấp 40 • Không nhận EXP"
	if level >= cap:
		return "Đã đạt trần. Hãy tìm di tích tiếp theo." if cap < 50 else "Đã đạt cấp tối đa."
	xp += 80
	if xp < required():
		return "+80 EXP"
	xp -= required()
	level += 1
	if level == cap:
		xp = 0
		return "Mở kỹ năng • " + ("Nguyệt Ảnh" if level == 45 else "Thiên Thệ")
	return "Đạt cấp %d • Công +2" % level


func equip(index: int):
	if level < REQUIREMENTS[index]:
		return "Cần cấp %d" % REQUIREMENTS[index]
	equipped = WEAPONS[index]
	return "Đã trang bị " + equipped
