extends CanvasLayer
## Shared pause screen. Story weapons affect basic attacks; era weapons carry the V technique.
const Logbook := preload("res://scripts/campaign_log.gd")
const GroundSurface := preload("res://scripts/ground_surface.gd")
const Art := preload("res://scripts/eclipse_art.gd")
const SixArts := preload("res://scripts/six_arts.gd")
const Hit := preload("res://scripts/hit_geometry.gd")
const Preview := preload("res://scripts/forge_card.gd")
const AtlasPlot := preload("res://scripts/atlas_plot.gd")
const MapData := preload("res://scripts/atlas_data.gd")
const COAST := preload("res://assets/eclipse/open-moon-coast.webp")
const MOON := preload("res://assets/eclipse/moon-tower.webp")
const ARMORY := preload("res://assets/eclipse/forge-weapons.webp")
const GOLD := Color("#ebd5a7")
const AQUA := Color("#a2e6de")
const TEXT := Color("#d6e1f4")
const WEAPONS := ["Nguyệt Thép", "Tơ Bạc", "Tinh Thạch", "Liềm Vỏ Chuông", "Bút Sao Rơi"]
const STORY_ICONS := [0, 1, 2]
const ATTACK_RECOVERY := [1.0, 1.22, 1.48, 0.73, 1.35]
const EXTRA_MELEE := [0, 24, 0, -25, 0]
const MELEE_REACH := [int(Hit.SWORD_REACH), int(Hit.SWORD_REACH) + EXTRA_MELEE[1], int(Hit.SWORD_REACH), int(Hit.SWORD_REACH) - 25, int(Hit.SWORD_REACH)]
const BOLT_SPEED := [570, 740, 570, 570, 470]
const HIT_BONUS := [0, 0, 1, 0, 0]
const GUIDES := [
    "Đứng trước vách pha lê hồng rồi lướt xuyên. Đòn đánh xuyên qua nhiều mục tiêu trên đường.",
    "Đứng dưới bệ cao và lao lên. Chỉnh hướng trên không để đáp xuống bệ.",
    "Nhìn về móc vàng rồi tung dây để kéo người tới. Móc cần ở trong tầm và có lối thoáng.",
    "Dùng gần vực hoặc lối mờ để hiện cầu và kho báu ẩn.",
    "Dùng sát chuông để mở đường. Trong chiến đấu, gây choáng kẻ địch gần.",
    "Nhảy lên trên sàn nứt rồi giáng. Sàn chỉ vỡ khi chạm."
]
var weapon := 0
var wick_button: Button
var cast_button: Button
var wick_selection:=0
var favorite := -1
var game: Node2D
var panel: Control
var portrait_button: Button
var opener: Button
var content: Control
var tabs: Array[Button] = []
var page := 0
var selected_weapon := 0
var selected_art := 0
var book_region := 0

func _ready() -> void:
    game = get_parent()
    layer = 17
    process_mode = Node.PROCESS_MODE_ALWAYS
    opener = _button(self, Rect2(21, 88, 125, 36), "KHO · I", toggle)
    opener.hide()
    wick_button=_button(self,Rect2(21,135,126,42),"Bện bấc · C",open.bind(6))
    cast_button=_button(self,Rect2(21,184,181,46),"",func(): game.wicks.cast(),true)
    wick_button.hide()
    cast_button.hide()
    portrait_button = Button.new()
    portrait_button.flat = true
    portrait_button.focus_mode = Control.FOCUS_NONE
    portrait_button.tooltip_text = "Trang bị · I"
    portrait_button.position = Vector2(20, 9)
    portrait_button.size = Vector2(50, 50)
    portrait_button.pressed.connect(toggle, CONNECT_DEFERRED)
    add_child(portrait_button)
    portrait_button.hide()
    panel = _surface(self, Rect2(0, 0, 960, 540), Color("#070b17"), Color.TRANSPARENT)
    var backdrop := _picture(panel, MOON, Rect2(0, 0, 960, 540))
    backdrop.modulate = Color("#7789a76b")
    _surface(panel, Rect2(11, 11, 938, 518), Color("#0912249c"), Color("#9a8663"))
    _label(panel, Rect2(29, 19, 210, 43), "E C L I P S E", 21, GOLD)
    _button(panel, Rect2(211, 25, 135, 34), "Bản đồ · M", _map)
    for index in range(3):
        tabs.append(_button(panel, Rect2(356 + index * 142, 25, 132, 34),
            ["Trang bị", "Kỹ năng", "Nhật ký"][index], show_page.bind(index)))
    _button(panel, Rect2(808, 25, 121, 34), "Tiếp tục · Esc", close)
    _surface(panel, Rect2(28, 67, 904, 1), GOLD.darkened(0.45), Color.TRANSPARENT)
    panel.hide()

func can_open() -> bool:
    return game.started and not game.dialogue.visible and not game.victory_panel.visible and game.death_time <= 0 and not game.sky.timeline.panel.visible and not game.atlas.overlay.visible

func _process(_delta: float) -> void:
    if is_instance_valid(game.atlas):
        opener.visible = can_open() and not panel.visible
        portrait_button.visible = opener.visible
        var fire=game.wicks
        wick_button.visible=opener.visible and fire.available() and fire.collected>0
        cast_button.visible=wick_button.visible and fire.equipped>=0
        if cast_button.visible:
            cast_button.disabled=fire.cooldown>0
            cast_button.text=(str(ceili(fire.cooldown))+" s" if fire.cooldown>0 else "G")+" · "+fire.NAMES[fire.equipped]

