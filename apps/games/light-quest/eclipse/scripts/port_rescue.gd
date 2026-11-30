extends Node2D
const BACK := preload("res://assets/eclipse/sluice-port.webp")
const START := Vector2(4080,432)
const WINCH := Vector2(4770,272)
const CAGE := Vector2(5010,432)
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

func interact(at: Vector2) -> void:
    var s = game.sea
    if at.distance_to(START)<50:
        s.swap_bank(game,false)
    elif at.distance_to(WINCH)<56:
        s.braked = true
        game._persist()
        game.sound.play_cue("phase")
        game._say("Dây chùng xuống. Rung Chuông Vọng cạnh lồng chắn rác.",4)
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

func _draw() -> void:
    if not is_instance_valid(game): return
    draw_arc(WINCH,19,0,TAU,26,Color("#e7bf80"),4,true)
    draw_line(WINCH,CAGE+Vector2(0,-62),Color("#bd624d"),3,true)
    if not game.sea.rescued:
        for x in range(-26,27,9):
            draw_line(CAGE+Vector2(x,-55),CAGE+Vector2(x,23),Color("#a1b6b7"),3,true)
    draw_arc(Vector2(4720,242),14,0,TAU,28,Color("#ffe9aa"),2,true)
