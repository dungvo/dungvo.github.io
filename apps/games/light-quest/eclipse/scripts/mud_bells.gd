extends Node2D
## The village's drowned bell room and the receiving post on the forest bank.
const WALL := preload("res://assets/eclipse/cistern-waterworks.webp")
const MOUTH := Vector2(60,432)
const OUTLET := Vector2(1205,432)
const LADDER := Vector2(184,878)
const LOW := Vector2(343,878)
const HIGH := Vector2(482,808)
const SHELF := Vector2(725,665)
const FOREST_POST := Vector2(218,432)
const BRASS := Color("#f2c37c")
const TEAL := Color("#84e5dd")
var routes: Node2D
var inside := false
var low_rang := false
var ringing := Vector2.ZERO
var ripple := 0.0

func setup(owner_routes: Node2D) -> void:
    routes = owner_routes
    position.x = routes.base_x
    z_index = -2
    if routes.chapter == 0:
        routes._platform(Vector2(128,902), Vector2(692,26))
        routes._platform(Vector2(436,832), Vector2(98,19))
        if routes.game.echoes.bells_open: _raise_steps()

func _raise_steps() -> void:
    routes._platform(Vector2(553,760), Vector2(102,18))
    routes._platform(Vector2(674,689), Vector2(113,20))

func tick(delta: float) -> String:
    if ripple > 0:
        ripple = maxf(0.0, ripple - delta)
        queue_redraw()
    var game: Node2D = routes.game
    var p := to_local(game.hero.position)
    if routes.chapter == 1:
        if p.distance_to(FOREST_POST) < 47:
            return "E · Dấu thoi trên cọc bờ rừng"
        return ""
    if not inside:
        if p.distance_to(MOUTH) < 36: return "E · Xuống Buồng Chuông Bùn"
        if game.echoes.shuttle_found and p.distance_to(OUTLET) < 45: return "E · Theo dây thoi xuống buồng chuông"
        return ""
    game.hero.position.x = clampf(game.hero.position.x, 148, 798)
    if game.hero.position.y < 606:
        game.hero.position.y = 606
        game.hero.velocity.y = maxf(0, game.hero.velocity.y)
    if p.distance_to(LADDER) < 45: return "E · Trở lên ngõ làng"
    if p.distance_to(SHELF) < 42 and game.echoes.bells_open:
        return "E · Theo dây lên phía trụ" if game.echoes.shuttle_found else "E · Nhặt con thoi dưới võng"
    if p.distance_to(LOW) < 42: return "E · Gõ chuông vạch thấp"
    if p.distance_to(HIGH) < 42: return "E · Gõ chuông vạch cao"
    return "Dây đã căng · Leo lên chiếc võng" if game.echoes.bells_open else "Nước dâng từ vạch thấp đến vạch cao."

func interact(world: Vector2) -> bool:
    var game: Node2D = routes.game
    var ledger: RefCounted = game.echoes
    var p := to_local(world)
    if routes.chapter == 1:
        if p.distance_to(FOREST_POST) >= 43: return false
        var words := "Một lỗ mòn hình con thoi. Sợi chỉ chạy ngược về nắp đồng ở đầu Làng Trăng."
        if ledger.thread_tied:
            words = "Lá cờ giật hai lần. Ông Miên đặt kim xuống, xách sào ra đón ghe."
        elif ledger.shuttle_found:
            ledger.thread_tied = true
            game.sound.play_cue("light")
            game._persist()
            queue_redraw()
            words = "Con thoi vừa khít. Từ bên kia rừng có người kéo thử. Một lá cờ mở trên dây. Giờ người điếc cũng biết khi nào ghe tới."
        _tell(words)
        return true
    if not inside:
        if p.distance_to(MOUTH) < 36: _travel(true, LADDER)
        elif ledger.shuttle_found and p.distance_to(OUTLET) < 42: _travel(true, SHELF)
        else: return false
    elif p.distance_to(LADDER) < 43:
        _travel(false, MOUTH)
    elif p.distance_to(SHELF) < 42 and ledger.bells_open:
        if ledger.shuttle_found:
            _travel(false, OUTLET)
        else:
            ledger.shuttle_found = true
            game._persist()
            game.sound.play_cue("light")
            queue_redraw()
            _tell("Trong võng chỉ có con thoi bé bằng ngón tay. Bên sườn khắc hình cọc chẻ đôi ở bìa Rừng Vọng. Kéo dây ở đây để trở lên gần trụ làng.")
    elif p.distance_to(LOW) < 42 or p.distance_to(HIGH) < 42:
        var first := p.distance_to(LOW) < 42
        ringing = LOW if first else HIGH
        ripple = 0.8
        game.sound.play_cue("light", 0.67 if first else 1.32)
        if not ledger.bells_open:
            if first:
                low_rang = true
                game._say("Dây dưới căng lên. Một giọt nước rung trên chuông cao.", 3)
            elif low_rang:
                ledger.bells_open = true
                _raise_steps()
                game._persist()
                game._say("Đối trọng nhấc hai bậc gỗ. Trên kia có một chiếc võng.", 4)
            else:
                game._say("Tiếng cao rơi tõm. Trên đồng có hai vạch nước, từ thấp đến cao.", 3)
        queue_redraw()
    else: return false
    return true

func _tell(words: String) -> void:
    routes.game.dialogue_label.text = words + "\nE · Cất lời nhắn"
    routes.game._show_dialogue(true)

