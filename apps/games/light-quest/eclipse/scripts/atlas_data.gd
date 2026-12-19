extends RefCounted
## Bounds use the same local coordinates as the chapter builders. The second
## rectangle is the readable diagram, where small ledges get extra space.
const NAMES := ["Làng Trăng", "Rừng Vọng", "Hầm Bóng", "Tháp Gió",
    "Vườn Treo", "Đỉnh Nguyệt", "Đường Chân Trời", "Bờ Đá & Hải Đăng","Bến Chìm","Hải Đăng Cuối Triều"]
const COLORS := ["#bd96df", "#9bc99e", "#ceb49b", "#8bbfdd",
    "#92cec3", "#b3a6e5", "#96b6df", "#9dbee8","#85caca","#eac88b"]
const LOW_NAMES := [
    ["Ngõ Làng", "Mái Tháp Chuông", "Trụ Ký Ức", "Sân Chuông Tàn", "Gác Gửi Thư", "Xưởng Chuông Treo", "Buồng Chuông Bùn"],
    ["Bìa Rừng", "Lối Tán Rừng", "Trụ Tiếng Vọng", "Hang Lang Vương", "Chòi Đèn Tắt", "Giàn Phơi Mực"],
    ["Cửa Hầm", "Hành Lang Tinh Tú", "Trụ Ký Ức", "Điện Dệt Bóng", "Giếng Bản Đồ","Hang Ngấn Nước","Kho Bia Dòng Cũ"]
]
const HIGH_NAMES := [
    ["Chân Tháp", "Tầng Mây", "Phòng Di Vật", "Thiên Chung", "Trạm Đổi Gió", "Cầu Buồm Lật"],
    ["Gốc Vườn", "Tán Mây", "Phòng Di Vật", "Sân Lang Vương", "Sân Tập Dây Neo", "Hiên Gió Nghiêng", "Nhà Ươm Buồm"],
    ["Chân Đỉnh", "Vách Mây", "Phòng Di Vật", "Đỉnh Nhật Thực","Sườn Cờ Gió","Đài Soi Dòng Cũ"]
]
const LOW_WORLD := [Rect2(0, 170, 715, 300), Rect2(715, 110, 565, 203),
    Rect2(715, 313, 565, 157), Rect2(1280, 165, 640, 305)]
const LOW_DRAW := [Rect2(47, 182, 146, 76), Rect2(214, 70, 178, 71),
    Rect2(226, 182, 154, 76), Rect2(416, 173, 144, 94)]
const HIGH_WORLD := [Rect2(0, 0, 1440, 470), Rect2(0, -640, 1440, 640),
    Rect2(0, -960, 1440, 320), Rect2(0, -1900, 1440, 940)]
const HIGH_DRAW := [Rect2(78, 255, 222, 60), Rect2(218, 180, 240, 55),
    Rect2(103, 106, 211, 54), Rect2(249, 27, 203, 60)]
const COAST_NAMES := ["Vách Biển", "Hầm Vòm", "Đài Canh", "Sân Hải Đăng", "Hầm Chuông Triều", "Bãi Đèn Trôi", "Bến Trở Về"]
const COAST_WORLD := [Rect2(0, 110, 1326, 365), Rect2(1326, 90, 1164, 410),
    Rect2(2490, -75, 1050, 345), Rect2(3540, -95, 880, 365), Rect2(0, 475, 1260, 365), Rect2(4420, 20, 1280, 540), Rect2(5700, 70, 560, 490)]
const COAST_DRAW := [Rect2(36, 163, 120, 70), Rect2(174, 191, 118, 91),
    Rect2(312, 103, 115, 82), Rect2(448, 68, 119, 69), Rect2(31, 265, 137, 66), Rect2(436, 159, 131, 68), Rect2(431, 251, 139, 72)]
const TIME_NAMES := ["Bờ Đá", "Cầu Đồng", "Đài Canh", "Hải Đăng", "Hầm Dẫn Nước",
    "Tiệm Bà Lam", "Lối Dưới Cầu"]
const TIME_WORLD := [Rect2(0, 250, 730, 316), Rect2(730, 256, 400, 210),
    Rect2(1130, 260, 820, 205), Rect2(1950, 140, 650, 330),
    Rect2(288, 566, 490, 158), Rect2(2800, 280, 960, 187),
    Rect2(730, 466, 400, 125)]
const TIME_DRAW := [Rect2(32, 155, 117, 66), Rect2(174, 152, 104, 57),
    Rect2(305, 137, 110, 67), Rect2(449, 91, 110, 81),
    Rect2(36, 266, 130, 56), Rect2(75, 40, 151, 62),
    Rect2(185, 239, 121, 57)]
