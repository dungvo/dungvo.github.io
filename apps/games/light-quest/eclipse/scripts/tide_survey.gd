extends Node2D
## Two halves of the survey that Tín's family made before the river changed course.
const WELL_DOOR := Vector2(507,580)
const CAVE_DOOR := Vector2(226,898)
const STAFF := Vector2(529,820)
const RUBBING := Vector2(922,770)
const VALVE := Vector2(785,856)
const THREAD := Vector2(974,898)
const BANK := Vector2(1180,432)
const VANE := Vector2(1745,311)
const LENS := Vector2(2182,271)
const CAVE_FLOORS := [Rect2(180,922,858,35), Rect2(376,878,96,18), Rect2(478,844,122,18),
    Rect2(664,876,88,16), Rect2(761,828,91,17), Rect2(854,794,153,20)]
const PEAK_FLOORS := [Rect2(1440,456,880,66), Rect2(1506,395,106,18), Rect2(1614,335,210,23),
    Rect2(1880,402,97,17), Rect2(1988,348,113,17), Rect2(2110,295,170,24)]
var game: Node2D
var mountain := false
var below := false

func build_cave(routes: Node2D) -> void:
    game = routes.game
    position.x = routes.base_x
    z_index = -2
    for floor_rect: Rect2 in CAVE_FLOORS:
        routes._platform(floor_rect.position, floor_rect.size)

func build_peak(sky: Node2D) -> void:
    game = sky.game
    mountain = true
    position.x = sky.origin
    z_index = -1
    for floor_rect: Rect2 in PEAK_FLOORS:
        sky._platform(floor_rect)
    sky._anchor(Vector2(2050,272))

func caption(world: Vector2) -> String:
    var p := to_local(world)
    if mountain:
        if p.distance_to(VANE) < 60: return "E · Xoay chong chóng theo gió sông"
        if p.distance_to(LENS) < 60: return "E · Nhìn xuống lòng sông cũ"
        return "Theo dải lụa lên đài kính" if p.x >= 1440 else ""
    if p.distance_to(WELL_DOOR) < 29 and game.echoes.well_chart: return "E · Theo thang dây xuống ngấn nước"
    if not below:
        if "thread" in game.echoes.survey and p.distance_to(BANK)<40: return "E · Theo chỉ bạc về kho bia"
        return ""
    if p.distance_to(THREAD)<44 and "steam" in game.echoes.survey:
        return "E · Theo rãnh lên bờ" if "thread" in game.echoes.survey else "E · Gỡ nút chỉ bạc"
    if p.distance_to(VALVE)<120 and "rubbing" in game.echoes.survey:
        if "steam" in game.echoes.survey: return "Hơi nước hé hốc ở chân bia phía đông"
        if "channel" in game.echoes.survey: return "Sáp còn bịt mắt van · Bện Mưa Đèn Qua Bãi vào dòng nước"
        return "Rãnh trên đồng có dáng lưỡi kiếm · Bện Kiếm Rẽ Con Nước"
    if p.distance_to(CAVE_DOOR) < 45: return "E · Trở lên Giếng Bản Đồ"
    if p.distance_to(STAFF) < 50: return "E · Hạ thước theo vạch nước"
    if p.distance_to(RUBBING) < 50: return "E · In dấu lòng sông lên vải"
    return "Hai vạch trên thước từng ở ngang mặt nước."

func interact(world: Vector2) -> bool:
    var p := to_local(world)
    if not mountain and below and p.distance_to(THREAD)<44 and "steam" in game.echoes.survey and "thread" not in game.echoes.survey:
        _record("thread","Hai mũi ngắn, một mũi dài. Kha gỡ sợi bạc khỏi nút võng. Bên kia vách, Tín kéo trả. Rãnh dẫn thẳng lên bờ trước đấu trường.")
        return true
    if not mountain and "thread" in game.echoes.survey and p.distance_to(THREAD if below else BANK)<40:
        _cross(BANK if below else THREAD)
        return true
    if not mountain and game.echoes.well_chart and ((not below and p.distance_to(WELL_DOOR) < 29) or (below and p.distance_to(CAVE_DOOR) < 45)):
        _cross(WELL_DOOR if below else CAVE_DOOR)
        return true
    if mountain:
        if p.distance_to(VANE) < 52:
            _record("vane","Một dải lụa nhỏ buộc thấp hơn hai dải kia. Linh từng đứng đây, đọc hướng gió cho cha dưới bến.")
        elif p.distance_to(LENS) < 52:
            if not game.echoes.survey.has("vane"): game._say("Kính phủ sương. Xoay cánh hứng gió trên bệ phía tây.",3)
            elif not game.echoes.survey.has("rubbing"): game._say("Trong hộc kính thiếu bản in. Trên nắp khắc hình cái giếng ở Hầm Bóng.",4)
            else: _record("lens","Qua bản in, dòng cũ nằm ngay dưới bóng ngọn đèn. Tín đã vẽ đúng: khi nước lên, phải dẫn ghe vòng qua chân cầu.")
        else: return false
    elif below and p.distance_to(STAFF) < 50:
        _record("staff","Thước đồng dừng ở vạch thứ ba. Cùng một nét dao, cha đánh dấu mực nước cả ở đây lẫn trên bến.")
    elif below and p.distance_to(RUBBING) < 50:
        if not game.echoes.survey.has("staff"): game._say("Bia còn ngập. Hạ thước bên trái để tháo nước.",3)
        else: _record("rubbing","Đặt vải lên bia. Nét sông hiện ra với một lỗ tròn ở giữa. Hai mũi chỉ ngắn dẫn ra rãnh hình kiếm, mũi dài chỉ vào van bịt sáp. Linh ghi ở mép: ‘Đưa lên kính phía đông Đỉnh Nguyệt.’")
    else: return false
    return true

