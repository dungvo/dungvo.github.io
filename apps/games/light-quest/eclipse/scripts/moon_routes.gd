extends Node2D
## Optional routes are built from original art and real Godot collision bodies.
const Relic := preload("res://scripts/trial_relic.gd")
const TITLES := ["Mái Tháp Chuông", "Lối Tán Rừng", "Hành Lang Tinh Tú"]
const WATCH_LAMP := Vector2(503, 403)
const WATCH_LOG := Vector2(623, 143)
const WELL_MOUTH := Vector2(581, 456)
const WELL_CHART := Vector2(560, 580)
const WELL_EXIT := Vector2(635, 580)
const WELL_OUTLET := Vector2(953, 432)
var survey: Node2D
var well_hatch: StaticBody2D
var well_cover: Node2D
var well_art: Node2D
var bell_walk: Node2D
var mud_bells: Node2D
var watch: Node2D
var director: Node2D
var game: Node2D
var root: Node2D
var air_step_unlocked := false
const SHUTTER := Vector2(628,291)
const LETTER := Vector2(327,51)
var loft_art: Node2D
var roots_awake := false
const ROOT_BED := Vector2(1010, 432)
var claimed := [false, false, false]
var opened := [false, false, false]
var chapter := 0
var base_x := 0.0
var shrine: Node2D
var cache: Node2D
var seal: Node2D
var seal_body: StaticBody2D
var bridge_bodies: Array[StaticBody2D] = []
var bridge_art: Array[Node2D] = []
var ferry: AnimatableBody2D
var ferry_art: Node2D
var shrine_art: Node2D
var cache_art: Node2D
var elapsed := 0.0
var pulse := 0.0
var hint: Label

func _ready() -> void:
    director = get_parent()
    game = director.game
    var layer := CanvasLayer.new()
    add_child(layer)
    hint = game._hud_label(layer, Vector2(270, 165), Vector2(420, 42), 14)
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    hint.add_theme_color_override("font_color", Color("#c1eddf"))

func build(index: int) -> void:
    if is_instance_valid(root):
        for body in root.get_children():
            if body is PhysicsBody2D: body.collision_layer = 0
        root.queue_free()
    root = Node2D.new()
    add_child(root)
    chapter = index
    base_x = index * 1920.0
    elapsed = 0
    pulse = 0
    bridge_bodies.clear()
    bridge_art.clear()
    ferry = null
    ferry_art = null
    # The shrine is reachable with ordinary jumps via the existing lower ledges.
    _platform(Vector2(740, 315), Vector2(125, 22))
    shrine = _marker("shrine", Vector2(786, 315), "E · Đền Bước Gió", Color("#a8efda"))
    shrine.used = air_step_unlocked
    shrine_art = _detail(5, Vector2(786, 315), Vector2(40, 64))
    shrine_art.modulate = Color("#9fc8ba") if air_step_unlocked else Color.WHITE
    seal = null
    seal_body = null
    match index:
        0:
            _platform(Vector2(945, 170), Vector2(155, 22))
            _platform(Vector2(1150, 158), Vector2(105, 22))
        1:
            # A travelling moss platform is a Godot AnimatableBody2D, with real rider motion.
            ferry = AnimatableBody2D.new()
            ferry.sync_to_physics = false
            ferry.position = Vector2(base_x + 982, 205)
            ferry.collision_layer = game.Combat.WORLD
            ferry.add_child(game.Combat.rectangle(Vector2(125, 20)))
            ferry.get_child(0).one_way_collision = true
            root.add_child(ferry)
            ferry_art = _art_platform(Rect2(ferry.position - Vector2(62.5, 10), Vector2(125, 20)))
            ferry_art.collider = ferry
            _platform(Vector2(1135, 165), Vector2(120, 22))
        2:
            bridge_bodies.append(_platform(Vector2(940, 180), Vector2(140, 22), true))
            bridge_bodies.append(_platform(Vector2(1130, 150), Vector2(125, 22), true))
    var height: float = [158.0, 165.0, 150.0][index]
    cache = _marker("cache", Vector2(1210, height), "E · Di vật đường mới", Color("#ffd695"))
    cache.used = claimed[index]
    cache_art = _detail(9, Vector2(1210, height), Vector2(44, 27))
    cache_art.modulate = Color("#687486") if claimed[index] else Color.WHITE
    var seal_pos := Vector2(1084, 160) if index != 2 else Vector2(842, 290)
    if not opened[index]:
        seal = _marker("seal", seal_pos, "Q · Phá ấn cộng hưởng", Color("#cda4ff"))
        if index != 2:
            seal_body = StaticBody2D.new()
            seal_body.position = Vector2(base_x + 1104, 148)
            seal_body.collision_layer = game.Combat.WORLD
            seal_body.add_child(game.Combat.rectangle(Vector2(12, 150)))
            root.add_child(seal_body)
    loft_art = null
    if index == 0 and game.echo_active():
        loft_art = preload("res://scripts/letter_loft.gd").new()
        loft_art.ledger = game.echoes
        root.add_child(loft_art)
        if game.echoes.loft_open: _build_loft()
    well_hatch = null
    well_art = null
    survey = null
    if index == 2:
        _build_well()
        if game.echo_active():
            survey = preload("res://scripts/tide_survey.gd").new()
            root.add_child(survey)
            survey.build_cave(self)
    watch = null
    if index == 1 and game.echo_active():
        watch = preload("res://scripts/forest_watch.gd").new()
        watch.position.x = base_x
        watch.routes = self
        watch.ledger = game.echoes
        root.add_child(watch)
        if game.echoes.watch_open: _build_watch()
    mud_bells = null
    if index < 2 and game.echo_active():
        mud_bells = preload("res://scripts/mud_bells.gd").new()
        root.add_child(mud_bells)
        mud_bells.setup(self)
    bell_walk = null
    if index < 2 and game.echo_active():
        bell_walk = preload("res://scripts/bell_walk.gd").new()
        root.add_child(bell_walk)
        bell_walk.setup(self, index)
    _sync_bridge()
    if game.story_mode and chapter == 2 and roots_awake: _grow_root_steps()
    hint.text = ""
    queue_redraw()