const ERAS := ["Quá khứ", "Hiện tại", "Tương lai"]
const SIZE := Vector2(600, 342)

static func names(region: int) -> Array:
    if region == 9: return ["Ngưỡng Đồng","Bể Soi","Thang Đối Trọng","Trạm Bấc","Phòng Kính","Ban Công Ba Đèn"]
    if region == 8: return preload("res://scripts/port_rescue.gd").NAMES
    if region < 3: return LOW_NAMES[region]
    if region < 6: return HIGH_NAMES[region - 3]
    return COAST_NAMES if region == 6 else TIME_NAMES

static func bounds(region: int) -> Array:
    if region == 9: return [Rect2(6500,200,200,330),Rect2(6700,200,420,355),Rect2(7120,80,420,480),Rect2(7540,200,270,315),Rect2(7810,130,760,390),Rect2(8570,150,350,340)]
    if region == 8: return [Rect2(4000,206,370,294),Rect2(4370,373,540,127),Rect2(4440,150,470,223),Rect2(4910,150,345,350),Rect2(5255,140,450,474),Rect2(5705,140,795,365)]
    if region == 0: return LOW_WORLD + [Rect2(246,-110,322,278), Rect2(925,-211,355,286), Rect2(125,560,695,370)]
    if region == 1: return LOW_WORLD + [Rect2(448, 45, 261, 125), Rect2(947,-206,333,293)]
    if region == 2: return LOW_WORLD + [Rect2(490,477,180,145),Rect2(180,628,470,304),Rect2(650,628,390,304)]
    if region < 3: return LOW_WORLD
    if region == 3: return HIGH_WORLD + [Rect2(1440,64,480,515),Rect2(1920,64,590,515)]
    if region == 4: return HIGH_WORLD + [Rect2(-380,-180,380,650), Rect2(-750,-180,370,650), Rect2(-1100,-180,350,650)]
    if region == 5: return HIGH_WORLD + [Rect2(1440,120,420,350),Rect2(1860,90,460,380)]
    if region < 6: return HIGH_WORLD
    return COAST_WORLD if region == 6 else TIME_WORLD

static func boxes(region: int) -> Array:
    if region == 9: return [Rect2(16,170,79,55),Rect2(109,219,93,64),Rect2(207,72,83,101),Rect2(307,169,78,62),Rect2(393,113,95,78),Rect2(506,62,86,73)]
    if region == 8: return [Rect2(22,175,85,59),Rect2(130,164,95,65),Rect2(175,60,112,60),Rect2(261,160,90,70),Rect2(376,203,95,78),Rect2(478,115,106,78)]
    if region == 0: return LOW_DRAW + [Rect2(45,58,129,65), Rect2(414,46,147,61), Rect2(112,274,152,55)]
    if region == 1: return LOW_DRAW + [Rect2(49, 61, 133, 65), Rect2(414,46,147,61)]
    if region == 2: return LOW_DRAW + [Rect2(63,269,126,61),Rect2(223,279,144,49),Rect2(413,279,145,49)]
    if region < 3: return LOW_DRAW
    if region == 3: return HIGH_DRAW + [Rect2(334,263,112,56),Rect2(470,248,110,57)]
    if region == 4: return HIGH_DRAW + [Rect2(359,258,105,56),Rect2(479,210,109,56),Rect2(474,115,117,58)]
    if region == 5: return HIGH_DRAW + [Rect2(330,255,107,55),Rect2(466,235,117,58)]
    if region < 6: return HIGH_DRAW
    return COAST_DRAW if region == 6 else TIME_DRAW

static func exists(region: int, room: int, era: int, repaired: bool) -> bool:
    if region != 7: return true
    if room == 5: return era == 0
    if room == 6: return era == 2 and not repaired
    return true

static func key(region: int, room: int, era: int) -> String:
    return "%d/%d/%d" % [region, room, era if region == 7 else 0]

static func locate(region: int, position: Vector2, era: int, repaired: bool) -> int:
    var areas := bounds(region)
    var nearest := -1
    var distance := INF
    for i in areas.size():
        if not exists(region, i, era, repaired): continue
        var rect: Rect2 = areas[i]
        if rect.has_point(position): return i
        var closest := position.clamp(rect.position, rect.end)
        var gap := position.distance_squared_to(closest)
        if gap < distance:
            nearest = i
            distance = gap
    return nearest

static func project(region: int, room: int, local: Vector2, inline_label := false) -> Vector2:
    var source: Rect2 = bounds(region)[room]
    var target: Rect2 = boxes(region)[room]
    var ratio := ((local - source.position) / source.size).clamp(Vector2.ZERO, Vector2.ONE)
    if region == 4: ratio.x = 1 - ratio.x
    target = target.grow(-11)
    if inline_label:
        target.position.y += 19
        target.size.y -= 19
    return target.position + ratio * target.size