func _input(event: InputEvent) -> void:
    if not event is InputEventKey or not event.pressed or event.echo: return
    if panel.visible:
        if event.keycode in [KEY_I, KEY_ESCAPE]: close()
        elif event.keycode == KEY_M: _map()
        else: return
    elif event.keycode==KEY_C and wick_button.visible:
        open(6)
    elif event.keycode == KEY_I and can_open():
        open(0)
    else:
        return
    get_viewport().set_input_as_handled()

func toggle() -> void:
    if panel.visible: close()
    else: open(0)

func open(index: int) -> void:
    if not panel.visible:
        if not can_open(): return
        var timeline: Node2D = game.sky.timeline
        selected_weapon = timeline.equipped if game.time_mode else active_weapon()
        selected_art = quick_art()
        game._reset_touch()
        game.jump_buffer_clock = 0
        game.attack_buffer = 0
        game.joystick.accept_touch = false
        panel.show()
        get_tree().paused = true
    show_page(index)

func close() -> void:
    if not panel.visible: return
    panel.hide()
    get_tree().paused = false
    if game.started and not game.dialogue.visible: game.joystick.accept_touch = true

func _map() -> void:
    close()
    game.atlas.open()

func show_page(index: int) -> void:
    page = index
    if is_instance_valid(content):
        panel.remove_child(content)
        content.queue_free()
    content = Control.new()
    content.mouse_filter = Control.MOUSE_FILTER_IGNORE
    panel.add_child(content)
    for i in tabs.size(): tabs[i].modulate = GOLD if i == page else TEXT
    match page:
        0: _gear()
        1: _skills()
        2: _journal()
        3: _bestiary()
        4: _family_page()
        5: _log_page(0)
        6: _wick_page()

func _gear() -> void:
    var timeline: Node2D = game.sky.timeline
    var temporal: bool = game.time_mode
    var equipped: int = timeline.equipped if temporal else active_weapon()
    var list: Array = timeline.WEAPONS if temporal else (WEAPONS if game.echo_active() else WEAPONS.slice(0,3))
    var owned := bool(timeline.owned[selected_weapon]) if temporal else can_wield(selected_weapon)
    _surface(content, Rect2(25, 81, 316, 349))
    _label(content, Rect2(38, 91, 287, 28),
        "KHO HẢI ĐĂNG   %d / 8" % timeline.owned.count(true) if temporal else "VŨ KHÍ HÀNH TRÌNH", 17, GOLD)
    for i in list.size():
        var x := 38 + (i % 2) * 146
        var y := 126 + (i / 2) * 72
        var unlocked := bool(timeline.owned[i]) if temporal else can_wield(i)
        var card := _button(content, Rect2(x, y, 139, 64), "", _select_weapon.bind(i), i == selected_weapon)
        var texture := Art.bell_sprite(i-1) if not temporal and i >= 3 else _weapon_icon(i if temporal else STORY_ICONS[i])
        var icon := _picture(card, texture, Rect2(5, 4, 129, 42))
        if not temporal and i >= 3: icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        if not unlocked: icon.modulate = Color("#9ba3b2a0")
        var label := _label(card, Rect2(3, 44, 133, 17), list[i] + ("  ·" if i == equipped else ""), 12, GOLD if unlocked else TEXT)
        label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _hero(Rect2(352, 81, 240, 349))
    if game.family.campaign(game):
        _button(content,Rect2(362,375,220,43),"Vũ khí gia đình",show_page.bind(4),true)
    _surface(content, Rect2(602, 81, 332, 349))
    _label(content, Rect2(619, 96, 297, 40), list[selected_weapon], 24, GOLD)
    _label(content, Rect2(619, 141, 297, 22), "Đang mang · " + list[equipped], 14, TEXT)
    _surface(content, Rect2(619, 177, 297, 1), GOLD.darkened(0.5), Color.TRANSPARENT)
    if temporal:
        _wrap(content, Rect2(619, 189, 292, 64), timeline.TECHS[selected_weapon], 17, AQUA)
        var preview := Preview.new()
        preview.position = Vector2(620, 254)
        preview.size = Vector2(294, 103)
        preview.weapon = selected_weapon
        preview.double_tether = selected_weapon == timeline.SPEAR and timeline.spear_infused
        content.add_child(preview)
        _button(content, Rect2(620, 369, 131, 40), "Xem chiêu", func(): preview.phase = 0.0)
        var action := _button(content, Rect2(762, 369, 152, 40),
            "Đang mang" if equipped == selected_weapon else ("Trang bị" if owned else "Mua ở tiệm Bà Lam"), _equip, true)
        action.disabled = not owned or equipped == selected_weapon
    else:
        _compare(201, "Tầm kiếm" if game.character == "An" else "Tốc độ đạn",
            MELEE_REACH if game.character == "An" else BOLT_SPEED)
        _compare(242, "Sát thương thêm", range(WEAPONS.size()).map(damage_bonus))
        _compare(283, "Thời gian hồi (%)", [100, 122, 148, 73, 135], true)
        var action := _button(content, Rect2(620, 369, 294, 40),
            "Đang mang" if equipped == selected_weapon else ("Trang bị" if owned else ("Dành cho An · Cua Kẹp Chuông" if selected_weapon == 3 else "Dành cho Kha · Ngài Chép Mực")), _equip, true)
        action.disabled = equipped == selected_weapon or not owned
    _surface(content, Rect2(25, 442, 909, 69))
    if temporal:
        var infusion: String = "Tơ Kép đã mở · nối hai móc liên tiếp" if timeline.spear_infused else "Truyền 4 Lõi nguyệt ở tiệm Bà Lam để mở Tơ Kép"
        for i in range(timeline.SPEAR_CORE_COST):
            var filled: bool = i < timeline.lunar_cores
            var corners := PackedVector2Array([Vector2(0, -10), Vector2(10, 0), Vector2(0, 10), Vector2(-10, 0)])
            var slot := Polygon2D.new()
            slot.position = Vector2(54 + i * 31, 475)
            slot.polygon = corners
            slot.color = AQUA if filled else Color("#132438")
            content.add_child(slot)
            var edge := Line2D.new()
            edge.points = corners
            edge.closed = true
            edge.width = 1.0
            edge.antialiased = true
            edge.default_color = AQUA if filled else Color("#889eb7")
            slot.add_child(edge)
        _label(content, Rect2(182, 451, 727, 23), "LÕI NGUYỆT   %d / 4     ·     Mảnh đồng   %d" % [timeline.lunar_cores, timeline.metal], 16, AQUA)
        _label(content, Rect2(182, 476, 727, 22), infusion, 15, TEXT)
    elif game.echo_active():
        _energy_bar()
    else:
        _label(content, Rect2(40, 451, 875, 23), "ẤN ƯU TIÊN · " + (game.arts.NAMES[favorite] if favorite >= 0 else "Theo ấn vừa dùng"), 16, AQUA)
        _label(content, Rect2(40, 476, 875, 22), "Nhấn F hoặc nút ẤN để dùng nhanh. Chọn ấn trong tab Kỹ năng.", 15, TEXT)

