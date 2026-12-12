extends RefCounted
## Campaign reward ledger. The illustrated map and actual rewards read the same entries.
const SPECIES := {
    "bell_crab":{"name":"Cua Kẹp Chuông", "art":-1, "gift":"Liềm Vỏ Chuông", "effect":"Chờ càng khép hoặc vòng ra sau. An nhận liềm đánh nhanh, tầm ngắn.", "color":"#e5bb78"},
    "ink_moth":{"name":"Ngài Chép Mực", "art":-2, "gift":"Bút Sao Rơi", "effect":"Bước khỏi vòng mực trước khi nét bút chạm đất. Kha nhận bút bắn hai nét.", "color":"#bcb4f5"},
    "wolf": {"name":"Sói Bóng Tối", "art":0, "gift":"Dấu Chân Sói", "effect":"Lướt hồi nhanh hơn 25%. Dấu chân bạc mở một lối ở Làng Trăng.", "color":"#aac9f2"},
    "golem":{"name":"Golem Đá", "art":2, "gift":"Nhịp Đá", "effect":"Giảm thêm 0,7 giây hồi tuyệt kỹ Q.", "color":"#e8b27f"},
    "bat":  {"name":"Dơi Pha Lê", "art":5, "gift":"Tai Dơi", "effect":"Nguyệt Nhãn soi đèn xa hơn 90 bước. Có thể đọc chữ ở mặt sau một lá thư.", "color":"#d6a5eb"},
    "mage": {"name":"Pháp Sư Bóng", "art":4, "gift":"Tụ Quang", "effect":"Hồi chiêu L sớm hơn 1,5 giây. Nhịp Tụ Quang đánh thức đèn gác Rừng Vọng.", "color":"#8fdcc8"}
}
const FAUNA := [["wolf","golem","bell_crab"], ["wolf","bat","ink_moth"], ["golem","mage"], [], [], [], [], ["golem","bat","mage"], [], []]
const BOSS_GIFTS := [
    ["Khiên Chuông", "Dùng Chuông Vọng tạo 0,5 giây bảo hộ."],
    ["Nanh Vọng", "Bắt đầu lướt K gây 1 sát thương tới địch ở gần, trong tầm nhìn."],
    ["Hút Bóng", "Hạ một quái thường hồi 1 máu."],
    ["Tơ Gió", "Móc Tơ Nguyệt thành công hồi ngay lướt K."],
    ["Phấn Mây", "Dùng Nguyệt Nhãn hồi 1 máu."],
    ["Mạch Đỉnh", "Thiên Giáng gây thêm 1 sát thương khi chạm đất."],
    ["Dư Đăng", "Dùng tuyệt kỹ Q hồi 1 máu."],
    ["Áo Sương", "Chạm neo Tơ Nguyệt để được bảo hộ 0,45 giây."],
    ["Áo Triều","Lướt cho 0,36 giây bảo hộ."],
    ["Mắt Bình Minh","Nguyệt Nhãn hồi ngay Tơ Nguyệt."]
]
const TECHS := ["Trăng Rời", "Tháo Nút", "Dội Tinh", "Vỏ Ngân", "Mưa Chữ"]
const DESCRIPTIONS := ["Q phóng thêm một lưỡi sáng gây 2 sát thương.", "Q hồi ngay Lướt và chiêu L.", "Q tạo địa chấn gây 2 sát thương trong vòng 190 bước.", "Sau Q, càng đồng đỡ và phản đòn trong 0,7 giây.", "Sau Q, ba nét mực rơi dọc đường phía trước."]
const CAP := 5
var kills := {}
var trophies := []
var sparks := 0
var cores := 0
var charge := [0,0,0,0,0]
var walks := [false,false]
var loft_open := false
var letter := false
var second_ink := false
var survey: Array[String] = []
var well_open := false
var well_chart := false
var watch_open := false
var watch_report := false
var bells_open := false
var shuttle_found := false
var thread_tied := false

func known(kind: String) -> bool:
    return int(kills.get(kind, 0)) > 0

func collect(kind: String) -> bool:
    if not SPECIES.has(kind): return false
    var first := not known(kind)
    kills[kind] = mini(99999, int(kills.get(kind, 0)) + 1)
    sparks += 1
    return first

func claim_boss(region: int) -> void:
    if trophies.has(region): return
    trophies.append(region)
    cores += 1

func rank(index: int) -> int:
    if charge[index] == CAP: return 2
    return 1 if charge[index] >= 2 else 0

func feed(index: int, core: bool) -> bool:
    if index < 0 or index >= charge.size() or charge[index] >= CAP: return false
    if (cores if core else sparks) < 1: return false
    var energy := 3 if core else 1
    if core: cores -= 1
    else: sparks -= 1
    var used := mini(energy, CAP - int(charge[index]))
    charge[index] += used
    sparks += energy - used
    return true

func save_state() -> Dictionary:
    return {"kills":kills.duplicate(), "trophies":trophies.duplicate(), "sparks":sparks, "cores":cores,
        "walks":walks.duplicate(), "charge":charge.duplicate(), "loft":loft_open, "letter":letter, "ink":second_ink,
        "survey":survey.duplicate(), "well_open":well_open, "well_chart":well_chart, "watch_open":watch_open, "watch_report":watch_report,
        "bells_open":bells_open, "shuttle_found":shuttle_found, "thread_tied":thread_tied}

func restore(data: Dictionary) -> void:
    kills.clear()
    var seen = data.get("kills", {})
    if seen is Dictionary:
        for key in SPECIES: kills[key] = clampi(int(seen.get(key, 0)), 0, 99999)
    trophies.clear()
    var marks = data.get("trophies", [])
    if marks is Array:
        for n in marks:
            var i := int(n)
            if i >= 0 and i < BOSS_GIFTS.size() and not trophies.has(i): trophies.append(i)
    sparks = maxi(0, int(data.get("sparks", 0)))
    cores = maxi(0, int(data.get("cores", 0)))
    var paths = data.get("walks", [])
    for i in walks.size(): walks[i] = paths is Array and i < paths.size() and paths[i] == true
    var levels = data.get("charge", [])
    for i in charge.size(): charge[i] = clampi(int(levels[i]), 0, CAP) if levels is Array and i < levels.size() else 0
    loft_open = data.get("loft", false) == true
    letter = loft_open and data.get("letter", false) == true
    second_ink = letter and data.get("ink", false) == true
    well_open = data.get("well_open", false) == true
    well_chart = well_open and data.get("well_chart", false) == true
    survey.clear()
    var records = data.get("survey", [])
    if records is Array:
        for key in ["staff","rubbing","vane","lens"]:
            if key in records: survey.append(key)
    for pair in [["channel","rubbing"],["steam","channel"],["thread","steam"]]:
        if records is Array and pair[0] in records and pair[1] in survey: survey.append(pair[0])
    watch_open = known("mage") and data.get("watch_open", false) == true
    watch_report = watch_open and data.get("watch_report", false) == true
    bells_open = data.get("bells_open", false) == true
    shuttle_found = bells_open and data.get("shuttle_found", false) == true
    thread_tied = shuttle_found and data.get("thread_tied", false) == true
