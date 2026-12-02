extends Node2D
const BACK := preload("res://assets/eclipse/sluice-port.webp")
const BELL := Vector2(4380,425)
const SPAR := Vector2(4280,285)
const QUIVER := Vector2(4280,330)
const START := Vector2(4080,432)
const WINCH := Vector2(4770,272)
const CAGE := Vector2(5010,432)
const RING := Vector2(5200,418)
const REST := Vector2(5450,432)
const LEDGER := Vector2(6360,432)
const TICKET := Vector2(5585,565)
const MAST:=Vector2(5490,242)
const CABIN:=Vector2(5490,288)
var hull_hooked:=false
const PORT_END := 6500
const END_X := 8920
const WICK := Vector2(7700,432)
const FERRY := Vector2(8860,375)
const BEACON := Vector2(8750,375)
var shutter: StaticBody2D
const MIRROR := Vector2(6860,507)
const DRUM := Vector2(7370,281)
var mirror_gate: StaticBody2D
const NAMES := ["Cọc Dây","Sân Tời","Gác Buồm","Lồng Chắn Rác","Trụ Cạn","Cửa Xả"]
var aiming := false
var aim_clock := 0.0
var flight := -1.0
var offset := 0.0
var gate: StaticBody2D
var game: Node2D
var sky: Node2D
var archer := Sprite2D.new()

func build(host: Node2D) -> void:
    sky = host
    game = sky.game
    position.x = sky.origin
    sky._platform(Rect2(4000,456,1270,50),false)
    if game.sea.practice_bell: lower_spar()
    sky._platform(Rect2(5260,456,260,50),false)
    sky._platform(Rect2(5500,589,240,45),false)
    sky._platform(Rect2(5695,456,805,50),false)
    sky._platform(Rect2(5510,522,86,15))
    sky._platform(Rect2(5630,521,90,15))
    if game.wicks.wake_open: raise_hull()
    sky._detail(5,REST+Vector2(0,24),Vector2(50,72))
    sky._detail(9,LEDGER+Vector2(0,24),Vector2(59,45))
    sky._marker("port_rest",REST+Vector2(0,24),"E · Nghỉ ở Trụ Cạn",4)
    sky._marker("port_ticket",TICKET+Vector2(0,24),"E · Nhặt vé ghe",3)
    sky._marker("port_ledger",LEDGER+Vector2(0,24),"E · Sổ trực cửa xả",3)
    sky._platform(Rect2(6500,456,200,50),false)
    sky._platform(Rect2(6700,531,510,56),false)
    sky._platform(Rect2(6690,489,76,14))
    sky._platform(Rect2(7050,475,95,16))
    sky._platform(Rect2(7140,416,98,16))
    sky._platform(Rect2(7230,358,103,16))
    sky._platform(Rect2(7325,305,225,30))
    sky._platform(Rect2(7525,456,1075,70),false)
    sky._platform(Rect2(8570,399,350,80),false)
    sky._platform(Rect2(7555,385,90,15))
    sky._platform(Rect2(7510,340,80,15))
    sky._marker("checkpoint",WICK+Vector2(0,24),"E · Trạm Bấc",4)
    sky._marker("ferry",FERRY+Vector2(0,24),"E · Ghe về làng",2)
    sky._marker("lantern",BEACON+Vector2(0,24),"E · Hạ đèn",3)
    if not game.sea.drum_lit:
        shutter = sky._wall(Rect2(7508,-220,17,525))
    sky._anchor(Vector2(7360,239))
    sky._marker("basin",MIRROR+Vector2(0,24),"4 · Soi mặt kính",3)
    sky._marker("drum",DRUM+Vector2(0,24),"5 · Rung đối trọng",4)
    if not game.sea.mirror_lit:
        mirror_gate = sky._wall(Rect2(7120,0,16,532))
    for r in [Rect2(4490,397,128,18),Rect2(4595,346,118,18),Rect2(4700,296,160,18)]:
        sky._platform(r)
    sky._anchor(Vector2(4720,242))
    sky._marker("return_rope",START+Vector2(0,24),"E · Về phao",2)
    sky._marker("port_winch",WINCH+Vector2(0,24),"E · Hãm tời",4)
    archer.texture = preload("res://assets/eclipse/linh-port.webp")
    archer.scale = Vector2.ONE * (72.0/archer.texture.get_height())
    archer.position = CAGE + Vector2(0,-12)
    archer.z_index = 4
    add_child(archer)
    if not game.sea.chain_cut:
        gate = sky._wall(Rect2(5224,156,18,300))
    sky._marker("port_ring",Vector2(5180,456),"Vòng giữ cửa",2)