# Each leg joins gameplay that already exists. A named key resolves using live progression.
static func links(region: int, era: int, repaired: bool) -> Array:
    if region < 3:
        var paths := [[0, 2, ""], [0, 1, "wind"], [1, 2, "seal"], [2, 3, "sigils"]]
        if region == 0: paths.append_array([[0,4,"paw"],[0,6,""],[6,2,"shuttle"]])
        if region == 1: paths.append_array([[0, 4, "watch"], [4, 1, "watch"]])
        if region == 2: paths.append_array([[0, 4, "well"], [4, 2, "outlet"],[4,5,"outlet"],[5,6,""]])
        if region < 2: paths.append([1, 5, "rigging"])
        return paths
    if region == 3: return [[0,1,"crystal"],[1,2,"bell"],[2,3,"relic"],[0,4,"crystal"],[4,5,""]]
    if region == 4: return [[0,1,"crystal"],[1,2,"bell"],[2,3,"relic"],[0,4,""],[4,5,""],[5,6,"loom"],[4,6,"haul"]]
    if region == 5: return [[0,1,"crystal"],[1,2,"bell"],[2,3,"relic"],[0,4,"crystal"],[4,5,""]]
    if region < 6: return [[0, 1, "crystal"], [1, 2, "bell"], [2, 3, "relic"]]
    if region == 6: return [[0, 1, "coast1"], [1, 2, "coast2"], [2, 3, "warden"], [0, 4, ""], [3, 5, "lamp"], [5, 6, "ferry"]]
    if region == 9: return [[0,1,""],[1,2,"mirror"],[2,3,"drum"],[3,4,""],[4,5,"lens"]]
    if region == 8: return [[0,1,""],[1,2,""],[1,3,""],[3,4,"sluice"],[4,5,""]]
    var legs := [[0, 1, ""], [2, 3, ""], [0, 4, ""]]
    if era == 0: legs.append([0, 5, ""])
    if era == 2 and not repaired:
        legs.append_array([[1, 6, ""], [6, 2, "moth"]])
    else: legs.append([1, 2, ""])
    return legs

# Cartographer's overview. IDs match the playable-area bounds above in every chapter.
const WORLD_ROOMS := [
    [Rect2(17,132,49,23), Rect2(76,100,58,20), Rect2(80,146,45,23), Rect2(141,136,46,26), Rect2(17,96,43,20), Rect2(140,72,48,19),Rect2(55,174,46,18)],
    [Rect2(209,123,43,22), Rect2(250,69,58,21), Rect2(258,110,42,21), Rect2(322,102,44,27), Rect2(211,88,38,18), Rect2(320,42,49,19)],
    [Rect2(174,218,50,19), Rect2(239,190,51,20), Rect2(243,238,45,22), Rect2(318,237,48,30), Rect2(179,254,43,21),Rect2(233,267,41,17),Rect2(287,269,41,17)],
    [Rect2(410,183,53,22), Rect2(428,137,38,23), Rect2(400,91,45,23), Rect2(429,48,40,23),Rect2(382,216,46,19),Rect2(368,281,46,19)],
    [Rect2(492,152,54,20), Rect2(515,112,43,22), Rect2(493,74,40,19), Rect2(525,36,51,19),Rect2(501,186,43,18),Rect2(462,220,46,20),Rect2(411,252,46,23)],
    [Rect2(600,118,49,20), Rect2(637,85,43,21), Rect2(610,53,37,18), Rect2(648,23,47,21),Rect2(664,127,43,18),Rect2(718,123,45,18)],
    [Rect2(546,231,54,24), Rect2(607,257,45,24), Rect2(670,224,42,23), Rect2(726,194,55,27), Rect2(535,281,56,22), Rect2(740,246,42,21), Rect2(745,308,42,22)],
    [Rect2(12,226,34,17),Rect2(55,223,33,16),Rect2(95,224,31,18),Rect2(135,210,34,18),Rect2(12,259,34,17),Rect2(52,285,34,16),Rect2(55,254,33,17)],
    [Rect2(94,291,27,14),Rect2(123,311,29,13),Rect2(155,300,29,14),Rect2(199,300,30,14),Rect2(239,300,32,14),Rect2(280,300,35,14)],
    [Rect2(325,316,25,13),Rect2(354,317,26,15),Rect2(381,303,23,17),Rect2(417,312,24,16),Rect2(445,303,27,17),Rect2(479,285,29,15)]
]
const WORLD_LABELS := [Vector2(28,92), Vector2(223,55), Vector2(199,292),
    Vector2(375,29), Vector2(493,15), Vector2(624,158), Vector2(637,302), Vector2(12,199), Vector2(226,335),Vector2(420,339)]