func can_wield(index: int) -> bool:
    if index < 3: return index >= 0
    if not game.echo_active(): return false
    return (index == 3 and game.character == "An" and game.echoes.known("bell_crab")) or (index == 4 and game.character == "Kha" and game.echoes.known("ink_moth"))

func active_weapon() -> int:
    return weapon if can_wield(weapon) else 0

func damage_bonus(index: int) -> int:
    return HIT_BONUS[index] + (1 if game.echo_active() and game.echoes.rank(index) >= 1 else 0)

func _energy_bar() -> void:
    var echoes = game.echoes
    var level: int = echoes.rank(selected_weapon)
    var charge: int = echoes.charge[selected_weapon]
    _label(content, Rect2(40,448,367,23), "NĂNG LƯỢNG   %d/5     ·     Bậc %d" % [charge,level], 16, GOLD)
    for i in range(5):
        _surface(content, Rect2(41+i*29,483,24,8), AQUA if i < charge else Color("#1c3044"), Color("#668388"))
    _label(content, Rect2(204,474,335,30), "2 điểm  +1 sát thương    ·    5 điểm  mở Q", 14, TEXT)
    _wrap(content,Rect2(38,353,287,68), "Q  ·  " + str(echoes.TECHS[selected_weapon]) + "\n" + str(echoes.DESCRIPTIONS[selected_weapon]),15,AQUA)
    var spark := _button(content,Rect2(532,455,178,42),"Nạp tàn +1  ·  %d" % echoes.sparks,_feed.bind(false))
    var core := _button(content,Rect2(720,455,197,42),"Nạp hạch +3  ·  %d" % echoes.cores,_feed.bind(true))
    spark.disabled = not can_wield(selected_weapon) or charge == echoes.CAP or echoes.sparks == 0
    core.disabled = not can_wield(selected_weapon) or charge == echoes.CAP or echoes.cores == 0
    core.tooltip_text = "Năng lượng dư trở về túi dưới dạng Tàn quang."

func _feed(core: bool) -> void:
    if not can_wield(selected_weapon) or not game.echo_active() or not game.echoes.feed(selected_weapon, core): return
    game.sound.play_cue("light")
    game._persist()
    show_page(0)

func _select_book_region(index: int) -> void:
    book_region = index
    show_page(3)