func raise_hull() -> void:
    sky._platform(Rect2(CABIN.x-69,CABIN.y+24,138,14))
    var hull:=Sprite2D.new()
    hull.texture=preload("res://assets/eclipse/lantern-ferry.webp")
    hull.scale=Vector2.ONE*(178.0/hull.texture.get_width())
    hull.position=CABIN+Vector2(0,25-hull.texture.get_height()*hull.scale.y*0.40)
    hull.modulate=Color("#9aacb8")
    hull.z_index=-1
    add_child(hull)
    sky._anchor(MAST)
    sky._detail(9,CABIN+Vector2(22,23),Vector2(46,35))

func still_wake(view: Rect2, center: Vector2) -> void:
    if game.wicks.wake_open or not game.sea.chain_cut: return
    if not view.has_point(to_global(CABIN)) or absf(to_local(center).y-REST.y)>140: return
    game.wicks.wake_open=true
    raise_hull()
    game._persist()
    game._say("Sóng lặng. Vòng dây trên xác ghe vừa trồi lên.",3)

func lower_spar() -> void:
    sky._anchor(SPAR)
    sky._platform(Rect2(QUIVER.x-65,QUIVER.y+24,130,16))

func bow_target(start: Vector2, finish: Vector2) -> bool:
    if not game.sea.chain_cut or game.sea.practice_bell: return false
    var bell := to_global(BELL)
    if Geometry2D.get_closest_point_to_segment(bell,start,finish).distance_to(bell) > 17: return false
    game.sea.practice_bell = true
    lower_spar()
    game._persist()
    game.sound.play_cue("phase")
    game._say("Sào vừa hạ. Dùng dây cứu hộ của Linh để lên lấy ống tên.",4)
    return true

func interact(at: Vector2) -> void:
    var s = game.sea
    if game.wicks.wake_open and at.distance_to(CABIN)<50:
        if game.character!="Linh" or not (hull_hooked or game.wicks.hull_memory):
            game._say("Linh có thể móc dây vào cột buồm để đọc nét khắc.",3)
            return
        game.wicks.hull_memory=true
        game._persist()
        _read("Linh miết hai vết khía dưới ghế chèo. Một dài, một ngắn. Cha vẫn đánh dấu chiều cao của hai chị em ở đây, cả năm ghe chưa về.")
    elif s.practice_bell and at.distance_to(QUIVER)<48:
        s.quiver = true
        game._persist()
        _read("Ống tên của cha có rãnh ghì đuôi tên. Khi Linh nhảy bắn, tên gây thêm một sát thương.")
    elif at.distance_to(START)<50:
        s.swap_bank(game,false)
    elif at.distance_to(REST)<55 and s.chain_cut:
        s.port_rest = true
        game.checkpoint = to_global(REST)
        game.health = game.max_health
        game._persist()
        game._say("Đã nghỉ tại Trụ Cạn",2)
    elif at.distance_to(TICKET)<51 and s.chain_cut:
        if not s.ticket:
            s.ticket = true
            game.echoes.cores += 1
            game._persist()
        _read("Vé chuyến cuối có hai cái tên chồng lên nhau. Linh đã nhường chỗ ngồi của mình cho một người mẹ đang bế con.")
    elif at.distance_to(LEDGER)<58 and s.warden_down:
        if not s.ledger:
            s.ledger = true
            game.echoes.cores += 1
            game._persist()
        _read("Cha ghi mực đỏ vào ca trực cuối. “Nếu chỉ kịp thắp một ngọn đèn, hãy hạ nó xuống mặt nước. Mỗi người chèo ghe sẽ mang theo một bóng đèn của riêng mình.” Bìa sau giấu chìa khóa Hải Đăng Cuối Triều.")
    elif at.distance_to(WICK)<50 and s.drum_lit:
        s.wick_rest = true
        game.checkpoint = to_global(WICK)
        game.health = game.max_health
        game._persist()
        game._say("Đã nghỉ tại Trạm Bấc",2)
    elif at.distance_to(FERRY)<45:
        if not s.dawn:
            game._say("Người chèo ghe còn đợi đèn từ ban công.",2)
            return
        s.leave_mode(game)
        s.resume_port = false
        game.story_room = 0
        game.enter_journey(game.story_hero)
        s._arrive(game,s.PIER+Vector2(55,0))
        game.curtain.show_region("Bến đoàn tụ","Lần này Linh giữ đèn ở mũi ghe.")
    elif at.distance_to(BEACON)<57 and s.shade_down:
        if not s.dawn:
            s.dawn = true
            game.sound.play_cue("victory")
            game._persist()
        var ending := "Linh kéo dây. Ngọn đèn hạ ngang mặt nước. Tín đếm từng bóng ghe đang lần theo vệt sáng về nhà. Hai chị em giữ ca đèn đầu tiên của mình."
        if s.ticket: ending += " Trên chiếc ghe cuối, đứa bé trên tấm vé cũ giơ đèn đáp lại."
        if game.echoes.letter and game.echoes.well_chart: ending += " Dân làng theo bản đồ và lá thư tìm được cả những ghe mắc ở lạch giếng."
        game.dialogue_label.text = "Bình minh Cuối Triều\n"+ending+"\nE · Ngắm bình minh"
        game._show_dialogue(true)
    elif at.distance_to(DRUM)<55 and s.drum_lit:
        _read("Tang đồng nhả ra một dải vải. Linh nhận ra đường kim của mẹ. Những đêm cha đi ghe, mẹ đã giữ đèn trên tháp. Hai đầu sợi chỉ từng thuộc về hai người.")
    elif at.distance_to(WINCH)<56:
        s.braked = true
        game._persist()
        game.sound.play_cue("phase")
        game._say("Dây chùng xuống. Rung Chuông Vọng cạnh lồng chắn rác.",4)
    elif at.distance_to(CAGE)<65 and s.rescued and not s.chain_cut:
        if flight >= 0: return
        if not aiming:
            aiming = true
            aim_clock = 0
            game._say("Linh · Canh đầu ngắm ngang vòng đồng rồi nhấn E để bắn.",3)
        else:
            offset = cos(aim_clock*2.8)*52.0
            aiming = false
            flight = 0
            game.sound.play_cue("cast")
    elif at.distance_to(CAGE)<65 and s.chain_cut:
        game.swap_archer()
    elif at.distance_to(CAGE)<65:
        game.dialogue_label.text = ("Linh · Em tôi còn giữ đầu dây sao? Cha hạ đèn xuống dưới cầu để ghe nhìn được bóng đèn trên nước." if s.rescued else "Linh · Đừng kéo dây! Hãm tời trên gác rồi rung chốt đồng cạnh tôi.")+"\nE · Tiếp tục"
        game._show_dialogue(true)

