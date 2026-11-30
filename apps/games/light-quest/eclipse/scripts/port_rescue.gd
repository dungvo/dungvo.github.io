extends Node2D
const BACK := preload("res://assets/eclipse/sluice-port.webp")
const START := Vector2(4080,432)
const WINCH := Vector2(4770,272)
const CAGE := Vector2(5010,432)
const RING := Vector2(5200,418)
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

func interact(at: Vector2) -> void:
    var s = game.sea
    if at.distance_to(START)<50:
        s.swap_bank(game,false)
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
    elif at.distance_to(CAGE)<65:
        game.dialogue_label.text = ("Linh · Em tôi còn giữ đầu dây sao? Cha hạ đèn xuống dưới cầu để ghe nhìn được bóng đèn trên nước." if s.rescued else "Linh · Đừng kéo dây! Hãm tời trên gác rồi rung chốt đồng cạnh tôi.")+"\nE · Tiếp tục"
        game._show_dialogue(true)

func ring(at: Vector2) -> void:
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
                game._say("Xích đã đứt. Cửa xả mở ra.",2)
            else: game._say("Tên lướt qua vòng. E để ngắm lại.",2)
    queue_redraw()

func _draw() -> void:
    if not is_instance_valid(game): return
    if game.sea.rescued and not game.sea.chain_cut:
        draw_arc(RING,15,0,TAU,32,Color("#ffd684"),3,true)
        if aiming:
            var target := RING+Vector2(0,cos(aim_clock*2.8)*52)
            draw_dashed_line(CAGE+Vector2(0,-14),target,Color("#eef9fda0"),1.4,6)
            draw_circle(target,4,Color.WHITE)
        if flight>=0:
            var tip := CAGE+Vector2(flight,-14+offset*flight/(RING.x-CAGE.x))
            draw_line(tip-Vector2(24,0),tip,Color("#ffe4b3"),2,true)
    draw_arc(WINCH,19,0,TAU,26,Color("#e7bf80"),4,true)
    draw_line(WINCH,CAGE+Vector2(0,-62),Color("#bd624d"),3,true)
    if not game.sea.rescued:
        for x in range(-26,27,9):
            draw_line(CAGE+Vector2(x,-55),CAGE+Vector2(x,23),Color("#a1b6b7"),3,true)
    draw_arc(Vector2(4720,242),14,0,TAU,28,Color("#ffe9aa"),2,true)