func _marker(kind: String, point: Vector2, caption: String, color: Color) -> Node2D:
    var item := Relic.new()
    item.kind = kind
    item.caption = caption
    item.position = Vector2(base_x + point.x, point.y)
    item.tint = color
    root.add_child(item)
    return item

func _detail(index: int, point: Vector2, dimensions: Vector2) -> Node2D:
    var art: Node2D = game.scenery._prop(index, Vector2(base_x + point.x, point.y), dimensions)
    game.scenery.remove_child(art)
    root.add_child(art)
    art.z_index = -1
    return art

func _platform(point: Vector2, extent: Vector2, ghost := false) -> StaticBody2D:
    var rect := Rect2(Vector2(base_x + point.x, point.y), extent)
    var body := StaticBody2D.new()
    body.collision_layer = game.Combat.WORLD
    body.position = rect.get_center()
    var col: CollisionShape2D = game.Combat.rectangle(extent)
    col.one_way_collision = true
    body.add_child(col)
    root.add_child(body)
    var art := _art_platform(rect)
    art.collider = body
    if ghost: bridge_art.append(art)
    return body

func _art_platform(rect: Rect2) -> Node2D:
    var art: Node2D = game.scenery.surface(rect, root)
    art.z_index = -1
    return art

func tick(delta: float) -> void:
    if not director.active: return
    elapsed += delta
    pulse = maxf(0, pulse - delta)
    for marker in [shrine, cache, seal]:
        if is_instance_valid(marker): marker.tick(delta, game.hero.position)
    if is_instance_valid(ferry):
        ferry.position.x = base_x + 982 + sin(elapsed * 1.25) * 70
        ferry_art.position.x = ferry.position.x - ferry_art.width * 0.5
    var x: float = game.hero.position.x - base_x
    hint.text = ""
    if x > 700 and x < 1280:
        if not air_step_unlocked:
            hint.text = "Nhánh trên cao · Gặp đền xanh để học Bước Gió (E)"
        elif game.hero.position.y < 295:
            hint.text = TITLES[chapter] + (" · Đã tìm di vật" if claimed[chapter] else " · Nhảy lần hai giữa không trung; Q phá ấn")
        elif chapter == 2 and not opened[chapter]:
            hint.text = "Q cạnh ấn tím để làm hiện cầu tinh tú"
    if game.story_mode and chapter == 2 and claimed[1] and not roots_awake and game.hero.position.distance_to(Vector2(base_x, 0) + ROOT_BED) < 110:
        hint.text = "5 · Gọi Hạt Vọng thức dậy"
    if chapter == 0 and game.echo_active():
        if not game.echoes.loft_open and game.hero.position.distance_to(SHUTTER) < 72:
            hint.text = "Trên gỗ có vết móng vừa cào." if not game.echoes.known("wolf") else "Vết chân sói dừng ở đây · Lướt K"
        elif game.echoes.loft_open and game.hero.position.distance_to(LETTER) < 68:
            hint.text = "E · Thư chưa gửi" if not game.echoes.letter else ("4 · Nghe mặt giấy" if game.echoes.known("bat") and not game.echoes.second_ink else "Mực dưới lớp sáp")
    if chapter == 2 and game.echo_active():
        var at: Vector2 = game.hero.position - Vector2(base_x, 0)
        if not game.echoes.well_open and at.distance_to(WELL_MOUTH) < 105:
            hint.text = "Bụi rơi qua vết nứt · 6 Thiên Giáng từ trên không"
        elif game.echoes.well_chart and at.distance_to(WELL_EXIT) < 34:
            hint.text = "E · Cống dẫn tới Trụ Ký Ức"
        elif game.echoes.well_open and at.distance_to(WELL_CHART) < 56:
            hint.text = "E · Bản đồ đường nước"
    if is_instance_valid(watch):
        var local: Vector2 = game.hero.position - Vector2(base_x, 0)
        if local.distance_to(WATCH_LAMP) < 86 and not game.echoes.watch_open:
            hint.text = "5 · Rung nhịp Tụ Quang vào đèn" if game.echoes.known("mage") else "Chuông đá im lặng · Một dấu tay phủ mực tím"
        elif local.distance_to(WATCH_LOG) < 66 and game.echoes.watch_open:
            hint.text = "E · Sổ người gác"
    if is_instance_valid(bell_walk):
        var walk_hint: String = bell_walk.tick()
        if bell_walk.unlocked and game.atlas.current_room() == 5:
            hint.text = ""
        elif not walk_hint.is_empty(): hint.text = walk_hint
    if is_instance_valid(survey):
        var words: String = survey.caption(game.hero.position)
        if not words.is_empty(): hint.text = words
    if is_instance_valid(mud_bells):
        var bell_hint: String = mud_bells.tick(delta)
        if not bell_hint.is_empty(): hint.text = bell_hint
    if pulse > 0: queue_redraw()