func _bestiary() -> void:
    _surface(content, Rect2(25,81,194,430))
    _label(content, Rect2(38,91,170,42), "SỔ QUÁI", 23, GOLD)
    for i in range(game.atlas.overview_size()):
        _button(content, Rect2(31,127+37*i,185,34), MapData.NAMES[i], _select_book_region.bind(i), i == book_region)
    _label(content, Rect2(241,84,660,38), MapData.NAMES[book_region], 26, GOLD)
    var roster: Array = game.echoes.FAUNA[book_region]
    var boss: String = game.trials.BOSS_NAMES[book_region] if book_region < 3 else ("Vệ Binh Mắt Đèn" if book_region == 7 else (["Người Gác Cửa Xả","Bóng Giữ Đèn"][book_region-8] if book_region >= 8 else game.sky.BOSS_NAMES[book_region-3]))
    var entries := roster.size()+1
    var width := 166 if entries == 4 else (216 if entries > 1 else 334)
    for i in range(entries):
        var is_boss := i == roster.size()
        var entry: Dictionary = {} if is_boss else game.echoes.SPECIES[roster[i]]
        var known: bool = game.echoes.trophies.has(book_region) if is_boss else game.echoes.known(roster[i])
        var x := 241+i*(width + (7 if entries == 4 else 15))
        _surface(content,Rect2(x,132,width,300),Color("#101c2ce8"),GOLD.darkened(0.28) if is_boss else Color("#617485"))
        var sprite: int = [7,0,4,7,0,7,7,7,7,4][book_region] if is_boss else entry.art
        var portrait_tex := Art.bell_sprite(-sprite-1) if sprite < 0 else Art.cell(Art.CREATURES,sprite,Art.ENEMY_CELL)
        var portrait := _picture(content, portrait_tex,Rect2(x+6,138,width-12,112))
        portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        portrait.modulate = Color.WHITE if known else Color("#a8bacb")
        _label(content,Rect2(x+12,248,width-23,29),boss if is_boss else entry.name,17,GOLD)
        var count: int = int(known) if is_boss else int(game.echoes.kills.get(roster[i],0))
        _label(content,Rect2(x+12,278,width-22,22), "Đã hạ  ·  %d" % count if count else "Chưa thu dấu",13,TEXT)
        _label(content,Rect2(x+12,311,width-22,29),game.echoes.BOSS_GIFTS[book_region][0] if is_boss else entry.gift,18,AQUA)
        var effect: String = game.echoes.BOSS_GIFTS[book_region][1] if is_boss else entry.effect
        _wrap(content,Rect2(x+12,345,width-24,76),effect,14,TEXT)
    if book_region in game.keepers.REGIONS:
        var side: int = game.keepers.REGIONS.find(book_region)
        var cleared: bool = book_region in game.keepers.trophies
        _wrap(content,Rect2(241,441,674,65),game.keepers.NAMES[side]+" · "+(game.keepers.GIFTS[side] if cleared else ["Đọc sổ ở Chòi Đèn Tắt rồi tìm vòng dưới tán rừng.","In bản sông rồi tìm vòng đồng dưới thước.","Mở lá buồm rồi tìm vòng trước nhà ươm."][side]),15,AQUA if cleared else TEXT)
        return
    _wrap(content,Rect2(241,448,674,55),"Quái thường cho 1 Tàn quang. Mỗi thủ lĩnh tặng 1 Tinh hạch (+3) và giảm 0,12 giây hồi Q. Hạ lần đầu nhận năng lực trên thẻ.",15,TEXT)

func _hero(rect: Rect2) -> void:
    _surface(content, rect)
    var portrait:=Art.cell(preload("res://assets/eclipse/linh-journey.webp"),0,Art.HERO_CELL) if game.character=="Linh" else Art.portrait(game.character == "Kha")
    _picture(content, portrait, rect.grow(-2))
    _surface(content, Rect2(rect.position + Vector2(1,1), Vector2(rect.size.x - 2, 64)), Color("#0a101acb"), Color.TRANSPARENT)
    var nameplate := _label(content, Rect2(rect.position + Vector2(12, 13), Vector2(216, 33)), game.character, 24, GOLD)
    nameplate.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _surface(content, Rect2(rect.position + Vector2(14, 54), Vector2(212, 8)), Color("#2a1830"), Color("#a68b68"))
    _surface(content, Rect2(rect.position + Vector2(15, 55), Vector2(210 * float(game.health) / game.max_health, 6)), Color("#d36575"), Color.TRANSPARENT)

func _compare(y: float, name_text: String, values: Array, lower_better := false) -> void:
    var current: int = values[active_weapon()]
    var target: int = values[selected_weapon]
    var benefit := target < current if lower_better else target > current
    _label(content, Rect2(619, y, 169, 30), name_text, 14, TEXT)
    var tint := TEXT if target == current else (AQUA if benefit else Color("#ff9e94"))
    _label(content, Rect2(796, y, 119, 30), "%d   >   %d" % [current, target], 15, tint)

func _select_weapon(index: int) -> void:
    selected_weapon = index
    show_page(0)

func _equip() -> void:
    if game.time_mode:
        var timeline: Node2D = game.sky.timeline
        if not timeline.owned[selected_weapon]: return
        timeline.equipped = selected_weapon
        timeline.reset_chain()
        game._persist()
    else:
        _choose_weapon(selected_weapon)
    show_page(0)

