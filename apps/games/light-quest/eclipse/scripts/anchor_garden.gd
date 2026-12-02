extends Node2D
## Local x grows east from the mirrored tower. The atlas uses the tower's west-positive convention.
const NURSERY := preload("res://assets/eclipse/sail-nursery.webp")
const LENGTH := 1100
const RINGS := [Vector2(224,266), Vector2(522,78)]
const DOCK := Vector2(90,432)
const WINCH := Vector2(1017,432)
const SPOOL := Vector2(887,432)
const NAMES := ["Sân Tập Dây Neo", "Hiên Gió Nghiêng", "Nhà Ươm Buồm"]
var sky: Node2D
var state: Dictionary
var gate: StaticBody2D
var wind_clock := 0.0

func build(campaign: Node2D) -> void:
    sky = campaign
    state = sky.progress[1]
    position = sky.point(Vector2.ZERO)
    z_index = -1
    sky._platform(Rect2(-LENGTH,456,LENGTH,86),false)
    sky._platform(Rect2(-315,349,165,19))
    sky._platform(Rect2(-594,166,134,20))
    sky._platform(Rect2(-780,223,103,16))
    for ring: Vector2 in RINGS: sky._anchor(Vector2(-ring.x,ring.y))
    if state.grove_rings < 2: gate = sky._wall(Rect2(-757,-1990,14,2446))
    sky._detail(8, Vector2(-92,456), Vector2(93,36))
    sky._detail(8, Vector2(-864,456), Vector2(130,52))
    sky._detail(9, Vector2(-SPOOL.x,456), Vector2(47,31))

func owns(anchor: Vector2) -> bool:
    return anchor - position in RINGS

func arrive(anchor: Vector2) -> void:
    var next: int = state.grove_rings
    if next == 0 and anchor == position + RINGS[1]:
        sky.game._say("Dây còn chùng · Căng vòng ở sân tập trước",2.2)
        return
    if next == 2 or anchor != position + RINGS[next]: return
    state.grove_rings = next + 1
    sky.game.emit_impact(anchor, Color("#f4d8a0"))
    if next == 1:
        sky._remove_body(gate)
        sky.game._say("Hai dây đã căng · Nhà Ươm Buồm vừa mở",3)
    else:
        sky.game._say("Dây đầu đã căng · Qua mái nghiêng tìm vòng thứ hai",3)
    sky.game._persist()
    queue_redraw()

func room(local_x: float) -> int:
    return 0 if local_x < 380 else (1 if local_x < 750 else 2)

func tick(delta: float) -> void:
    var at: Vector2 = sky.game.hero.position - position
    if at.x < -120: return
    wind_clock += delta
    if at.x > 375 and at.x < 710 and at.y > 14 and at.y < 306 and not sky.game.hero.is_on_floor() and sky.game.arts.grapple_time <= 0:
        sky.game.hero.move_and_collide(Vector2(sin(wind_clock*2.2)*66*delta,0))
    queue_redraw()

func interact(at: Vector2) -> bool:
    var local := at - position
    if state.grove_sail and (local.distance_to(DOCK) < 45 or local.distance_to(WINCH) < 45):
        sky.game.hero.position = position + (WINCH if local.distance_to(DOCK) < 45 else DOCK)
        sky.game.hero.velocity = Vector2.ZERO
        sky.game._snap_view()
        sky.game.atlas.survey()
        sky.game.sound.play_cue("light")
        return true
    if state.grove_rings != 2 or local.distance_to(SPOOL) >= 54: return false
    if not state.grove_sail:
        state.grove_sail = true
        sky.game.echoes.cores += 1
        sky.game._persist()
        sky.game.sound.play_cue("victory")
    sky.game.dialogue_label.text = "Lá buồm ươm · Mép vải có hai hàng khuy. Một hàng vừa tầm tay người lớn, hàng kia nhỏ bằng tay Tín. Cha đã may chỗ cho con tập lái từ trước chuyến cuối.\nDây tời bên phải đã nối lại với sân tập.  E · Gấp buồm"
    sky.game._show_dialogue(true)
    queue_redraw()
    return true

func caption(at: Vector2) -> String:
    var local := at - position
    if state.grove_sail and (local.distance_to(DOCK) < 62 or local.distance_to(WINCH) < 62): return "E · Đi dây tời"
    if local.distance_to(SPOOL) < 73: return "E · Lá buồm có hai hàng khuy"
    if local.x < 330 and state.grove_rings == 0: return "3 · Móc vòng trên bệ hứng"
    if local.x < 754 and state.grove_rings < 2: return "3 · Căng dây ở hiên trên"
    return ""

func _draw() -> void:
    if not is_instance_valid(sky): return
    var ink := Color("#42485a")
    var reed := Color("#d3b187")
    var cyan := Color("#c6edcf")
    var cable := Color("#e8cb93")
    for i in RINGS.size():
        var ring: Vector2 = RINGS[i]
        var foot := Vector2(ring.x+28,349 if i == 0 else 166)
        draw_polyline(PackedVector2Array([foot, ring+Vector2(30,-21), ring-Vector2(9,21)]),ink,8,true)
        draw_line(ring+Vector2(30,-21), ring-Vector2(9,21),reed,3,true)
        draw_line(ring-Vector2(0,21),ring-Vector2(0,13),cable,2,true)
        if state.grove_rings > i:
            draw_line(ring,Vector2(748,246+9*i),Color(cable,0.63),1.4,true)
            draw_circle(ring+Vector2(0,-17),3,cyan)
    for x in [375,462,549,636]:
        var bob := sin(wind_clock*2.2)
        var mast := Vector2(x,196+(x%31))
        draw_line(mast,mast+Vector2(0,36),ink,2,true)
        var tip := mast + Vector2(6+19*bob,17)
        if absf(tip.x - mast.x) > 1.0:
            draw_colored_polygon(PackedVector2Array([mast,mast+Vector2(0,15),tip]),Color("#b9a5d4"))
    draw_texture_rect(NURSERY,Rect2(765,250,317,209),false)
    var sail := PackedVector2Array([Vector2(872,310),Vector2(822,395),Vector2(957,386)]) if state.grove_sail else PackedVector2Array([Vector2(872,312),Vector2(861,382),Vector2(878,385)])
    draw_colored_polygon(sail,Color("#83c9b6") if state.grove_sail else Color("#7e829c"))
    draw_polyline(sail,cable,2,true)
    if state.grove_sail:
        draw_line(sail[0],sail[2],Color("#f2dfad"),1.8,true)
        draw_dashed_line(sail[0].lerp(sail[1],0.13),sail[1].lerp(sail[2],0.56),Color("#59968e"),1.6,4,true)
        for row in range(2):
            for stitch in range(4):
                draw_circle(Vector2(858+stitch*8,371+row*8),1.6,ink,true,-1,true)
    if state.grove_rings < 2:
        for y in range(90,455,32):
            draw_line(Vector2(745,y),Vector2(756,y+24),reed,4,true)
        draw_line(Vector2(750,20),Vector2(750,456),ink,3,true)
    for mount: Vector2 in [DOCK,WINCH]:
        var hub := mount - Vector2(0,14)
        draw_line(mount + Vector2(0,22),hub,ink,6,true)
        draw_arc(hub,11,0,TAU,24,cable if state.grove_sail else Color("#84776c"),3,true)
        if state.grove_sail: draw_line(hub,hub+Vector2(9,-7),cyan,2,true)
