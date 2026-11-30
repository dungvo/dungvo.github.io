extends RefCounted

const PIER := Vector2(145,432)
const MOORING := Vector2(46,432)
const SIGNAL := Vector2(2500,251)
const FRAME_MARGIN := 315
var active := false
var signal_found := false
var coast := {}
var standalone := {}
var bridge_memory := false

func available(game: Node2D) -> bool:
    return not game.harbor_preview and game.sky.progress[3].homecoming

func board(game: Node2D) -> void:
    if active or not available(game): return
    var time: Node2D = game.sky.timeline
    standalone = time.save_state()
    time.restore(coast)
    active = true
    bridge_memory = false
    game.story_mode = false
    game.time_mode = true
    game.story_room = 7
    game.journey_next = 7
    game.demo_room_select.select(6)
    game._start(game.story_hero)
    game._show_dialogue(false)
    game.curtain.show_region("Bờ Đá Ba Thời","Ai đang đáp lại ngọn đèn của cha Tín?")
    var station: Vector2 = time.WATCH_STOP if time.rested[time.era] else time.MACHINE_STOP
    _arrive(game,game.sky.point(station))

func _arrive(game: Node2D, at: Vector2) -> void:
    game.hero.position = at
    game.hero.velocity = Vector2.ZERO
    game.checkpoint = at
    game._snap_view()
    game.atlas.survey()
    game._persist()

func leave_mode(game: Node2D) -> void:
    if not active: return
    coast = game.sky.timeline.save_state()
    game.sky.timeline.restore(standalone)
    standalone = {}
    active = false
    bridge_memory = false

func save_state(game: Node2D) -> Dictionary:
    return {"coast":game.sky.timeline.save_state() if active else coast, "signal":signal_found}

func restore(data: Variant) -> void:
    coast = data.coast.duplicate(true) if data is Dictionary and data.get("coast") is Dictionary else {}
    signal_found = data is Dictionary and data.get("signal",false) == true and coast.get("lit",false) == true

func build(time: Node2D) -> void:
    if not active: return
    var sky: Node2D = time.sky
    sky.game.cam.limit_right += FRAME_MARGIN
    var boat := Sprite2D.new()
    boat.texture = preload("res://assets/eclipse/lantern-ferry.webp")
    boat.scale = Vector2.ONE * (148.0/boat.texture.get_width())
    boat.position = sky.point(Vector2(57,435))
    sky.root.add_child(boat)
    sky._marker("sea_return",MOORING+Vector2(0,24),"E · Ghe về Làng Trăng",2)
    if time.era == 2 and time.lit: raise_signal(time)

func raise_signal(time: Node2D) -> void:
    var sky: Node2D = time.sky
    for marker in sky.markers:
        if marker.kind == "sea_signal": return
    sky._platform(Rect2(2430,377,76,16))
    sky._platform(Rect2(2510,322,70,15))
    sky._platform(Rect2(2450,275,95,16))
    var buoy := Sprite2D.new()
    buoy.texture = preload("res://assets/eclipse/linh-signal-buoy.webp")
    buoy.scale = Vector2.ONE * 0.24
    buoy.position = sky.point(Vector2(2530,275-buoy.texture.get_height()*buoy.scale.y*0.5))
    buoy.z_index = 2
    sky.root.add_child(buoy)
    sky._marker("sea_signal",SIGNAL+Vector2(0,24),"",4)

func interact(game: Node2D) -> bool:
    if not active: return false
    var local: Vector2 = game.hero.position - Vector2(game.sky.origin,0)
    if local.distance_to(MOORING) < 37:
        leave_mode(game)
        game.story_room = 0
        game.enter_journey(game.story_hero)
        _arrive(game,PIER+Vector2(55,0))
        game.curtain.show_region("Làng Trăng","Bến nhà của Tín")
        return true
    var time: Node2D = game.sky.timeline
    if time.era != 2 or not time.lit or local.distance_to(SIGNAL) >= 45: return false
    if not signal_found:
        signal_found = true
        game.echoes.cores += 1
        game.sound.play_cue("victory")
        game._persist()
    game.dialogue_label.text = "Trong phao có một mảnh buồm vẫn khô. “Tín, chị giữ đầu dây bên Bến Chìm. Khi em thấy đèn, giật ba lần.” Dưới chữ ký của Linh có ba lỗ kim. Chỉ hai lỗ còn sợi chỉ.\nE · Cất tín vật"
    game._show_dialogue(true)
    return true