func _skills() -> void:
    _surface(content, Rect2(25, 81, 506, 338))
    _label(content, Rect2(42, 91, 470, 35), "SÁU ẤN KHÁM PHÁ", 18, GOLD)
    for i in range(6):
        var x := 42 + (i % 2) * 235
        var y := 132 + (i / 2) * 88
        var tile := _button(content, Rect2(x, y, 226, 78), "", _select_art.bind(i), i == selected_art)
        var icon := SixArts.RuneIcon.new()
        icon.index = i
        icon.tint = game.arts.COLORS[i]
        icon.position = Vector2(39, 32)
        icon.scale = Vector2.ONE * 1.35
        tile.add_child(icon)
        _label(tile, Rect2(73, 11, 148, 27), game.arts.NAMES[i], 17, icon.tint)
        _label(tile, Rect2(73, 42, 148, 21), "Phím %d%s" % [i + 1, " · Ưu tiên" if favorite == i else ""], 13, TEXT)
    _surface(content, Rect2(543, 81, 391, 338))
    _label(content, Rect2(561, 96, 350, 44), game.arts.NAMES[selected_art], 26, GOLD)
    _label(content, Rect2(561, 142, 350, 27), game.arts.USES[selected_art], 12, AQUA)
    _picture(content, SixArts.illustration(selected_art), Rect2(561, 174, 351, 104))
    _wrap(content, Rect2(561, 280, 355, 63), GUIDES[selected_art], 14, TEXT)
    var waiting: float = game.arts.cooldowns[selected_art]
    var ready_text := "Sẵn sàng" if waiting <= 0.0 else "Hồi %.1f s" % waiting
    var status := _label(content, Rect2(818, 146, 94, 22), ready_text, 13, AQUA)
    status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    var choice := _button(content, Rect2(561, 347, 218, 45), "Gán vào nút ẤN", _pin_art, true)
    choice.disabled = favorite == selected_art
    var clear := _button(content, Rect2(789, 347, 126, 45), "Bỏ ưu tiên", _clear_art)
    clear.disabled = favorite < 0
    _surface(content, Rect2(25, 432, 909, 79))
    _label(content, Rect2(40, 443, 875, 25), "F / ẤN   ·   Ưu tiên hồi nhanh hơn 20%", 16, AQUA)
    _label(content, Rect2(40, 475, 875, 22), "Phím 1–6 và sáu biểu tượng dưới màn chơi vẫn dùng trực tiếp.", 15, TEXT)

func _wick_page() -> void:
    var fire=game.wicks
    _surface(content,Rect2(25,82,907,426),Color("#0b1423"),GOLD.darkened(0.6))
    var water:=_picture(content,COAST,Rect2(27,84,904,422))
    water.modulate=Color("#62768e80")
    _surface(content,Rect2(34,88,397,413),Color("#0c182be0"),Color.TRANSPARENT)
    _label(content,Rect2(52,100,360,36),"Ba bấc trong đèn của mẹ",23,GOLD)
    _wrap(content,Rect2(53,145,357,53),"Chạm hai sợi bấc. Sợi còn lại sẽ kể một chuyện khác.",16,TEXT)
    for i in 3:
        var owned: bool=fire.collected & (1<<i)
        var y:=205+i*92
        var card:=_button(content,Rect2(49,y,364,79),"",_pick_wick.bind(i),bool(wick_selection & (1<<i)))
        card.disabled=not owned
        var icon:=_picture(card,fire.art(2),Rect2(8,8,58,62))
        icon.material=fire.material
        icon.modulate=fire.TINTS[i] if owned else Color("#697387")
        _label(card,Rect2(76,6,278,32),fire.WICKS[i],18,fire.TINTS[i])
        _label(card,Rect2(76,40,286,31),fire.PLACES[i],13,TEXT)
    var recipe: int=fire.PAIRS.find(wick_selection)
    _surface(content,Rect2(439,88,483,413),Color("#08111de3"),Color.TRANSPARENT)
    if recipe<0:
        var id:=0
        for j in 3:
            if wick_selection & (1<<j): id=j
        var wick:=_picture(content,fire.art(2),Rect2(595,100,164,179))
        wick.material=fire.material
        wick.modulate=fire.TINTS[id]
        _label(content,Rect2(461,279,432,40),fire.WICKS[id] if wick_selection!=0 else "Chiếc đèn hai tim",23,GOLD)
        _wrap(content,Rect2(461,330,428,100),fire.MEMORIES[id] if wick_selection!=0 else "Trên vành đèn, Tín khắc hai vạch cạnh nhau. Khi con nước dâng, mẹ luôn châm cả hai.",17,TEXT)
        return
    var spirit:=_picture(content,fire.art(recipe),Rect2(537,91,280,181))
    spirit.material=fire.material
    spirit.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    _label(content,Rect2(459,268,446,36),fire.NAMES[recipe],24,GOLD)
    _wrap(content,Rect2(460,310,445,59),fire.TALES[recipe],16,TEXT)
    _wrap(content,Rect2(460,375,446,55),fire.USES[recipe],16,AQUA)
    _button(content,Rect2(460,443,438,47),"Mang theo" if fire.learned & (1<<recipe) else "Bện hai ngọn lửa",func():
        if fire.weave(recipe):
            close()
            game._say(fire.NAMES[recipe]+" · G hoặc chạm nút chiêu để đánh",4)
            print("ECLIPSE WICK WOVEN ",recipe)
    ,true)

func _pick_wick(id: int) -> void:
    var bit:=1<<id
    if wick_selection & bit: wick_selection ^= bit
    elif wick_selection in [3,5,6]: wick_selection=bit
    else: wick_selection |= bit
    show_page(6)