func _cross(destination: Vector2) -> void:
    below = not below
    queue_redraw()
    game.cam.limit_bottom = 1060 if below else 600
    game.cam.position.y = -40 if below else -142
    game.hero.position = to_global(destination)
    game.hero.velocity = Vector2.ZERO
    game._snap_view()
    game.atlas.survey()

func wick_impact(art: int, center: Vector2, view: Rect2) -> void:
    if mountain or not below or "rubbing" not in game.echoes.survey: return
    var valve := to_global(VALVE)
    if not view.has_point(valve) or absf(center.x-valve.x) >= (99 if art==0 else 112): return
    var mark := ""
    if art==0 and "channel" not in game.echoes.survey: mark="channel"
    elif art==2 and "channel" in game.echoes.survey and "steam" not in game.echoes.survey: mark="steam"
    if mark.is_empty(): return
    game.echoes.survey.append(mark)
    game._persist()
    queue_redraw()
    game._burst(valve, Color("#a5eadc"), 16, 78)
    game.sound.play_cue("light")
    game._say("Dòng nước rẽ vào van. Một nút sáp nổi lên." if art==0 else "Hơi nóng đẩy bật nắp. Sợi bạc trôi về chân bia.",4)

func _record(key: String, words: String) -> void:
    if not game.echoes.survey.has(key):
        game.echoes.survey.append(key)
        if key in ["rubbing","lens"]: game.echoes.cores += 1
        game.sound.play_cue("light")
        game._persist()
    queue_redraw()
    game.dialogue_label.text = words + "\nE · Gấp sổ"
    game._show_dialogue(true)

func _draw() -> void:
    if not is_instance_valid(game): return
    var gold := Color("#f0ca85")
    var teal := Color("#96dbd5")
    var timber := Color("#54485b")
    if mountain:
        for mast: Vector2 in [VANE,LENS]:
            draw_line(mast+Vector2(0,24),mast+Vector2(0,-48),timber,8,true)
        var hub := VANE+Vector2(0,-41)
        for i in range(4):
            var arm := Vector2.from_angle(i*PI/2+(0.4 if game.echoes.survey.has("vane") else 0.0))
            draw_colored_polygon(PackedVector2Array([hub,hub+arm*32,hub+arm*24+arm.orthogonal()*12]),gold if i%2 else teal)
        var glass := LENS+Vector2(0,-38)
        draw_circle(glass,29,Color("#2b495e"))
        draw_arc(glass,30,0,TAU,48,gold,4,true)
        draw_line(glass-Vector2(20,-13),glass+Vector2(20,-13),teal,3,true)
        if game.echoes.survey.has("lens"):
            draw_colored_polygon(PackedVector2Array([glass,glass+Vector2(118,135),glass+Vector2(175,135)]),Color("#e5d68e50"))
        return
    if not below:
        if "thread" in game.echoes.survey:
            draw_line(BANK+Vector2(0,20),BANK+Vector2(0,-23),gold,3,true)
            draw_arc(BANK,9,0,TAU,20,teal,2,true)
    else:
        draw_texture_rect(preload("res://assets/eclipse/cistern-waterworks.webp"),Rect2(-170,605,1620,462),false)
    for door: Vector2 in ([CAVE_DOOR] if below else [WELL_DOOR]):
        for x in [-9,9]:
            draw_line(door+Vector2(x,-18),door+Vector2(x,24),timber,4,true)
        for y in range(-15,24,8):
            draw_line(door+Vector2(-9,y),door+Vector2(9,y),gold,2,true)
    if not below: return
    draw_line(STAFF+Vector2(0,21),STAFF+Vector2(0,-56),gold,5,true)
    for i in range(6):
        draw_line(STAFF+Vector2(-2,-48+i*10),STAFF+Vector2(11,-48+i*10),teal,2,true)
    var stone := Rect2(RUBBING-Vector2(26,28),Vector2(52,51))
    draw_rect(stone,Color("#394961"))
    draw_rect(stone,gold,false,2)
    draw_polyline(PackedVector2Array([RUBBING+Vector2(-15,15),RUBBING+Vector2(-6,-8),RUBBING+Vector2(5,3),RUBBING+Vector2(16,-17)]),teal,3,true)
    var water_y := 888 if game.echoes.survey.has("staff") else 800
    draw_rect(Rect2(650,water_y,379,921-water_y),Color("#78bec736"))
    draw_line(Vector2(650,water_y),Vector2(1029,water_y),teal,1.4,true)
    if "rubbing" in game.echoes.survey:
        draw_arc(VALVE,18,0,TAU,32,gold,4,true)
        draw_line(VALVE-Vector2(11,0),VALVE+Vector2(11,0),gold,3,true)
        if "channel" in game.echoes.survey:
            draw_polyline(PackedVector2Array([VALVE,VALVE+Vector2(21,23),THREAD+Vector2(-18,7)]),teal,4,true)
        if "steam" in game.echoes.survey:
            for i in 3: draw_arc(VALVE+Vector2(i*8-8,-17-i*6),7,PI,TAU,14,Color("#d6f6e4bd"),2,true)
            draw_arc(THREAD,11,0,TAU,22,Color("#eee6d4"),3,true)