func interact() -> bool:
    if is_instance_valid(mud_bells) and mud_bells.interact(game.hero.position): return true
    if is_instance_valid(survey) and survey.interact(game.hero.position): return true
    if is_instance_valid(bell_walk) and bell_walk.interact(game.hero.position): return true
    if chapter == 2 and game.echo_active() and game.echoes.well_chart and game.hero.position.distance_to(Vector2(base_x, 0) + WELL_EXIT) < 34:
        game.hero.position = Vector2(base_x, 0) + WELL_OUTLET
        game.hero.velocity = Vector2.ZERO
        game._snap_view()
        game.sound.play_cue("light")
        game._say("Trụ Ký Ức · E để lưu ở trụ", 3)
        return true
    if chapter == 2 and game.echo_active() and game.echoes.well_open and game.hero.position.distance_to(Vector2(base_x, 0) + WELL_CHART) < 50:
        if not game.echoes.well_chart:
            game.echoes.well_chart = true
            well_art.queue_redraw()
            game.echoes.cores += 1
            game.sound.play_cue("victory")
            game._persist()
        game.dialogue_label.text = "Bản đồ đường nước · Dòng chính đã đổi hướng dưới Cầu Đồng. Người gác đánh dấu lối ghe mới bằng ba đèn ở mép bãi, phía tháp gió. Rãnh phải thông tới Trụ Ký Ức. Thang dây bên trái dẫn xuống vạch đo cũ.\nE · Cất bản đồ"
        game._show_dialogue(true)
        return true
    if is_instance_valid(watch) and game.echoes.watch_open and game.hero.position.distance_to(Vector2(base_x, 0) + WATCH_LOG) < 62:
        if not game.echoes.watch_report:
            game.echoes.watch_report = true
            game.echoes.cores += 1
            game.sound.play_cue("victory")
            game._persist()
        game.dialogue_label.text = "Sổ người gác · Đêm nước dâng, tôi buộc đèn dưới cầu để thuyền sau có dấu mà về. Tín tưởng đó là đèn của một người lạc. Thật ra, cha con đang dẫn cả đoàn ghe qua bãi cạn.\nE · Khép sổ"
        game._show_dialogue(true)
        return true
    if chapter == 0 and game.echo_active() and game.echoes.loft_open and game.hero.position.distance_to(LETTER) < 62:
        if not game.echoes.letter:
            game.echoes.letter = true
            game.echoes.cores += 1
            game._persist()
            game.sound.play_cue("light")
        var back := "Mặt sau · Cha đã buộc đèn ở bãi bồi. Khi nước rút, cứ tìm dưới cầu." if game.echoes.second_ink else "Mặt sau bị phủ sáp. Một cánh dơi pha lê in trên mép giấy."
        game.dialogue_label.text = "Tín viết · Mẹ giữ một ngọn đèn cho cha. Con giữ ngọn còn lại, lỡ cha về nhầm bến.\n" + back + "\nE · Gấp thư"
        game._show_dialogue(true)
        return true
    if is_instance_valid(shrine) and not air_step_unlocked and game.hero.position.distance_to(shrine.position) < 50:
        air_step_unlocked = true
        shrine.used = true
        shrine_art.modulate = Color("#9fc8ba")
        game.air_jumps = 1
        game.sound.play_cue("victory")
        game.emit_impact(shrine.position, Color("#a8efda"))
        game._say("ĐÃ HỌC BƯỚC GIÓ · Thả rồi nhấn NHẢY lần nữa giữa không trung", 5)
        game._persist()
        print("ECLIPSE ROUTE: air-step unlocked")
        return true
    if is_instance_valid(cache) and not claimed[chapter] and game.hero.position.distance_to(cache.position) < 50:
        if not opened[chapter]:
            game._say("Di vật còn phong ấn · Dùng Q gần ấn tím", 2)
            return true
        claimed[chapter] = true
        cache.used = true
        cache_art.modulate = Color("#687486")
        game.health = game.max_health
        game.burst_cooldown = 0
        game.sound.play_cue("victory")
        game.emit_impact(cache.position, Color("#ffd695"))
        game._say("DI VẬT · " + TITLES[chapter] + " — tuyệt kỹ hồi nhanh hơn, đã lưu", 4)
        if game.story_mode and chapter == 1:
            game._say("Hạt Vọng · Rung Chuông Vọng bên trụ Hầm Bóng để hạt nảy mầm.", 4)
        game._persist()
        print("ECLIPSE ROUTE: chapter %d relic claimed" % chapter)
        return true
    return false