func _read(line: String) -> void:
    game.dialogue_label.text = line+"\nE · Cất vào túi"
    game._show_dialogue(true)

func start_encounter() -> void:
    var keeper = preload("res://scripts/sluice_warden.gd").new()
    keeper.kind = "guardian"
    keeper.trial = 0
    keeper.title = "Người Gác Cửa Xả"
    keeper.max_hp = 24
    keeper.position = sky.point(Vector2(6120,456-keeper.SIZES.guardian.y*0.5))
    keeper.arena = Vector2(sky.origin+5700,sky.origin+6470)
    sky.root.add_child(keeper)
    game.enemies.append(keeper)
    sky.boss = keeper
    sky.boss_dead = false
    keeper.awake = true

func reveal(at: Vector2) -> void:
    if not game.sea.ledger or game.sea.mirror_lit or to_local(at).distance_to(MIRROR)>115: return
    game.sea.mirror_lit = true
    sky._remove_body(mirror_gate)
    game.emit_impact(to_global(MIRROR),Color("#a5eddb"))
    game._persist()

func ring(at: Vector2) -> void:
    if game.sea.mirror_lit and to_local(at).distance_to(DRUM)<115 and not game.sea.drum_lit:
        game.sea.drum_lit = true
        if is_instance_valid(shutter): sky._remove_body(shutter)
        game.sound.play_cue("light")
        game.emit_impact(to_global(DRUM),Color("#efcd94"))
        game._persist()
        return
    if to_local(at).distance_to(CAGE)>115 or game.sea.rescued: return
    if not game.sea.braked:
        game._say("Dây căng quá. Hãm bánh tời trên gác trước.",2)
        return
    game.sea.rescued = true
    game.echoes.cores += 1
    game.emit_impact(to_global(CAGE),Color("#ffcd87"))
    game._say("Chốt bật ra. E · Nghe Linh kể",3)
    game._persist()
    queue_redraw()

func tick(dt: float) -> void:
    archer.visible = game.character != "Linh"
    var local_x: float = to_local(game.hero.position).x
    if game.sea.drum_lit and not game.sea.shade_down and local_x>7870:
        if not is_instance_valid(sky.boss):
            var shade = preload("res://scripts/trial_boss.gd").new()
            shade.kind = "mage"
            shade.trial = 2
            shade.title = "Bóng Giữ Đèn"
            shade.max_hp = 24
            shade.position = sky.point(Vector2(8310,456-shade.SIZES.mage.y*0.5))
            shade.arena = Vector2(sky.origin+7810,sky.origin+8550)
            sky.root.add_child(shade)
            game.enemies.append(shade)
            sky.boss = shade
            sky.boss_dead = false
        sky.boss.awake = true
    if game.sea.chain_cut and not game.sea.warden_down and local_x>5750:
        if not is_instance_valid(sky.boss): start_encounter()
        else: sky.boss.awake = true
    if is_instance_valid(sky.boss) and sky.boss.awake and not sky.boss_dead:
        game.hero.position.x = clampf(game.hero.position.x,sky.boss.arena.x+17,sky.boss.arena.y-17)
    if aiming and (game.hero.position.distance_to(to_global(CAGE))>70 or game.death_time>0):
        aiming = false
    if aiming: aim_clock += dt
    if flight >= 0:
        flight += 570*dt
        if flight >= RING.x-CAGE.x:
            flight = -1
            if absf(offset)<15:
                game.sea.chain_cut = true
                if is_instance_valid(gate): sky._remove_body(gate)
                game.emit_impact(to_global(RING),Color("#fbe197"))
                game._persist()
                game._say("E cạnh Linh để đổi người · T hoặc Kho → Nhật ký khi đang đi đường",4)
            else: game._say("Tên lướt qua vòng. E để ngắm lại.",2)
    queue_redraw()