func reset_room() -> void:
    inside = false
    low_rang = false
    ripple = 0.0
    routes.game.cam.limit_top = -250
    routes.game.cam.limit_bottom = 600
    routes.game.cam.position.y = -142
    queue_redraw()

func _travel(below: bool, to: Vector2) -> void:
    reset_room()
    var game: Node2D = routes.game
    inside = below
    if below:
        game.cam.limit_top = 545
        game.cam.limit_bottom = 1110
        game.cam.position.y = -38
    game.hero.position = to_global(to)
    game.hero.velocity = Vector2.ZERO
    game._snap_view()
    game.atlas.survey()
    game.sound.play_cue("dash", 0.66)
    game._say("Buồng Chuông Bùn · Nước từng dâng qua hai vạch đồng." if below else "Gió làng lùa qua nắp đồng.", 3)
    queue_redraw()

func _draw() -> void:
    if not is_instance_valid(routes): return
    var ledger: RefCounted = routes.game.echoes
    if routes.chapter == 1:
        _post(FOREST_POST, ledger.thread_tied)
        return
    _post(MOUTH, ledger.thread_tied)
    draw_set_transform(MOUTH + Vector2(8,21), 0, Vector2(1,0.3))
    draw_circle(Vector2.ZERO, 23, Color("#514235"))
    draw_arc(Vector2.ZERO, 23, 0, TAU, 28, BRASS, 3, true)
    draw_set_transform(Vector2.ZERO)
    if ledger.shuttle_found: _post(OUTLET, ledger.thread_tied)
    if not inside: return
    draw_texture_rect(WALL, Rect2(-160,528,1590,620), false, Color("#9eacb9"))
    draw_rect(Rect2(-160,902,1590,240), Color("#162936bf"))
    for y in range(692,893,14):
        draw_line(Vector2(174,y), Vector2(193,y), BRASS, 3)
    for x in [174,193]: draw_line(Vector2(x,690),Vector2(x,900),Color("#765b41"),4)
    for bell: Vector2 in [LOW,HIGH]:
        var color := TEAL if ledger.bells_open or (bell == LOW and low_rang) else BRASS
        draw_line(bell+Vector2(0,-67), bell+Vector2(0,-28), color, 2)
        draw_colored_polygon(PackedVector2Array([bell+Vector2(-17,1),bell+Vector2(-11,-23),bell+Vector2(0,-30),bell+Vector2(11,-23),bell+Vector2(17,1)]), Color("#654e3a"))
        draw_arc(bell+Vector2(0,1),17,PI,TAU,20,color,2,true)
        draw_line(bell+Vector2(-16,1),bell+Vector2(16,1),color,3,true)
        draw_circle(bell+Vector2(0,5),3,color)
        for mark in (1 if bell == LOW else 2):
            draw_line(bell+Vector2(-8,-9-mark*5),bell+Vector2(8,-9-mark*5),color,2)
    # Two tide scars on the wall mirror the notches on the bells.
    for scar in [LOW, HIGH]:
        draw_line(scar+Vector2(-75,10),scar+Vector2(-23,10), Color("#b7d4cfa6"), 2, true)
        draw_line(scar+Vector2(21,10),scar+Vector2(52,10), Color("#b7d4cf80"), 1.5, true)
    var pulley := SHELF + Vector2(-76,-31)
    var weight := pulley + Vector2(0,104 if ledger.bells_open else 47)
    draw_line(pulley,weight,BRASS,2,true)
    draw_circle(pulley,10,Color("#645443"))
    draw_arc(pulley,10,0,TAU,20,BRASS,2,true)
    draw_colored_polygon(PackedVector2Array([weight+Vector2(-6,0),weight+Vector2(6,0),weight+Vector2(11,18),weight+Vector2(-11,18)]),Color("#ae8967"))
    var cord := Color("#f1cd8e") if ledger.bells_open else Color("#8f8473")
    draw_polyline(PackedVector2Array([LOW+Vector2(0,-67),HIGH+Vector2(0,-67),pulley,SHELF+Vector2(-38,-44)]),cord,2,true)
    draw_polyline(PackedVector2Array([SHELF+Vector2(-40,-43),SHELF+Vector2(-17,-9),SHELF+Vector2(6,-4),SHELF+Vector2(25,-17),SHELF+Vector2(42,-43)]),TEAL,4,true)
    if not ledger.shuttle_found: draw_colored_polygon(PackedVector2Array([SHELF+Vector2(-15,-16),SHELF+Vector2(1,-22),SHELF+Vector2(16,-17),SHELF+Vector2(-1,-11)]),BRASS)
    if ripple > 0:
        draw_arc(ringing, 13 + 65 * (1-ripple/0.8), PI*1.04, TAU*0.98, 40, Color(TEAL,ripple),2,true)

func _post(at: Vector2, flag: bool) -> void:
    draw_line(at+Vector2(0,23),at+Vector2(0,-34),Color("#785743"),6)
    draw_line(at+Vector2(0,-17),at+Vector2(11,-32),BRASS,3,true)
    draw_arc(at+Vector2(0,-9),9,0,TAU,18,TEAL,2,true)
    if flag:
        draw_colored_polygon(PackedVector2Array([at+Vector2(0,-36),at+Vector2(29,-29),at+Vector2(0,-18)]),TEAL)