func _family_page() -> void:
    var arms=game.family
    var who: String=game.character
    _surface(content,Rect2(25,81,465,429))
    _surface(content,Rect2(500,81,434,429))
    var portrait:=Art.cell(preload("res://assets/eclipse/linh-journey.webp"),2,Art.HERO_CELL) if who=="Linh" else Art.portrait(who=="Kha")
    var backdrop:=_picture(content,portrait,Rect2(502,83,429,424))
    backdrop.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
    backdrop.modulate=Color("#a4b7c799")
    _surface(content,Rect2(502,83,429,424),Color("#091425a9"),Color.TRANSPARENT)
    _label(content,Rect2(40,91,430,36),"Vũ khí của "+who,22,GOLD)
    for i in 6:
        var x:=38+(i%2)*223
        var y:=137+(i/2)*106
        var unlocked: bool=game.posts.tools.size()>=arms.NEED[i]
        var tile:=_button(content,Rect2(x,y,215,100),"",func():
            if arms.equip(game,i): show_page(4)
        ,arms.index(game)==i)
        tile.disabled=not unlocked
        var illustration:=preload("res://scripts/family_weapon_icon.gd").new()
        illustration.owner_name=who
        illustration.pattern=i
        illustration.position=Vector2(52,4)
        illustration.size=Vector2(111,45)
        illustration.mouse_filter=Control.MOUSE_FILTER_IGNORE
        tile.add_child(illustration)
        _label(tile,Rect2(9,49,202,25),arms.NAMES[who][i],15,GOLD)
        var detail: String="Hồi %d%% · Lực +%d" % [roundi(100*arms.RECOVERY[i]),arms.DAMAGE[i]] if unlocked else "Giúp %d chủ trạm" % arms.NEED[i]
        _label(tile,Rect2(7,77,202,23),detail,14,TEXT)
    var held: int=arms.index(game)
    if held<0:
        _label(content,Rect2(42,460,436,41),"Chọn một món để mang hoặc truyền Tàn sáng.",15,AQUA)
    if held>=0:
        var done: bool=who+str(held) in arms.tempered
        var forge:=_button(content,Rect2(39,461,437,44),arms.ECHO_NAMES[held]+" · Q" if done else "Nạp 3 Tàn sáng · "+arms.ECHO_NAMES[held],func():
            if arms.temper(game): show_page(4)
        )
        forge.disabled=done or game.echoes.sparks<3
    _label(content,Rect2(516,91,405,36),"Bốn chiêu của "+who,21,GOLD)
    for i in 4:
        var y:=139+i*90
        _label(content,Rect2(517,y,290,26),arms.ARTS[who][i],17,AQUA)
        _wrap(content,Rect2(517,y+28,279,53),arms.GUIDES[who][i],14,TEXT)
        _button(content,Rect2(807,y+5,109,52),["L","Q","Z","X"][i],func():
            close()
            if i==0: game._skill()
            elif i==1: game._signature()
            else: arms.cast(game,i-2)
        )

func _select_art(index: int) -> void:
    selected_art = index
    show_page(1)

func _pin_art() -> void:
    _choose_art(selected_art + 1)
    show_page(1)

func _clear_art() -> void:
    _choose_art(0)
    show_page(1)