func _draw() -> void:
    if not is_instance_valid(game): return
    if game.sea.chain_cut:
        var deck:=CABIN+Vector2(0,24)
        if game.wicks.wake_open:
            draw_colored_polygon(PackedVector2Array([deck+Vector2(-85,-8),deck+Vector2(-50,18),deck+Vector2(46,18),deck+Vector2(82,-8)]),Color("#704c43"))
            draw_line(deck,MAST,Color("#c69e73"),5,true)
            draw_arc(MAST,11,0,TAU,22,Color("#fbe2a5"),3,true)
        else:
            for i in 4:
                var wave:=PackedVector2Array()
                for j in 21:
                    wave.append(REST+Vector2(-70+j*8,-8-5*i+sin(j*0.44+game.visual_clock*3+i)*5))
                draw_polyline(wave,Color("#82dfdd"),2,true)
            if to_local(game.hero.position).distance_to(REST)<105:
                draw_string(ThemeDB.fallback_font,REST+Vector2(-80,-84),"Giữ sóng · Bàn Tay Giữ Bờ",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("#ffdcab"))
        draw_line(BELL-Vector2(0,76),BELL,Color("#c8ae88"),2,true)
        draw_arc(BELL,15,0,TAU,24,Color("#a3d8bd") if game.sea.practice_bell else Color("#ffe4a4"),3,true)
        if game.sea.practice_bell:
            draw_line(SPAR+Vector2(0,9),QUIVER+Vector2(0,24),Color("#be966c"),3,true)
            draw_rect(Rect2(QUIVER-Vector2(7,1),Vector2(14,24)),Color("#aa7155"))
            for i in range(3): draw_line(QUIVER+Vector2(i*4-5,5),QUIVER+Vector2(i*6-7,-13),Color("#f5ddab"),2,true)
    if game.sea.rescued and not game.sea.chain_cut:
        draw_arc(RING,15,0,TAU,32,Color("#ffd684"),3,true)
        if aiming:
            var target := RING+Vector2(0,cos(aim_clock*2.8)*52)
            draw_dashed_line(CAGE+Vector2(0,-14),target,Color("#eef9fda0"),1.4,6)
            draw_circle(target,4,Color.WHITE)
        if flight>=0:
            var tip := CAGE+Vector2(flight,-14+offset*flight/(RING.x-CAGE.x))
            draw_line(tip-Vector2(24,0),tip,Color("#ffe4b3"),2,true)
    var lantern := BEACON-Vector2(0,45 if game.sea.dawn else 110)
    draw_line(BEACON-Vector2(0,165),lantern,Color("#ccb792"),3,true)
    draw_arc(lantern,20,0,TAU,32,Color("#d9b379"),3,true)
    if game.sea.dawn:
        draw_circle(lantern,13,Color("#ffe2a5"))
        draw_colored_polygon(PackedVector2Array([lantern,lantern+Vector2(380,-7),lantern+Vector2(380,40)]),Color("#ffe69950"))
    var lens := MIRROR-Vector2(0,24)
    draw_arc(lens,24,0,TAU,32,Color("#bce3dd"),3,true)
    if game.sea.mirror_lit:
        draw_colored_polygon(PackedVector2Array([lens,DRUM-Vector2(0,36),DRUM-Vector2(0,20)]),Color("#f6e7b14a"))
    draw_arc(DRUM-Vector2(0,28),27,0,TAU,32,Color("#c99969"),4,true)
    draw_arc(WINCH,19,0,TAU,26,Color("#e7bf80"),4,true)
    draw_line(WINCH,CAGE+Vector2(0,-62),Color("#bd624d"),3,true)
    if not game.sea.rescued:
        for x in range(-26,27,9):
            draw_line(CAGE+Vector2(x,-55),CAGE+Vector2(x,23),Color("#a1b6b7"),3,true)
    draw_arc(Vector2(4720,242),14,0,TAU,28,Color("#ffe9aa"),2,true)
