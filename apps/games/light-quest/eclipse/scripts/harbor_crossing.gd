extends Node2D
## The estuary beyond the lit lighthouse. All distances below are local to the coast.
const DAWN := preload("res://assets/eclipse/return-harbor.webp")
const FERRY := preload("res://assets/eclipse/lantern-ferry.webp")
const SHORE := 6260.0
const WEST := 5180.0
const EAST := 5840.0
const DECK := 350.0
const LANTERN := Vector2(4800, 496)
const TIN := Vector2(6100, 326)
var sky: Node2D
var boat: AnimatableBody2D
var destination := WEST
var lamp: Node2D
var time := 0.0

func build(campaign: Node2D) -> void:
    sky = campaign
    position = Vector2(sky.origin, 0)
    for ledge in [Rect2(4417, 154, 166, 28), Rect2(4580, 225, 155, 25),
            Rect2(4708, 292, 45, 26), Rect2(4880, DECK, 206, 30),
            Rect2(5935, DECK, 325, 40), Rect2(4418, 520, 1842, 72),
            Rect2(4520, 430, 138, 20), Rect2(4640, 352, 135, 22),
            Rect2(4865, 434, 148, 22), Rect2(5960, 436, 162, 22)]:
        sky._platform(ledge)
    sky._anchor(Vector2(4960, 237))
    sky._detail(5, Vector2(6125, DECK), Vector2(53, 83))
    sky._detail(7, Vector2(6200, DECK), Vector2(86, 121))
    sky.timeline._npc(TIN - Vector2(0, 7))
    lamp = Sprite2D.new()
    lamp.texture = preload("res://assets/eclipse/six-arts-emblems.webp")
    lamp.region_enabled = true
    lamp.region_rect = Rect2(0, 320, 320, 320)
    lamp.position = LANTERN - Vector2(0, 12)
    lamp.scale = Vector2(0.15, 0.15)
    add_child(lamp)
    boat = AnimatableBody2D.new()
    boat.sync_to_physics = false
    boat.collision_layer = sky.game.Combat.WORLD
    var deck_shape: CollisionShape2D = sky.game.Combat.rectangle(Vector2(213, 12))
    deck_shape.one_way_collision = true
    deck_shape.position.y = 6
    boat.add_child(deck_shape)
    destination = EAST if state().ferry_arrived else WEST
    boat.position = Vector2(destination, DECK)
    var painting := Sprite2D.new()
    painting.texture = FERRY
    painting.scale = Vector2.ONE * (246.0 / FERRY.get_width())
    painting.position.y = (0.5 - 0.66) * FERRY.get_height() * painting.scale.y
    boat.add_child(painting)
    add_child(boat)
    _refresh_lamp()

func state() -> Dictionary:
    return sky.progress[3]

func _refresh_lamp() -> void:
    lamp.visible = not state().harbor_lamp and not state().wick_seen
    lamp.modulate = Color("#b79afa90")

func reveal(at: Vector2) -> void:
    var reach := 260 if sky.game.echo_active() and sky.game.echoes.known("bat") else 170
    if to_local(at).distance_to(LANTERN) > reach or state().wick_seen: return
    state().wick_seen = true
    _refresh_lamp()
    sky.game.emit_impact(to_global(LANTERN), Color("#cfacf8"))
    sky.game._persist()

func tick(delta: float) -> void:
    time += delta
    var old := boat.position.x
    if old != destination:
        boat.position.x = move_toward(old, destination, 125 * delta)
        if boat.position.x == EAST and not state().ferry_arrived:
            state().ferry_arrived = true
            sky.game.checkpoint = to_global(TIN)
            sky.game.sound.play_cue("light")
            sky.game._persist()
    queue_redraw()

func interact(at: Vector2) -> bool:
    var p := to_local(at)
    if p.x < 4420: return false
    if p.distance_to(LANTERN) < 66 and state().wick_seen and not state().harbor_lamp:
        state().harbor_lamp = true
        _refresh_lamp()
        sky.game.emit_impact(to_global(LANTERN), Color("#ffd58c"))
        sky.game.sound.play_cue("light")
        sky.game._persist()
    elif p.distance_to(TIN) < 75:
        if state().ferry_arrived:
            state().homecoming = true
            sky.game._persist()
            sky.game.demo_room_select.select(0)
            sky.game._start(sky.game.character)
            sky.game.curtain.show_region("Ghe về Làng Trăng", "Đến gặp Thợ Lưu Giữ bên đèn làng")
        else: sky.game._say("Tín đang chờ ngọn đèn trên ghe.", 3)
    elif absf(p.y - (DECK-24)) < 45 and absf(p.x - boat.position.x) < 114:
        if not state().harbor_lamp: sky.game._say("Tìm đèn trong bãi bồi dưới cầu gỗ.", 3)
        elif boat.position.x == destination:
            destination = EAST if destination == WEST else WEST
            sky.game.sound.play_cue("light")
    elif absf(p.y - (DECK-24)) < 45 and (absf(p.x-5050) < 58 or absf(p.x-5980) < 58) and state().harbor_lamp:
        destination = WEST if p.x < WEST else EAST
    else: return false
    return true

func objective(at: Vector2) -> String:
    if not state().wick_seen: return "4 · Soi bãi bồi dưới cầu gỗ"
    if not state().harbor_lamp: return "E · Nhặt đèn của Tín"
    if not state().ferry_arrived: return "Đến boong ghe · E để sang bờ"
    return "E · Gặp Tín ở bến đông" if to_local(at).x > 5875 else "Theo ghe tới bến đông"

func _draw() -> void:
    if not is_instance_valid(boat): return
    if state().wick_seen and not state().harbor_lamp:
        var glow := LANTERN + Vector2(0, -3 + sin(time*2)*2)
        draw_circle(glow, 24, Color("#ffcc6233"), true, -1, true)
        draw_arc(glow-Vector2(0,11), 6, PI, TAU, 12, Color("#d8a56a"), 2, true)
        draw_colored_polygon(PackedVector2Array([glow+Vector2(-8,-10),glow+Vector2(8,-10),glow+Vector2(6,11),glow+Vector2(-6,11)]), Color("#ffc15c"))
        draw_line(glow-Vector2(0,8),glow+Vector2(0,9),Color("#fff2bb"),3,true)
    if state().harbor_lamp:
        var light := boat.position + Vector2(-73, -22)
        draw_circle(light, 16 + sin(time*2)*2, Color("#ffcc741b"), true, -1, true)
        draw_circle(light, 4, Color("#ffe19a"), true, -1, true)
    for i in range(3):
        var at := boat.position + Vector2(-104 - i*14, 25+i*3)
        draw_line(at, at + Vector2(37 + sin(time*2+i)*8, 0), Color("#96dfd884"), 1.4, true)