func _journal() -> void:
    var time: bool = game.time_mode
    var timeline: Node2D = game.sky.timeline
    var region: int = game.atlas.current_region()
    var title: String = MapData.NAMES[region] if game.sea.in_port else ("Ngọn Đèn Chưa Tắt" if time else MapData.NAMES[region])
    _surface(content, Rect2(25, 81, 579, 430))
    var art := _picture(content, COAST if time or region == 6 else MOON, Rect2(26, 82, 577, 187))
    art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    _label(content, Rect2(46, 275, 538, 43), title, 25, GOLD)
    var tasks: Array
    if region==9:
        tasks = [[game.sea.mirror_lit,"Soi kính ngập nước"],[game.sea.drum_lit,"Rung tang đồng"],[game.sea.shade_down,"Hạ Bóng Giữ Đèn"],[game.sea.dawn,"Hạ đèn dẫn đoàn ghe về nhà"]]
    elif game.sea.in_port:
        tasks = [[game.sea.rescued,"Hãm tời rồi rung chốt cho Linh"],[game.sea.chain_cut,"Dùng cung cắt xích"],[game.sea.warden_down,"Qua Trụ Cạn, hạ Người Gác Cửa Xả"],[game.sea.ledger,"Tìm nhật ký và chìa khóa của cha"]]
    elif game.sea.active:
        tasks = [[timeline.rescued,"Tìm bóng dây trong hầm"], [timeline.repaired or timeline.companion == 1,"Gia cố cầu hoặc theo Bướm Đèn"],[timeline.lit,"Hạ vệ binh và thắp đèn"],[game.sea.signal_found,"Leo tới phao của Linh"]]
    elif time:
        tasks = [[timeline.rescued, "Cứu Tín trong Hầm Dẫn Nước"], [timeline.core, "Lấy lõi đồng từ Thủ Vệ Đá ở Quá khứ"],
            [timeline.repaired, "Gia cố Cầu Đồng tại tiệm Bà Lam"], [timeline.lit, "Thắp Hải Đăng ở Tương lai"]]
    elif region < 3:
        tasks = [[game.trials.collected[region].count(true) == 2, "Thu hai mảnh ấn"],
            [game.trials.saved[region], "Nghỉ tại trụ trước đấu trường"],
            [game.trials.wins[region], "Hạ " + game.trials.BOSS_NAMES[region]],
            [game.trials.routes.claimed[region], "Khám phá di vật trên đường cao"]]
        if game.echo_active() and region == 0:
            tasks[3] = [game.echoes.letter, "Theo dấu móng bạc trên mái ngói để tìm thư"]
            if game.echoes.letter: tasks.append([game.echoes.second_ink, "Dấu cánh dơi trên lớp sáp có nghĩa gì?"])
        if game.story_mode and region == 1:
            tasks[3] = [game.trials.routes.claimed[1], "Lối Tán Rừng · tìm Hạt Vọng"]
        if game.story_mode and region == 2:
            tasks.append([game.trials.routes.roots_awake, "Trụ Hầm Bóng · đem Hạt Vọng tới, dùng ấn 5"])
    else:
        var state: Dictionary = game.sky.progress[region - 3]
        tasks = [[state.checkpoint > 0, "Ghé trạm nghỉ"], [state.bell, "Rung chuông mở đường"],
            [state.relic, "Tìm di vật trên tuyến khám phá"], [state.won, "Qua cổng cuối của vùng"]]
    if region == 6 and not time:
        var coast: Dictionary = game.sky.progress[3]
        tasks = [[coast.clapper, "Dưới vách biển · nhặt lưỡi chuông đồng"],
            [coast.tide_awake, "Gọi ghe về · rung Chuông Triều bằng ấn 5"],
            [coast.relic and coast.bell, "Thu lõi đèn và đánh thức đài canh"],
            [coast.won, "Thắp sáng hải đăng"]]
    if not time and region == 6 and is_instance_valid(game.sky.harbor):
        var coast: Dictionary = game.sky.progress[3]
        tasks = [[coast.wick_seen, "Soi đốm tím dưới cầu gỗ bằng Nguyệt Nhãn"],
            [coast.harbor_lamp, "Nhặt lại lồng đèn của Tín"],
            [coast.ferry_arrived, "Chèo ghe tới bến đông"],
            [coast.homecoming, "Đưa Tín về Làng Trăng"]]
    for i in tasks.size():
        _label(content, Rect2(48, 326 + i * 39, 535, 34), ("+   " if tasks[i][0] else "·   ") + tasks[i][1],
            16, AQUA if tasks[i][0] else TEXT)
    if game.family.campaign(game):
        _button(content,Rect2(43,91,210,39),"Nhật trình của Tín",show_page.bind(5))
    if (game.echo_active() or game.sea.active) and not game.posts.jobs.is_empty():
        _button(content,Rect2(409,91,171,39),"Sổ đường sông",_posts.bind(game.posts.jobs.back()))
    _surface(content, Rect2(616, 81, 318, 430))
    _label(content, Rect2(636, 98, 277, 28), "VỊ TRÍ HIỆN TẠI", 15, GOLD)
    var plot := AtlasPlot.new()
    plot.atlas = game.atlas
    plot.compact = true
    plot.region = region
    plot.era = game.atlas.current_era()
    plot.position = Vector2(628, 136)
    plot.size = Vector2(292, 148)
    content.add_child(plot)
    _wrap(content, Rect2(636, 303, 271, 58), MapData.names(region)[game.atlas.current_room()], 18, TEXT)
    _button(content, Rect2(637, 365, 274, 43), "Mở bản đồ vùng", func():
        _map()
        game.atlas.select_region(region)
    )
    if game.crew_available():
        _button(content, Rect2(637, 413, 274, 42), "Đổi sang " + (game.travel_partner if game.character == "Linh" else "Linh") + " · T", func():
            close()
            game.swap_archer()
        )
    _button(content, Rect2(637, 463, 274, 40), "Về màn chọn", game.trials.return_menu)

func _log_page(tab: int,offset:=0) -> void:
    panel.remove_child(content)
    content.queue_free()
    content=Control.new()
    content.mouse_filter=Control.MOUSE_FILTER_IGNORE
    panel.add_child(content)
    _surface(content,Rect2(25,81,909,430))
    for i in 4:
        _button(content,Rect2(40+i*218,96,207,49),Logbook.TITLES[i],_log_page.bind(i),i==tab)
    var rows:=Logbook.entries(game,tab)
    var count:=0
    for row in rows:
        if row[1]: count+=1
    for i in mini(12,rows.size()-offset):
        var row: Array=rows[offset+i]
        var rect:=Rect2(44+(i%2)*438,159+(i/2)*45,419,41)
        _surface(content,rect,Color("#172538"),Color("#3d545f"))
        _label(content,rect.grow(-6),("✓   " if row[1] else "·   ")+row[0],16,AQUA if row[1] else TEXT)
    _label(content,Rect2(44,449,375,39),"%d / %d đã ghi nhận" % [count,rows.size()],18,GOLD)
    if offset>0: _button(content,Rect2(510,443,175,46),"Trang trước",_log_page.bind(tab,offset-12))
    if offset+12<rows.size(): _button(content,Rect2(704,443,186,46),"Trang sau",_log_page.bind(tab,offset+12))

