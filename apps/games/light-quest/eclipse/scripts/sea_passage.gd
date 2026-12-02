extends RefCounted

const PIER := Vector2(145,432)
const MOORING := Vector2(46,432)
const SIGNAL := Vector2(2500,251)
const FRAME_MARGIN := 315
const Port := preload("res://scripts/port_rescue.gd")
var port: Node2D
var in_port := false
var braked := false
var rescued := false
var chain_cut := false
var port_seen := false
var port_rest := false
var practice_bell := false
var quiver := false
var ticket := false
var warden_down := false
var ledger := false
var mirror_lit := false
var drum_lit := false
var wick_rest := false
var shade_down := false
var dawn := false
var resume_port := false
var pulls := 0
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
    if resume_port:
        swap_bank(game,true)
        return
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
    resume_port = in_port
    in_port = false
    pulls = 0
    active = false
    bridge_memory = false

func save_state(game: Node2D) -> Dictionary:
    return {"coast":game.sky.timeline.save_state() if active else coast, "signal":signal_found,"in_port":in_port if active else resume_port,"braked":braked,"rescued":rescued,"chain_cut":chain_cut,"practice_bell":practice_bell,"quiver":quiver,"port_seen":port_seen,"port_rest":port_rest,"ticket":ticket,"warden":warden_down,"ledger":ledger,"mirror":mirror_lit,"drum":drum_lit,"wick":wick_rest,"shade":shade_down,"dawn":dawn}

func restore(data: Variant) -> void:
    coast = data.coast.duplicate(true) if data is Dictionary and data.get("coast") is Dictionary else {}
    signal_found = data is Dictionary and data.get("signal",false) == true and coast.get("lit",false) == true

    resume_port = signal_found and data.get("in_port",false)==true
    braked = signal_found and data.get("braked",false)==true
    rescued = braked and data.get("rescued",false)==true
    chain_cut = rescued and data.get("chain_cut",false)==true
    practice_bell = chain_cut and data.get("practice_bell",false) == true
    quiver = practice_bell and data.get("quiver",false) == true
    port_seen = resume_port or braked or (signal_found and data.get("port_seen",false)==true)
    port_rest = chain_cut and data.get("port_rest",false)==true
    ticket = chain_cut and data.get("ticket",false)==true
    warden_down = chain_cut and data.get("warden",false)==true
    ledger = warden_down and data.get("ledger",false)==true

    mirror_lit = ledger and data.get("mirror",false)==true
    drum_lit = mirror_lit and data.get("drum",false)==true

    wick_rest = drum_lit and data.get("wick",false)==true
    shade_down = drum_lit and data.get("shade",false)==true
    dawn = shade_down and data.get("dawn",false)==true

func swap_bank(game: Node2D, entering: bool) -> void:
    if not active or not signal_found: return
    if entering: port_seen = true
    in_port = entering
    resume_port = entering
    pulls = 0
    var sky = game.sky
    if entering and not is_instance_valid(port):
        port = Port.new()
        sky.root.add_child(port)
        port.build(sky)
    game.cam.limit_left = int(sky.origin+(4000 if entering else 0))
    game.cam.limit_right = int(sky.origin+(Port.END_X+260 if entering else sky.timeline.MAP_WIDTH+FRAME_MARGIN))
    sky.timeline.ui.visible = not entering
    _arrive(game,sky.point((Port.WICK if wick_rest else (Port.REST if port_rest else Port.START)) if entering else SIGNAL))
    var region_name := "Hải Đăng Cuối Triều" if entering and wick_rest else ("Bến Chìm" if entering else "Bờ Đá Ba Thời")
    var arrival := "Trạm Bấc · Đèn soi đường về" if wick_rest else ("Linh · J bắn cung, L kéo dây" if chain_cut else "Tìm tời cuốn dây của Linh")
    game._say(arrival if entering else "Phao thư · Theo dây về bờ",3)
    game.curtain.show_region(region_name,"Đầu dây của Linh" if entering else "Phao thư")

func build(time: Node2D) -> void:
    if not active: return
    var sky: Node2D = time.sky
    port = null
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
    sky._marker("rescue_rope",Vector2(2456,275),"E · Giật dây ba lần",2)
    sky._marker("sea_signal",SIGNAL+Vector2(0,24),"",4)

func interact(game: Node2D) -> bool:
    if not active: return false
    var local: Vector2 = game.hero.position - Vector2(game.sky.origin,0)
    if in_port:
        port.interact(local)
        return true
    if signal_found and game.sky.timeline.era == 2 and local.distance_to(Vector2(2455,251))<16:
        pulls += 1
        game.sound.play_cue("light")
        if pulls == 3: swap_bank(game,true)
        else: game._say("Dây giật đáp · %d/3" % pulls,2)
        return true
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
