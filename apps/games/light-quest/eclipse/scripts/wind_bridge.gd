extends Node2D
## Bell-driven travelling span. A real moving body carries the player over a catch net.
const HULL := preload("res://assets/eclipse/lantern-ferry.webp")
const LENGTH := 1070.0
const WEST := 206.0
const EAST := 807.0
const DECK_Y := 413.0
const LEDGER := Vector2(961,413)
const WEST_DOCK := Vector2(126,432)
const EAST_DOCK := Vector2(897,411)
var sky: Node2D
var state: Dictionary
var deck: AnimatableBody2D
var deck_art: Node2D
var sail_x := WEST
var eastbound := false
var boarded_west := false

func build(campaign: Node2D) -> void:
    sky = campaign
    state = sky.progress[0]
    position = sky.point(Vector2(sky.WIDTH,0))
    z_index = -1
    sky._platform(Rect2(sky.WIDTH,456,170,75),false)
    sky._platform(Rect2(sky.WIDTH+854,437,216,74),false)
    var net := sky._platform(Rect2(sky.WIDTH+144,557,740,18)) as PhysicsBody2D
    net.get_meta("art").hide()
    sky._platform(Rect2(sky.WIDTH+158,502,69,16))
    sky._platform(Rect2(sky.WIDTH+800,493,76,16))
    sky._detail(5,Vector2(sky.WIDTH+101,456),Vector2(48,75))
    sky._detail(9,Vector2(sky.WIDTH+LEDGER.x,437),Vector2(50,31))
    deck = AnimatableBody2D.new()
    deck.sync_to_physics = false
    deck.collision_layer = sky.game.Combat.WORLD
    deck.position = position + Vector2(sail_x,DECK_Y+8)
    var col: CollisionShape2D = sky.game.Combat.rectangle(Vector2(150,16))
    col.one_way_collision = true
    deck.add_child(col)
    sky.root.add_child(deck)
    deck_art = sky.game.scenery.surface(Rect2(position+Vector2(sail_x-75,DECK_Y),Vector2(150,16)),sky.root)
    deck_art.collider = deck
    deck_art.hide()
    queue_redraw()

func _aboard(at: Vector2) -> bool:
    return sky.game.hero.is_on_floor() and absf(at.x-sail_x) < 83 and absf(at.y+24-DECK_Y) < 4

func ring(at: Vector2) -> void:
    var local := at-position
    var from_west := local.distance_to(WEST_DOCK) <= 88
    var from_east := local.distance_to(EAST_DOCK) <= 87
    if not _aboard(local) and not from_west and not from_east: return
    if _aboard(local): eastbound = not eastbound
    else: eastbound = from_east
    sky.game.emit_impact(position+Vector2(sail_x,DECK_Y-35),Color("#efd292"))
    sky.game._say("Gió xuôi · về phía sổ tiêu luồng" if eastbound else "Gió ngược · cầu về trạm",2)
    queue_redraw()

func tick(delta: float) -> void:
    var local: Vector2 = sky.game.hero.position-position
    if local.x < -120 and is_equal_approx(sail_x,WEST if not eastbound else EAST): return
    var passenger := _aboard(local)
    if passenger and sail_x < WEST+75: boarded_west = true
    if not passenger and absf(local.x-sail_x) > 96: boarded_west = false
    sail_x = move_toward(sail_x,EAST if eastbound else WEST,124*delta)
    deck.position.x = position.x+sail_x
    deck_art.position.x = deck.position.x-75
    if passenger and boarded_west and eastbound and sail_x > EAST-34 and not state.wind_trip:
        state.wind_trip = true
        sky.game._persist()
        sky.game._say("Cầu đã ghé bờ · Có một trang sổ cạnh trụ gió",2.5)
    queue_redraw()

func interact(at: Vector2) -> bool:
    if (at-position).distance_to(LEDGER) >= 52: return false
    if not state.wind_trip:
        sky.game._say("Trang sổ bị cuốn chặt. Đưa cầu từ trạm sang để căng dây mở sổ.",3)
        return true
    if not state.wind_book:
        state.wind_book = true
        sky.game.echoes.cores += 1
        sky.game._persist()
        sky.game.sound.play_cue("light")
    sky.game.dialogue_label.text = "Sổ tiêu luồng · Có ba dấu đèn nhưng bốn lượt ghe. Lượt cuối ghi bằng nét tay trẻ con: “Cha chở thêm người. Con giữ chỗ trên bờ.” Mép giấy thủng một lỗ tròn đúng cỡ vòng đồng ở Bờ Đá.\nE · Khép sổ"
    sky.game._show_dialogue(true)
    return true

func caption(at: Vector2) -> String:
    var local := at-position
    if local.distance_to(LEDGER) < 72: return "E · Sổ tiêu luồng"
    if _aboard(local): return "5 · Đảo gió" if eastbound else "5 · Gọi gió xuôi"
    if local.distance_to(WEST_DOCK) < 90 or local.distance_to(EAST_DOCK) < 90: return "5 · Gọi cầu về bờ"
    return ""

func _draw() -> void:
    if not is_instance_valid(sky): return
    var copper := Color("#d6b27a")
    var shadow := Color("#3e4557")
    var mint := Color("#b8dfcb")
    draw_line(Vector2(105,301),Vector2(918,298),shadow,4,true)
    draw_line(Vector2(105,300),Vector2(918,297),copper,1.2,true)
    for pier in [105,918]:
        draw_line(Vector2(pier,431),Vector2(pier,283),shadow,7,true)
        draw_arc(Vector2(pier,296),9,0,TAU,20,copper,3,true)
    draw_line(Vector2(144,557),Vector2(884,557),copper,2,true)
    for x in range(152,862,34):
        draw_line(Vector2(x,558),Vector2(x+25,567),copper.darkened(0.3),1.5,true)
        draw_line(Vector2(x+25,567),Vector2(x+34,558),copper.darkened(0.3),1.5,true)
        draw_line(Vector2(x,571),Vector2(x+17,580),copper.darkened(0.45),1.3,true)
        draw_line(Vector2(x+17,580),Vector2(x+34,571),copper.darkened(0.45),1.3,true)
        draw_line(Vector2(x,557),Vector2(x+17,580),copper.darkened(0.35),1.3,true)
    var mast := Vector2(sail_x,DECK_Y)
    draw_texture_rect(HULL,Rect2(mast-Vector2(88,40),Vector2(181,61)),false)
    draw_line(mast,mast-Vector2(0,109),shadow,5,true)
    draw_arc(mast-Vector2(0,111),7,0,TAU,20,copper,3,true)
    var side := 1 if eastbound else -1
    var sail := PackedVector2Array([mast-Vector2(0,99),mast+Vector2(side*48,-36),mast+Vector2(0,-24)])
    draw_colored_polygon(sail,Color("#81aeab"))
    draw_polyline(sail,copper,2,true)
    draw_line(sail[0].lerp(sail[2],0.29),sail[1].lerp(sail[2],0.5),mint,1.5,true)
    for line in range(3):
        var drift := fposmod(sky.elapsed*0.6+line/3.0,1.0)
        var glint := mast+Vector2(side*(16+54*drift),-69-6*line)
        draw_line(glint,glint+Vector2(side*16,-2),Color(mint,0.54*sin(PI*drift)),1.4,true)
    for x in [-62,62]:
        draw_line(mast+Vector2(x,0),mast-Vector2(0,63),copper,1.8,true)
    if state.wind_trip:
        draw_arc(LEDGER-Vector2(0,6),17,PI,TAU,24,mint,2,true)