func _posts(i: int) -> void:
    panel.remove_child(content)
    content.queue_free()
    content=Control.new()
    content.mouse_filter=Control.MOUSE_FILTER_IGNORE
    panel.add_child(content)
    var posts=game.posts
    _surface(content,Rect2(25,82,267,429))
    _surface(content,Rect2(304,82,631,429))
    for j in posts.Book.REGIONS.size():
        var name: String=MapData.NAMES[posts.Book.REGIONS[j]]
        _button(content,Rect2(37,91+j*49,243,44),posts.Book.PEOPLE[j]+" · "+name if j in posts.jobs else name,_posts.bind(j),i==j)
    _label(content,Rect2(322,95,592,46),posts.Book.PEOPLE[i]+" · "+posts.Book.JOBS[i] if i in posts.jobs else MapData.NAMES[posts.Book.REGIONS[i]],22,GOLD)
    _wrap(content,Rect2(322,145,584,68),posts.Book.LETTERS[i] if i in posts.jobs else "Tìm lá cờ nhỏ ở bờ đường để gặp người giữ trạm.",16,TEXT)
    for j in 3:
        var id:=i*3+j
        var s: Array=posts.Book.FAUNA[id]
        var x:=320+j*202
        _surface(content,Rect2(x,223,193,145))
        _label(content,Rect2(x+8,234,177,32),s[0] if i in posts.jobs else "Dấu chưa rõ",16,GOLD)
        var family: String=s[1]
        var cell_index: int={"wolf":0,"golem":2,"mage":4,"bat":5,"bell_crab":0,"ink_moth":1}[family]
        var animal:=Art.bell_sprite(cell_index) if family in ["bell_crab","ink_moth"] else Art.cell(Art.CREATURES,cell_index,Art.ENEMY_CELL)
        var illustration:=_picture(content,animal,Rect2(x+47,261,97,57))
        illustration.modulate=Color(posts.Book.TINTS[i]) if id in posts.samples else Color("#596374")
        illustration.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
        if id in posts.samples and posts.Book.INHERITED.has(id):
            var power: Array=posts.Book.INHERITED[id]
            _button(content,Rect2(x+5,319,183,44),power[0],func(): game._say(power[0]+" · "+power[1],4); close())
            continue
        _wrap(content,Rect2(x+8,322,177,40),s[4]+" · Đã thu" if id in posts.samples else ("Dấu báo · "+s[2] if i in posts.jobs else "Chưa khám phá"),15,AQUA if id in posts.samples else TEXT)
    _wrap(content,Rect2(322,380,578,53),posts.Book.TOOLS[i]+" · "+posts.Book.USES[i] if i in posts.tools else "Mang ba mẫu về cho người giữ trạm.",17,TEXT)
    if i in posts.tools:
        _button(content,Rect2(327,442,250,49),"Đang mang" if posts.equipped==i else "Mang theo",func():
            posts.equipped=i
            game._persist()
            _posts(i)
        )
        if posts.equipped==i:
            _button(content,Rect2(594,442,301,49),"Dùng dụng cụ · H",func():
                close()
                posts.use_tool()
            )

func _choose_weapon(index: int) -> void:
    if not can_wield(index): return
    game.family.carried.erase(game.character)
    weapon = index
    game._persist()

func _choose_art(index: int) -> void:
    favorite = index - 1
    game._persist()

func quick_art() -> int:
    return favorite if favorite >= 0 else game.arts.selected

func _weapon_icon(index: int) -> Texture2D:
    var crop := AtlasTexture.new()
    crop.atlas = ARMORY
    crop.region = Rect2(50 + (index % 4) * 398, 244 + (index / 4) * 320, 378, 164)
    crop.filter_clip = true
    return crop

func _style(fill: Color, line: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = fill
    style.border_color = line
    style.set_border_width_all(1)
    style.set_corner_radius_all(5)
    return style

func _surface(parent: Node, rect: Rect2, fill := Color("#101a2ced"), line := Color("#74694e")) -> Panel:
    var surface := Panel.new()
    surface.position = rect.position
    surface.size = rect.size
    surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
    surface.add_theme_stylebox_override("panel", _style(fill, line))
    parent.add_child(surface)
    return surface

func _button(parent: Node, rect: Rect2, title: String, action: Callable, emphasized := false) -> Button:
    var button := Button.new()
    button.position = rect.position
    button.size = rect.size
    button.text = title
    button.focus_mode = Control.FOCUS_NONE
    button.add_theme_font_size_override("font_size", 14)
    button.add_theme_stylebox_override("normal", _style(Color("#493926") if emphasized else Color("#111b2d"), GOLD if emphasized else Color("#67758d")))
    button.add_theme_stylebox_override("hover", _style(Color("#263651"), GOLD))
    button.add_theme_stylebox_override("pressed", _style(Color("#5d472a"), GOLD))
    button.add_theme_stylebox_override("disabled", _style(Color("#152033"), Color("#465670")))
    button.pressed.connect(action, CONNECT_DEFERRED)
    parent.add_child(button)
    return button

func _label(parent: Node, rect: Rect2, title: String, font_size: int, tint: Color) -> Label:
    var label := Label.new()
    label.position = rect.position
    label.size = rect.size
    label.text = title
    label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    label.add_theme_color_override("font_color", tint)
    label.add_theme_font_size_override("font_size", font_size)
    parent.add_child(label)
    return label

func _wrap(parent: Node, rect: Rect2, title: String, font_size: int, tint: Color) -> void:
    var label := _label(parent, rect, "", font_size, tint)
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    label.text = title

func _picture(parent: Node, texture: Texture2D, rect: Rect2) -> TextureRect:
    var image := TextureRect.new()
    image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    image.texture = texture
    image.position = rect.position
    image.size = rect.size
    image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    image.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(image)
    return image