func resonate(origin: Vector2) -> bool:
    if opened[chapter] or not is_instance_valid(seal): return false
    var target := seal.position + Vector2(0, -12)
    # Interaction may reach the seal's front surface, but never through another wall.
    if origin.distance_to(target) > 155: return false
    if not game.Combat.ray(game.get_world_2d().direct_space_state, origin, target, game.Combat.WORLD).is_empty(): return false
    opened[chapter] = true
    seal.used = true
    if is_instance_valid(seal_body):
        seal_body.collision_layer = 0
        seal_body.queue_free()
    _sync_bridge()
    pulse = 0.5
    game.emit_impact(target, Color("#d4b1ff"))
    game.sound.play_cue("light")
    game._say("Ấn đã vỡ · " + ("Cầu tinh tú hiện ra" if chapter == 2 else "Đường tới di vật đã mở"), 3)
    game._persist()
    print("ECLIPSE ROUTE: chapter %d seal opened" % chapter)
    return true

func try_open_loft(at: Vector2) -> void:
    if not director.active or chapter != 0 or not game.echo_active() or game.echoes.loft_open: return
    if not game.echoes.known("wolf") or at.distance_to(SHUTTER) > 68: return
    game.echoes.loft_open = true
    _build_loft()
    game.emit_impact(SHUTTER, Color("#bedce8"))
    game.sound.play_cue("light")
    game._persist()

func _build_loft() -> void:
    for ledge in [Rect2(490,315,102,19), Rect2(552,235,87,17), Rect2(463,155,99,18), Rect2(387,95,84,16), Rect2(253,75,140,19)]:
        _platform(ledge.position, ledge.size)
    loft_art.queue_redraw()

func read_hidden_ink(at: Vector2) -> void:
    if not director.active or chapter != 0 or not game.echo_active() or not game.echoes.letter: return
    if game.echoes.second_ink or not game.echoes.known("bat") or at.distance_to(LETTER) > 85: return
    game.echoes.second_ink = true
    game.echoes.cores += 1
    loft_art.queue_redraw()
    game.emit_impact(LETTER, Color("#9ee6e0"))
    game._say("Lớp sáp rạn ra · E để đọc lời của cha   +1 Tinh hạch", 4)
    game._persist()

func awaken_roots(at: Vector2) -> void:
    if not game.story_mode or chapter != 2 or not claimed[1] or roots_awake: return
    if at.distance_to(Vector2(base_x, 0) + ROOT_BED) > 100: return
    roots_awake = true
    _grow_root_steps()
    game.emit_impact(Vector2(base_x, 0) + ROOT_BED, Color("#b4f6ab"))
    game._say("Hạt Vọng nở hoa · Theo nhánh rễ lên cao", 3)
    game._persist()
    queue_redraw()

func _build_well() -> void:
    var open: bool = game.echo_active() and game.echoes.well_open
    if not open:
        var rect := Rect2(base_x + 500, 456, 162, 100)
        well_hatch = StaticBody2D.new()
        well_hatch.position = rect.get_center()
        well_hatch.collision_layer = game.Combat.WORLD
        well_hatch.add_child(game.Combat.rectangle(rect.size))
        root.add_child(well_hatch)
        well_cover = game.scenery.surface(rect, root, true)
        well_cover.collider = well_hatch
    if not game.echo_active(): return
    well_art = preload("res://scripts/map_well.gd").new()
    well_art.position.x = base_x
    well_art.z_index = -2
    well_art.ledger = game.echoes
    root.add_child(well_art)
    _platform(Vector2(494, 604), Vector2(174, 21))
    _platform(Vector2(614, 529), Vector2(46, 17))
    _platform(Vector2(507, 476), Vector2(58, 18))

func break_well(at: Vector2) -> bool:
    if chapter != 2 or not game.echo_active() or not is_instance_valid(well_hatch): return false
    var mouth := Vector2(base_x, 0) + WELL_MOUTH
    if absf(at.x - mouth.x) > 63 or absf(at.y - mouth.y) > 6: return false
    game.echoes.well_open = true
    well_cover.queue_free()
    well_hatch.collision_layer = 0
    well_hatch.queue_free()
    well_hatch = null
    well_art.queue_redraw()
    game._persist()
    game._say("Sàn vỡ · Có ánh đèn dưới giếng.", 3)
    return true

func awaken_watch(at: Vector2) -> void:
    if not is_instance_valid(watch) or game.echoes.watch_open: return
    if at.distance_to(Vector2(base_x, 0) + WATCH_LAMP) > 105: return
    if not game.echoes.known("mage"):
        game._say("Chuông không đáp. Trên đá có dấu mực giống ấn của Pháp Sư Bóng.", 3.5)
        return
    game.echoes.watch_open = true
    _build_watch()
    watch.queue_redraw()
    game.emit_impact(Vector2(base_x, 0) + WATCH_LAMP, Color("#ffdc9d"))
    game._say("Đèn gác sáng. Một lối qua tán cây vừa hiện ra.", 3.0)
    game._persist()

func _build_watch() -> void:
    _platform(Vector2(465, 343), Vector2(102, 18))
    _platform(Vector2(547, 253), Vector2(103, 18))
    _platform(Vector2(566, 165), Vector2(138, 20))
    _platform(Vector2(700, 240), Vector2(116, 18))

func _grow_root_steps() -> void:
    _platform(Vector2(915, 363), Vector2(107, 18))
    _platform(Vector2(1002, 270), Vector2(103, 18))

func _draw_vine() -> void:
    var previous := Vector2(base_x + ROOT_BED.x, 451)
    for i in range(1, 31):
        var u := float(i) / 30.0
        var knot := Vector2(base_x + 1010 - 46 * sin(u * TAU) + 42*u, 451 - 181*u)
        draw_line(previous, knot, Color("#578579"), 4 - 2*u, true)
        if i % 3 == 0:
            var tip := knot + Vector2(13 if i % 2 == 0 else -13, -8)
            draw_colored_polygon(PackedVector2Array([knot, tip + Vector2(0,5), tip, knot - Vector2(0,3)]), Color("#a7d793"))
        if i % 10 == 0:
            for petal in range(5):
                draw_circle(knot + Vector2.from_angle(petal * TAU / 5) * 3, 2.7, Color("#f2b9cb"), true, -1, true)
            draw_circle(knot, 2.1, Color("#ffdfa1"), true, -1, true)
        previous = knot

func _sync_bridge() -> void:
    for body in bridge_bodies:
        body.collision_layer = game.Combat.WORLD if opened[chapter] else 0
    for art in bridge_art:
        art.modulate = Color.WHITE if opened[chapter] else Color(0.65, 0.7, 1, 0.19)

func clear_hint() -> void:
    hint.text = ""

func _draw() -> void:
    if not director.active: return
    if chapter == 2 and game.story_mode and roots_awake: _draw_vine()
    if pulse <= 0 or not is_instance_valid(seal): return
    draw_arc(seal.position + Vector2(0, -16), 40 + (0.5 - pulse) * 180, 0, TAU, 48, Color("#dfbbffa0"), 3, true)
