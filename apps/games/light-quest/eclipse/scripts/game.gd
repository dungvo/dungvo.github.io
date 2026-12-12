extends Node2D
## Coordinates campaign rooms, combat actors and HUD.
const Sound := preload("res://scripts/eclipse_sound.gd")
const ATTACK_WINDUP := [0.078, 0.105, 0.145]
const ATTACK_CYCLE := [0.26, 0.30, 0.42]
const HealthHearts := preload("res://scripts/health_hearts.gd")
const TouchGlyph := preload("res://scripts/touch_glyph.gd")
const Contact := preload("res://scripts/ground_contact.gd")
const Art := preload("res://scripts/eclipse_art.gd")
const RuinStage := preload("res://scripts/ruin_stage.gd")
const Combat := preload("res://scripts/combat.gd")
const EnemyScene := preload("res://scenes/enemy.tscn")
const LightBolt := preload("res://scripts/light_bolt.gd")
const MirrorCircuit := preload("res://scripts/mirror_circuit.gd")
const Flourish := preload("res://scripts/combat_flourish.gd")
const DISSOLVE := preload("res://scripts/shadow_dissolve.gdshader")
var flourish := Flourish.new()
const MOBILE_WEB_FPS := 30
const MOBILE_PARTICLE_BUDGET := 44
const ROOM_W := 960.0
const FLOOR_Y := 456.0
var echoes := preload("res://scripts/moon_echoes.gd").new()
const SAVE_FILE := "user://eclipse_chapters_v2.json"
var save_file := SAVE_FILE
const SixArts := preload("res://scripts/six_arts.gd")
const SkyCampaign := preload("res://scripts/sky_campaign.gd")
var arts: Node2D
var sky: Node2D
const TrialDirector := preload("res://scripts/trial_director.gd")
var trials: Node2D
var skill_time := 0.0
var parry_used := false
var air_jumps := 0
var burst_cooldown := 0.0
var burst_time := 0.0
var burst_facing := 1
var burst_origin := Vector2.ZERO
var burst_trace := Vector2.ZERO
var burst_hits: Array[int] = []
const Hit := preload("res://scripts/hit_geometry.gd")
const ROOMS := ["Làng Trăng", "Rừng Vọng", "Hầm Bóng", "Tháp Pha Lê", "Cổng Đêm", "Đài Quan Sát", "Người Giữ Nguyệt"]
const TIPS := ["Gặp Thợ Lưu Giữ (E) để nhận nhiệm vụ.", "Đánh quái và vượt bục đá.", "Tìm đường qua những bệ đá cổ.", "Xoay hai gương để dẫn tia sáng đến pha lê.", "Chỉ vào được khi Tháp Pha Lê đã sáng.", "Checkpoint: đứng gần đài và nhấn E.", "Phá khiên boss bằng ánh sáng. Đánh vào lúc khiên tan."]
var hero: CharacterBody2D
var body_shape: CollisionShape2D
var cam: Camera2D
var hud: Label
var hearts: Node2D
var help: Label
var chapter: Label
var light_status: Label
var dialogue: PanelContainer
var dialogue_label: Label
var crouched := false
var crouch_touch: TouchScreenButton
var touch := {"jump":false, "attack":false, "interact":false, "dash":false, "skill":false, "burst":false, "art":false,"crouch":false}
var control_art: Dictionary = {}
var pressed_controls: Dictionary = {}
var touch_clock := 0.0
var joystick: Node2D
var last_room := -1
var activated := false
var met_npc := false
var found_chest := false
var moon_dash := false
var boss_dead := false
var checkpoint := Vector2(130, 432)
var health := 5
var max_health := 5
var character := "An"
var facing := 1
var i_frames := 0.0
var attack_cooldown := 0.0
var dash_cooldown := 0.0
var counter_time := 0.0
var counter_target: Node2D
var dash_time := 0.0
var boss_shield_time := 0.0
var boss_pedestal_cooldown := 0.0
var sound: Node
var victory_panel: PanelContainer
var enemies: Array[CharacterBody2D] = []
var bolts: Array[Node2D] = []
var guardian: CharacterBody2D
var light_circuit: Node2D
var combo_step := 0
var combo_window := 0.0
var attack_buffer := 0.0
var attack_windup := 0.0
var attack_facing := 1
var strike_emphasis := 0.0
var hurt_time := 0.0
var death_time := 0.0
var shield_cooldown := 0.0
var scenery: Node2D
var notice := ""
var notice_time := 0.0
var started := false
var menu: Control
var demo_room_select: OptionButton
var current_trial := 0
# Feel First v0.2: buffered jumps, acceleration and feedback.
const RUN_ACCEL := 2050.0
const RUN_FRICTION := 2300.0
const AIR_ACCEL := 1450.0
const JUMP_SPEED := -435.0
const COYOTE_WINDOW := 0.13
const JUMP_BUFFER_WINDOW := 0.15
var coyote_clock := 0.0
var jump_buffer_clock := 0.0
var jump_held := false
var dust_clock := 0.0
var shake_time := 0.0
var slash_time := 0.0
var blade_flash := 0.0
var save_enabled := true
var vfx: Array[Dictionary] = []
var visual_clock := 0.0
var actor_anim: AnimatedSprite2D
var ground_contact: Node2D
var anim_label := ""
var motion_state := "idle"
var mobile_web := false
var effects_visible := false
var guardian_shield_visible := false



var loadout: CanvasLayer
var journey_next := 0
var sea := preload("res://scripts/sea_passage.gd").new()
var story_mode := false
var time_mode := false
var story_room := -1
var story_hero := "An"
var wicks := preload("res://scripts/wick_ritual.gd").new()
var family := preload("res://scripts/family_arms.gd").new()
var posts := preload("res://scripts/river_posts.gd").new()
var keepers := preload("res://scripts/hidden_keepers.gd").new()
var travel_partner := "An"
var journey_complete := false
var harbor_preview := false
var practice_snapshot: Dictionary = {}
var curtain: Control
var atlas: CanvasLayer

func _ready() -> void:
    mobile_web = OS.has_feature("web") and DisplayServer.is_touchscreen_available()
    if mobile_web:
        Engine.max_fps = MOBILE_WEB_FPS
    sound = Sound.new()
    add_child(sound)
    _make_stage()
    _make_hero()
    flourish.z_index = 9
    flourish.small_screen = mobile_web
    add_child(flourish)
    light_circuit = MirrorCircuit.new()
    light_circuit.position = Vector2(3 * ROOM_W, 0)
    add_child(light_circuit)
    light_circuit.completed.connect(_light_completed)
    light_circuit.hide() # Original mirror puzzle is retained in source for the legacy campaign.
    _make_ui()
    trials = TrialDirector.new()
    add_child(trials)
    arts = SixArts.new()
    add_child(arts)
    sky = SkyCampaign.new()
    add_child(sky)
    loadout = preload("res://scripts/loadout.gd").new()
    add_child(loadout)
    atlas = preload("res://scripts/world_atlas.gd").new()
    add_child(atlas)
    add_child(keepers)
    add_child(posts)
    add_child(wicks)
    _restore()
    if activated: light_circuit.restore_solved()
    scenery.plaza_chest.hide()
    # Chapter bosses are spawned when a chapter is selected.
    _update_hud()
    _menu()
    if OS.has_feature("web"):
        var params: Dictionary = JSON.parse_string(JavaScriptBridge.eval("JSON.stringify(Object.fromEntries(new URLSearchParams(location.search)))"))
        if preload("res://scripts/quick_trials.gd").enter(self,params.get("practice",""),params.get("hero","An"),params.get("thread","")=="1"):
            if params.get("profile","")=="1":
                _profile_trial()

func _profile_trial() -> void:
    await get_tree().create_timer(1.0).timeout
    var frames := Engine.get_frames_drawn()
    var start := Time.get_ticks_usec()
    var samples := []
    for i in 12:
        await get_tree().create_timer(0.5).timeout
        samples.append([Performance.get_monitor(Performance.TIME_PROCESS)*1000,
            Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000,
            Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
            Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED),
            vfx.size(), bolts.size(), Performance.get_monitor(Performance.PHYSICS_2D_ACTIVE_OBJECTS)])
    var fps := (Engine.get_frames_drawn()-frames)*1000000.0/(Time.get_ticks_usec()-start)
    print("ECLIPSE PROFILE ",JSON.stringify({"fps":fps,"samples":samples}))

func _make_stage() -> void:
    scenery = RuinStage.new()
    add_child(scenery)
    var ledges := [
        [Vector2(130, 168), Vector2(686, 172)],
        [Vector2(143, 159), Vector2(473, 138), Vector2(783, 130)],
        [Vector2(255, 144), Vector2(499, 194), Vector2(790, 127)],
        [Vector2(229, 155), Vector2(630, 179)],
        [Vector2(174, 194), Vector2(586, 133), Vector2(783, 118)],
        [Vector2(436, 179), Vector2(701, 182)],
        [Vector2(194, 135), Vector2(797, 156)]
    ]
    for r in range(7):
        var ox := float(r) * ROOM_W
        if r == 4:
            _solid(Rect2(ox, FLOOR_Y, 500, 100))
            _solid(Rect2(ox + 662, FLOOR_Y, ROOM_W - 662, 100))
        else:
            _solid(Rect2(ox, FLOOR_Y, ROOM_W, 100))
        var platforms: Array = ledges[r] if r % 2 == 0 else [Vector2(143, 159)]
        for ledge in platforms:
            _solid(Rect2(ox + ledge.x, 375, ledge.y, 25), true)
        if r == 1:
            _solid(Rect2(ox + 295, 410, 51, 46), true)
            _solid(Rect2(ox + 658, 410, 60, 46), true)
        if r == 3:
            _solid(Rect2(ox + 59, 375, 106, 25), true)
        if r in [0, 2, 4]:
            _solid(Rect2(ox + 586, 315, 115, 24), true)
    # Hard gate after room 4: collision toggled when light is activated.
    var gate := StaticBody2D.new()
    gate.name = "LightGate"
    gate.collision_layer = Combat.WORLD
    gate.collision_mask = 0
    gate.position = Vector2(ROOM_W * 5.0, 301)
    var col := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(30, 310)
    col.shape = shape
    gate.add_child(col)
    add_child(gate)
    gate.collision_layer = 0 # Chapter boundaries are handled by the trial director.

func _spawn_enemy(kind: String, x: float) -> CharacterBody2D:
    var enemy := EnemyScene.instantiate() as CharacterBody2D
    enemy.kind = kind
    var height: float = enemy.SIZES[kind].y
    enemy.position = Vector2(x, 345.0 if kind in ["bat", "mage"] else FLOOR_Y - height * 0.5)
    add_child(enemy)
    enemies.append(enemy)
    return enemy

func _solid(rect: Rect2, one_way := false) -> void:
    var b := StaticBody2D.new()
    b.collision_layer = Combat.WORLD
    b.collision_mask = 0
    b.position = rect.position + rect.size / 2
    var s := CollisionShape2D.new()
    var sh := RectangleShape2D.new()
    sh.size = rect.size
    s.shape = sh
    s.one_way_collision = one_way
    b.add_child(s)
    add_child(b)
    scenery.platform(rect,b)

func _make_hero() -> void:
    hero = CharacterBody2D.new()
    hero.position = Vector2(130, 432)
    hero.motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
    body_shape = CollisionShape2D.new()
    var sh := CapsuleShape2D.new()
    sh.radius = 12
    sh.height = 48
    body_shape.shape = sh
    hero.add_child(body_shape)
    hero.collision_layer = Combat.HERO
    hero.collision_mask = Combat.WORLD
    Combat.add_hurtbox(hero, Hit.PLAYER_BODY, Combat.HERO_HURT)
    add_child(hero)
    ground_contact = Contact.new()
    ground_contact.z_index = 3
    ground_contact.position.y = Hit.PLAYER_BODY.y * 0.5
    ground_contact.hide()
    hero.add_child(ground_contact)
    actor_anim = AnimatedSprite2D.new()
    actor_anim.offset.y = Art.HERO_CELL.y * 0.5 - Art.HERO_FOOTLINE
    actor_anim.position.y = 24.0
    actor_anim.scale = Vector2.ONE * 0.43
    actor_anim.z_index = 4
    actor_anim.sprite_frames = Art.actor_frames(false)
    hero.add_child(actor_anim)
    actor_anim.play("idle")
    cam = Camera2D.new()
    cam.zoom = Vector2(1.0, 1.0)
    cam.position_smoothing_enabled = true
    cam.position_smoothing_speed = 10.0
    cam.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
    cam.enabled = true
    cam.position = Vector2(0, -142)
    cam.limit_left = 0
    cam.limit_top = -250
    cam.limit_bottom = 600
    cam.limit_right = int(7*ROOM_W)
    hero.add_child(cam)

func _make_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    hud = _hud_label(layer, Vector2(22, 18), Vector2(312, 39), 20)
    hud.add_theme_color_override("font_color", Color("#ffe0a1"))
    hearts = HealthHearts.new()
    hearts.position = Vector2(79, 28)
    layer.add_child(hearts)
    chapter = _hud_label(layer, Vector2(558, 18), Vector2(235, 32), 19)
    chapter.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    light_status = _hud_label(layer, Vector2(558, 48), Vector2(235, 28), 14)
    light_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    help = _hud_label(layer, Vector2(22, 53), Vector2(480, 30), 15)
    help.add_theme_color_override("font_color", Color("#daebff"))
    var touchbar := Control.new()
    touchbar.set_anchors_preset(Control.PRESET_FULL_RECT)
    touchbar.mouse_filter = Control.MOUSE_FILTER_IGNORE
    layer.add_child(touchbar)
    joystick = Node2D.new()
    joystick.set_script(load("res://scripts/virtual_joystick.gd"))
    layer.add_child(joystick)
    _touch_button(touchbar, "jump", Vector2(880, 379), 34)
    _touch_button(touchbar, "attack", Vector2(805, 449), 43)
    _touch_button(touchbar, "dash", Vector2(705, 463), 33)
    _touch_button(touchbar, "skill", Vector2(898, 471), 33)
    _touch_button(touchbar, "art", Vector2(705, 354), 30)
    _touch_button(touchbar, "burst", Vector2(790, 354), 30)
    _touch_button(touchbar, "interact", Vector2(898, 299), 26)
    var touch_index := touchbar.get_child_count()
    _touch_button(touchbar, "crouch", Vector2(125, 365), 27)
    crouch_touch = touchbar.get_child(touch_index)
    joystick.reserved_button = crouch_touch
    crouch_touch.hide()
    control_art.crouch.hide()
    if OS.has_feature("web") and not mobile_web:
        touchbar.hide()
        joystick.hide()
    dialogue = PanelContainer.new()
    dialogue.position = Vector2(145,220)
    dialogue.custom_minimum_size = Vector2(670,115)
    layer.add_child(dialogue)
    dialogue_label = Label.new()
    dialogue_label.custom_minimum_size = Vector2(650,105)
    dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    dialogue_label.add_theme_font_size_override("font_size",20)
    dialogue.add_child(dialogue_label)
    dialogue.hide()
    victory_panel = PanelContainer.new()
    victory_panel.position = Vector2(278, 128)
    victory_panel.custom_minimum_size = Vector2(404, 202)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 12)
    var title := Label.new()
    title.text = "ĐÃ THẮP SÁNG THÁP TRĂNG"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 23)
    var reward := Label.new()
    reward.text = "Đã mở Nguyệt Lướt.
Tháp Trăng đã an toàn."
    reward.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    var resume := Button.new()
    resume.text = "Tiếp tục khám phá"
    resume.custom_minimum_size.y = 38.0
    resume.pressed.connect(_dismiss_victory)
    column.add_child(title)
    column.add_child(reward)
    column.add_child(resume)
    victory_panel.add_child(column)
    layer.add_child(victory_panel)
    victory_panel.hide()
    _update_hud()

func _hud_label(layer: CanvasLayer, at: Vector2, extent: Vector2, font_size: int) -> Label:
    var label := Label.new()
    label.position = at
    label.size = extent
    label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_outline_color", Color("#071633"))
    label.add_theme_constant_override("outline_size", 8)
    layer.add_child(label)
    return label

func _touch_button(parent: Control, key: String, center: Vector2, radius: float) -> void:
    var hit := TouchScreenButton.new()
    var circle := CircleShape2D.new()
    circle.radius = radius + 5
    hit.shape = circle
    hit.position = center
    hit.pressed.connect(_control_pressed.bind(key))
    hit.released.connect(_control_released.bind(key))
    parent.add_child(hit)

    var face := TouchGlyph.new()
    face.action = key
    face.radius = radius
    face.position = center - Vector2.ONE * radius
    face.size = Vector2.ONE * radius * 2
    parent.add_child(face)
    control_art[key] = face
    pressed_controls[key] = false

func _control_pressed(key: String) -> void:
    if loadout.panel.visible or atlas.overlay.visible: return
    if time_mode and sky.timeline.panel.visible: return
    if not started or death_time > 0: return
    if victory_panel.visible:
        if key == "interact": _dismiss_victory()
        return
    if dialogue.visible:
        if key == "interact": _show_dialogue(false)
        return
    touch[key] = true
    pressed_controls[key] = true
    control_art[key].sync(true, control_art[key].recovery)
    if key == "jump": jump_buffer_clock = JUMP_BUFFER_WINDOW

func _control_released(key: String) -> void:
    if key in ["jump","crouch"]: touch[key] = false
    pressed_controls[key] = false
    control_art[key].sync(false, control_art[key].recovery)

func _reset_touch() -> void:
    if is_instance_valid(joystick): joystick.release_finger()
    for key in touch:
        touch[key] = false
        pressed_controls[key] = false
        control_art[key].sync(false, 0.0)
    jump_held = false

func _refresh_touch_recovery(delta: float) -> void:
    if OS.has_feature("web") and not mobile_web: return
    touch_clock -= delta
    if touch_clock > 0.0: return
    touch_clock = 0.05
    var rune: int = loadout.quick_art()
    var rune_time: float = arts.cooldowns[rune]
    control_art.dash.sync(pressed_controls.dash, clampf(dash_cooldown / (1.4 if moon_dash else 2.8), 0.0, 1.0))
    control_art.skill.sync(pressed_controls.skill, clampf(shield_cooldown / 6.0, 0.0, 1.0))
    control_art.burst.sync(pressed_controls.burst, clampf(burst_cooldown / 5.0, 0.0, 1.0))
    control_art.art.sync(pressed_controls.art, clampf(rune_time / arts.COOLDOWNS[rune], 0.0, 1.0))

func _notification(what: int) -> void:
    if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(joystick):
        _reset_touch()
        jump_buffer_clock = 0
        attack_buffer = 0
func _menu() -> void:
    wicks.clear_scene()
    var layer := CanvasLayer.new()
    layer.layer = 10
    add_child(layer)
    menu = preload("res://scripts/journey_menu.gd").new()
    menu.game = self
    layer.add_child(menu)
    demo_room_select = menu.options
    var announcements := CanvasLayer.new()
    announcements.layer = 5
    add_child(announcements)
    curtain = preload("res://scripts/journey_curtain.gd").new()
    announcements.add_child(curtain)
    curtain.hide()
    dialogue.add_theme_stylebox_override("panel", _panel_style())
    victory_panel.add_theme_stylebox_override("panel", _panel_style())

func enter_journey(who: String) -> void:
    if story_room == 7 and sea.available(self):
        sea.board(self)
        return
    story_mode = true
    time_mode = false
    demo_room_select.select(maxi(0, story_room))
    _start(story_hero if story_room >= 0 else who)

func enter_practice(who: String) -> void:
    practice_snapshot = _progress_data().duplicate(true)
    story_mode = false
    time_mode = false
    var index := demo_room_select.get_selected_id()
    met_npc = index != 0
    if index < 3:
        trials.wins[index] = false
        trials.saved[index] = false
        trials.collected[index] = [false, false]
    else:
        sky.progress[index - 3] = sky._blank()
    _start(who)

func preview_harbor() -> void:
    practice_snapshot = _progress_data().duplicate(true)
    harbor_preview = true
    time_mode = false
    story_mode = true
    met_npc = true
    trials.wins[0] = true
    journey_complete = true
    sky.progress[3] = sky._blank()
    sky.progress[3].won = true
    sky.progress[3].guardian_down = true
    demo_room_select.select(6)
    _start(menu.chosen_hero)
    _show_dialogue(false)
    curtain.show_region("Bãi Đèn Trôi", "Đi về phía mặt trời mọc để tìm ghe của Tín")

func enter_time_coast() -> void:
    story_mode = false
    time_mode = true
    demo_room_select.select(6)
    _start("An")

func show_front_menu() -> void:
    keepers.clear_encounter()
    posts.leave()
    sea.leave_mode(self)
    harbor_preview = false
    if not practice_snapshot.is_empty():
        _apply_progress(practice_snapshot)
        practice_snapshot.clear()
    story_mode = false
    time_mode = false
    curtain.hide()
    menu.show_home()
    menu.show()

func _panel_style() -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = Color("#0b1427f0")
    style.border_color = Color("#b8a273")
    style.set_border_width_all(1)
    style.set_corner_radius_all(12)
    style.content_margin_left = 20
    style.content_margin_right = 20
    style.content_margin_top = 16
    style.content_margin_bottom = 16
    return style

func _start(who: String) -> void:
    wicks.clear_scene()
    keepers.clear_encounter()
    posts.leave()
    cam.position.y = -142
    flourish.reset()
    strike_emphasis = 0.0
    vfx.clear()
    _set_crouch(false,true)
    _set_actor(who)
    current_trial = demo_room_select.get_selected_id() if is_instance_valid(demo_room_select) else 0
    last_room = -1
    started = true
    victory_panel.hide()
    menu.hide()
    _reset_touch()
    joystick.accept_touch = true
    if current_trial >= 3:
        trials.suspend()
        sky.begin(current_trial - 3)
    else:
        sky.stop()
        trials.begin(current_trial)
        arts.reset()
    if story_mode:
        notice_time = 0.0
        story_room = current_trial
        story_hero = character
        curtain.show_region(atlas.Atlas.NAMES[story_room], curtain.VERSES[story_room])
        _persist()
    crouch_touch.visible = time_mode
    control_art.crouch.visible = time_mode
    _update_hud()
    if OS.has_feature("web") and "--eclipse-render-probe" in OS.get_cmdline_user_args():
        _measure_browser_render_rate()

func _set_actor(who: String) -> void:
    character = who
    actor_anim.sprite_frames = Art.archer_frames() if who == "Linh" else Art.actor_frames(who == "Kha")
    actor_anim.offset.y = Art.HERO_CELL.y * 0.5 - Art.HERO_FOOTLINE
    actor_anim.play("idle")
    anim_label = "idle"

func crew_available() -> bool:
    return sea.chain_cut and (sea.active or echo_active())

func swap_archer() -> bool:
    if not crew_available() or not started or dialogue.visible or victory_panel.visible or death_time > 0 or get_tree().paused: return false
    if character == "Linh": _set_actor(travel_partner)
    else:
        travel_partner = character
        _set_actor("Linh")
    story_hero = character
    attack_windup = 0
    attack_buffer = 0
    burst_time = 0
    skill_time = 0
    slash_time = 0
    arts.grapple_time = 0
    _update_hud()
    _persist()
    _say("Linh · J bắn cung · L kéo dây · Q bắn Tam Vũ" if character == "Linh" else character + " nhận ca",4)
    return true

func _arrow(motion: Vector2, amount: int) -> void:
    if sea.quiver and not hero.is_on_floor(): amount += 1
    var shot := spawn_bolt(hero.position+Vector2(0,-8),motion,true,amount)
    shot.arrow = true

func _measure_browser_render_rate() -> void:
    var started_at := Time.get_ticks_msec()
    var drawn_at_start := Engine.get_frames_drawn()
    get_tree().create_timer(2.2).timeout.connect(func():
        var elapsed := (Time.get_ticks_msec() - started_at) / 1000.0
        var fps := (Engine.get_frames_drawn() - drawn_at_start) / elapsed
        var viewport_size := get_viewport().get_texture().get_size()
        print("ECLIPSE RENDER PROBE: %.1f FPS, cap %d, viewport %dx%d" % [
            fps, Engine.max_fps, int(viewport_size.x), int(viewport_size.y)
        ])
    )

func _input(event:InputEvent) -> void:
    if not is_instance_valid(dialogue): return
    if time_mode and sky.timeline.panel.visible:
        if event.is_action_pressed("ui_cancel"): sky.timeline.close()
        return
    if event.is_action_pressed("ui_cancel"):
        if dialogue.visible: _show_dialogue(false)
        elif victory_panel.visible: _dismiss_victory()
        elif started: loadout.open(0)
    if not started: return
    if victory_panel.visible:
        if event is InputEventKey and event.pressed and event.keycode == KEY_E: _dismiss_victory()
        return
    if event is InputEventKey and event.pressed and not event.echo:
        if not dialogue.visible and event.keycode in [KEY_SPACE, KEY_W, KEY_UP]:
            jump_buffer_clock = JUMP_BUFFER_WINDOW
        match event.keycode:
            KEY_E: _interact()
            KEY_G: wicks.cast()
            KEY_Z: family.cast(self,0)
            KEY_X: family.cast(self,1)
            KEY_H: posts.use_tool()
            KEY_T: swap_archer()
            KEY_J: _request_attack()
            KEY_K: _dash()
            KEY_R: _respawn()
            KEY_L: _skill()
            KEY_Q: _signature()
            KEY_V: sky.timeline.cast()
            KEY_F: arts.cast(loadout.quick_art())
            KEY_1: arts.cast(0)
            KEY_2: arts.cast(1)
            KEY_3: arts.cast(2)
            KEY_4: arts.cast(3)
            KEY_5: arts.cast(4)
            KEY_6: arts.cast(5)

func _set_crouch(low: bool, force := false) -> void:
    if crouched == low: return
    if not low and crouched and started and time_mode and not force:
        var rect := RectangleShape2D.new()
        rect.size = Vector2(21,19)
        var query := PhysicsShapeQueryParameters2D.new()
        query.shape = rect
        query.transform = Transform2D(0.0,hero.position+Vector2(0,-14))
        query.collision_mask = Combat.WORLD
        if not get_world_2d().direct_space_state.intersect_shape(query,1).is_empty(): return
    crouched = low
    body_shape.shape.height = 28 if low else 48
    body_shape.position.y = 10 if low else 0
    actor_anim.scale.y = 0.28 if low else 0.43
    var hurt: CollisionShape2D = hero.get_node("Hurtbox").get_child(0)
    hurt.shape.size.y = 26 if low else Hit.PLAYER_BODY.y
    hurt.position.y = 10 if low else 0

func _physics_process(delta:float) -> void:
    if time_mode and sky.timeline.panel.visible: return
    if not started or dialogue.visible or victory_panel.visible or loadout.panel.visible: return
    keepers.tick()
    posts.tick(delta)
    family.tick(delta)
    counter_time=maxf(0,counter_time-delta)
    wicks.tick(delta)
    flourish.tick(delta)
    visual_clock += delta
    burst_cooldown = maxf(0, burst_cooldown - delta)
    burst_time = maxf(0, burst_time - delta)
    if burst_time > 0 and character == "An": _signature_hits()
    if death_time > 0:
        ground_contact.hide()
        death_time = maxf(0, death_time - delta)
        _tick_vfx(delta)
        _refresh_effects()
        if death_time <= 0: _respawn()
        return
    arts.tick(delta)
    if notice_time > 0:
        notice_time = maxf(0, notice_time - delta)
        if notice_time <= 0: help.text = ""
    attack_cooldown = maxf(0, attack_cooldown-delta)
    dash_cooldown = maxf(0, dash_cooldown-delta)
    i_frames = maxf(0, i_frames-delta)
    slash_time = maxf(0, slash_time-delta)
    blade_flash = maxf(0, blade_flash-delta)
    strike_emphasis = maxf(0, strike_emphasis - delta)
    shake_time = maxf(0, shake_time-delta)
    boss_shield_time = maxf(0, boss_shield_time-delta)
    boss_pedestal_cooldown = maxf(0, boss_pedestal_cooldown-delta)
    jump_buffer_clock = maxf(0, jump_buffer_clock-delta)
    _tick_vfx(delta)
    combo_window = maxf(0, combo_window - delta)
    hurt_time = maxf(0, hurt_time - delta)
    shield_cooldown = maxf(0, shield_cooldown - delta)
    skill_time = maxf(0, skill_time - delta)
    # Sample a tap before advancing the swing, on the same tick as keyboard J.
    if touch.attack:
        touch.attack = false
        _request_attack()
    if attack_buffer > 0 and attack_cooldown <= 0:
        _attack()
    else:
        attack_buffer = maxf(0, attack_buffer - delta)
    if attack_windup > 0:
        attack_windup -= delta
        if attack_windup <= 0: _resolve_attack()
    var grounded_before := hero.is_on_floor()
    if time_mode:
        _set_crouch((grounded_before or crouched) and (touch.crouch or Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S)))
    if grounded_before:
        coyote_clock = COYOTE_WINDOW
        air_jumps = 1 if trials.routes.air_step_unlocked else 0
    else:
        coyote_clock = maxf(0, coyote_clock-delta)
    var current_jump := bool(touch["jump"]) or Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)
    if current_jump and not jump_held:
        jump_buffer_clock = JUMP_BUFFER_WINDOW
    jump_held = current_jump
    var dx := 0.0
    dx = float(int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)))
    if joystick != null and absf(joystick.axis.x) > 0.02:
        dx = joystick.axis.x
    if absf(dx) > 0.18 and dash_time <= 0: facing = int(sign(dx))
    # A strong first impulse prevents the sluggish feel when changing direction.
    var target_speed := dx * (106.0 if crouched else (215.0 if character == "Kha" else 255.0))
    var accel := RUN_ACCEL if grounded_before else AIR_ACCEL
    var turn_boost := 1.55 if absf(dx)>0.2 and hero.velocity.x * dx < 0.0 else 1.0
    hero.velocity.x = move_toward(hero.velocity.x, target_speed, (accel * turn_boost if absf(dx)>0.12 else RUN_FRICTION) * delta)
    if time_mode: sky.timeline.update_drop(crouched)
    if crouched: jump_buffer_clock = 0
    if jump_buffer_clock > 0 and coyote_clock > 0:
        hero.velocity.y = JUMP_SPEED
        jump_buffer_clock = 0.0
        coyote_clock = 0.0
        flourish.play(Flourish.WIND, hero.position + Vector2(0,18), facing, 110)
        _burst(hero.position + Vector2(0,22), Color("#d7f3d6"), 9, 95.0)
    elif jump_buffer_clock > 0 and not grounded_before and air_jumps > 0:
        air_jumps -= 1
        hero.velocity.y = JUMP_SPEED
        jump_buffer_clock = 0
        sound.play_cue("dash", 1.3)
        flourish.play(Flourish.WIND, hero.position + Vector2(0, 17), facing, 142)
        _burst(hero.position + Vector2(0, 22), Color("#a8efda"), 14, 165)
    if dash_time > 0:
        dash_time = maxf(0, dash_time-delta)
        hero.velocity.x = 565.0 * facing
        hero.velocity.y *= 0.78
    if not current_jump and hero.velocity.y < -185 and arts.rise_time <= 0 and arts.grapple_time <= 0:
        hero.velocity.y = maxf(hero.velocity.y, -185.0)
    hero.velocity.y += (760.0 if hero.velocity.y < 0 else 1370.0) * delta
    var previous_vy := hero.velocity.y
    arts.before_move()
    hero.move_and_slide()
    arts.after_move()
    ground_contact.visible = hero.is_on_floor()
    if not grounded_before and hero.is_on_floor() and previous_vy > 180:
        ground_contact.compression = 1.0
        flourish.play(Flourish.WIND, hero.position + Vector2(0, 19), facing, clampf(previous_vy * 0.19, 64, 130))
        _burst(hero.position + Vector2(0,20), Color("#a8bec0"), 12, 120.0)
    if ground_contact.visible and ground_contact.compression > 0:
        ground_contact.compression = maxf(0, ground_contact.compression - delta * 6.5)
        ground_contact.queue_redraw()
    dust_clock -= delta
    if hero.is_on_floor() and absf(hero.velocity.x) > 95 and dust_clock <= 0:
        dust_clock = 0.09
        _burst(hero.position + Vector2(-facing*11,20), Color("#9bb6b6"), 2, 38.0)
    motion_state = _select_motion_state()
    _update_character_animation()
    if touch["dash"]:
        touch["dash"] = false
        _dash()
    if touch["skill"]:
        touch["skill"] = false
        _skill()
    if touch["art"]:
        touch["art"] = false
        arts.cast(loadout.quick_art())
    if touch["burst"]:
        touch["burst"] = false
        _signature()
    if touch["interact"]:
        touch["interact"] = false
        _interact()
    if sky.active:
        sky.tick(delta)
    else:
        trials.tick(delta)
        hero.position.x = clampf(hero.position.x,25,7*ROOM_W-28)
        hero.position.y = maxf(hero.position.y, -225)
    var fall_limit := 895 if sky.in_tide_vault(hero.position) else (830 if time_mode else 620)
    if trials.active and is_instance_valid(trials.routes.survey) and trials.routes.survey.below: fall_limit = 1040
    if trials.active and is_instance_valid(trials.routes.mud_bells) and trials.routes.mud_bells.inside: fall_limit = 1050
    if hero.position.y > fall_limit: _respawn()
    var room := mini(6, int(hero.position.x/ROOM_W))
    if room != last_room:
        last_room = room
        _update_hud()
    for idx in range(enemies.size() - 1, -1, -1):
        var enemy := enemies[idx]
        if not is_instance_valid(enemy):
            enemies.remove_at(idx)
        elif absf(enemy.position.x - hero.position.x) < ROOM_W or enemy.state == "dead":
            enemy.step(delta * enemy_time_factor(enemy.position), self)
    for idx in range(bolts.size() - 1, -1, -1):
        var bolt := bolts[idx]
        if not is_instance_valid(bolt):
            bolts.remove_at(idx)
        else:
            bolt.step(delta * (1.0 if bolt.friendly else enemy_time_factor(bolt.position)), self)
    light_circuit.set_player_position(hero.position)
    if not sky.active: scenery.update_camera(cam.get_screen_center_position().x, activated)
    if activated:
        var gate := get_node_or_null("LightGate")
        if gate != null: gate.queue_free()
    var leading := clampf(hero.velocity.x * 0.16, -46.0, 46.0)
    cam.position.x = lerpf(cam.position.x, leading, 1.0 - exp(-delta * 4.8))
    cam.offset = Vector2(sin(visual_clock * 88.0), cos(visual_clock * 82.0)) * minf(1.6, shake_time * 12) if shake_time > 0 else Vector2.ZERO
    _refresh_touch_recovery(delta)
    _refresh_effects()

func _snap_view() -> void:
    cam.position.x = 0.0
    cam.offset = Vector2.ZERO
    ground_contact.hide()
    ground_contact.compression = 0.0
    hero.reset_physics_interpolation()
    cam.reset_smoothing()
    cam.force_update_scroll()

func _refresh_effects() -> void:
    var shield := is_instance_valid(guardian) and not boss_dead and boss_shield_time <= 0 and last_room >= 5
    var dynamic := not vfx.is_empty() or i_frames > 0 or skill_time > 0 or burst_time > 0 or (blade_flash > 0 and character == "An")
    if dynamic or effects_visible or shield != guardian_shield_visible:
        effects_visible = dynamic
        guardian_shield_visible = shield
        queue_redraw()

func _update_character_animation() -> void:
    var candidate := motion_state
    var basic_swing: bool = motion_state == "attack" and slash_time > 0 and burst_time <= 0 and skill_time <= 0 and arts.cast_clock <= 0
    var pose := 0
    if basic_swing:
        candidate = "attack_%d" % combo_step if character == "An" else "staff_cast"
        pose = 0 if attack_windup > 0 else (1 if blade_flash > 0.055 or strike_emphasis > 0 else 2)
        if character != "An" and attack_windup <= 0:
            pose = 1 if slash_time > 0.17 else 2
        actor_anim.animation = candidate
        actor_anim.pause()
        if actor_anim.frame != pose: actor_anim.set_frame_and_progress(pose, 0)
        anim_label = candidate
    if anim_label != candidate:
        anim_label = candidate
        actor_anim.play(candidate)
    actor_anim.flip_h = (arts.cast_facing if arts.cast_clock > 0 else (burst_facing if burst_time > 0 else (attack_facing if motion_state == "attack" else facing))) < 0
    actor_anim.modulate = Color("#ffb5ab") if hurt_time > 0 else Color.WHITE
    actor_anim.speed_scale = clampf(absf(hero.velocity.x) / 210.0, 0.46, 1.28) if motion_state == "run" else 1.0
    var squeeze: float = ground_contact.compression if hero.is_on_floor() and motion_state in ["idle", "run"] else 0.0
    actor_anim.scale = Vector2(0.43 * (1.0 + squeeze * 0.08), (0.28 if crouched else 0.43) * (1.0 - squeeze * 0.12))
    # Compress around the boot line and transfer weight across it; collision stays on the body.
    var shift := 0.0
    if basic_swing:
        var release := (5.0 + combo_step * 1.5) if character == "An" else 4.5
        shift = (-3.0 if pose == 0 else (release if pose == 1 else 0.0)) * attack_facing
        if pose == 0: actor_anim.scale *= Vector2(1.04, 0.95)
        if pose == 1: actor_anim.scale *= Vector2(1.05, 0.99)
    actor_anim.position = Vector2(shift, Hit.PLAYER_BODY.y * 0.5)
    if character == "Linh" and motion_state == "run": actor_anim.position.y -= absf(sin(visual_clock*13))*2.6
    actor_anim.rotation = -0.065 * facing if motion_state == "dash" and not hero.is_on_floor() else 0.0

func _select_motion_state() -> String:
    if hurt_time > 0.0: return "hurt"
    if arts.cast_clock > 0: return "dash" if arts.selected in [0, 2] else ("jump" if arts.selected in [1, 5] else ("attack" if character == "Kha" else "dash"))
    if burst_time > 0: return "attack" if character == "Kha" else "dash"
    if skill_time > 0: return "attack" if character == "Kha" else "dash"
    if dash_time > 0.0: return "dash"
    if slash_time > 0.0: return "attack"
    if not hero.is_on_floor():
        return "jump" if hero.velocity.y < 0.0 else "fall"
    if absf(hero.velocity.x) > 25.0: return "run"
    return "idle"

func _burst(origin:Vector2, color:Color, count:int, speed:float) -> void:
    var emitted := mini(count, 10) if mobile_web else count
    for i in range(emitted):
        var angle := (float(i) + randf_range(0.12, 0.88)) * PI / emitted + PI
        var direction := Vector2(cos(angle),sin(angle))
        var lifetime := randf_range(0.23, 0.48)
        vfx.append({"p":origin, "v":direction*speed*randf_range(0.45,1.2), "life":lifetime, "duration":lifetime,
            "color":color, "dust":speed < 130, "seed":randf_range(-PI,PI)})
    var budget := MOBILE_PARTICLE_BUDGET if mobile_web else 100
    if vfx.size() > budget:
        vfx = vfx.slice(vfx.size() - budget)
    _refresh_effects()

func _tick_vfx(delta:float) -> void:
    for i in range(vfx.size()-1,-1,-1):
        var particle:Dictionary = vfx[i]
        particle["life"] = float(particle["life"])-delta
        particle["p"] = Vector2(particle["p"]) + Vector2(particle["v"])*delta
        particle["v"] = Vector2(particle["v"])*exp(-delta * 3.8) + Vector2.DOWN * (90 if particle["dust"] else 132) * delta
        if float(particle["life"])<=0:
            vfx.remove_at(i)
        else:
            vfx[i] = particle

func spawn_bolt(origin: Vector2, motion: Vector2, allied: bool, amount: int) -> Node2D:
    var bolt := LightBolt.new()
    bolt.position = origin
    bolt.velocity = motion
    bolt.friendly = allied
    bolt.damage = amount
    bolt.z_index = 6
    add_child(bolt)
    bolts.append(bolt)
    return bolt

func enemy_feedback(foe: Node2D, slain: bool, point: Vector2, radius: float) -> void:
    var forward := 1 if foe.position.x >= hero.position.x else -1
    var at := point if point.is_finite() else foe.position - Vector2(forward * radius * 0.56, 2)
    shake_time = 0.09
    flourish.play(Flourish.CONTACT, at, forward, 82.0)
    foe.impact_direction = forward
    if slain:
        flourish.play(Flourish.ASH, foe.position - Vector2(0, 8), forward, clampf(radius * 3.8, 98, 188))
        var ink := ShaderMaterial.new()
        ink.shader = DISSOLVE
        foe.sprite.material = ink
        foe.create_tween().tween_method(func(value: float): ink.set_shader_parameter("dissolve", value), 0.0, 1.0, 0.35)

func emit_impact(at: Vector2, color: Color) -> void:
    shake_time = 0.10
    _burst(at, color, 11, 135.0)

func show_damage(origin: Vector2, amount: int) -> void:
    var value := Label.new()
    value.text = str(amount)
    value.position = origin + Vector2(-6, -42)
    value.z_index = 7
    value.add_theme_font_size_override("font_size", 18)
    value.add_theme_color_override("font_color", Color("#ffe399"))
    value.add_theme_constant_override("outline_size", 6)
    add_child(value)
    var drift := value.create_tween().set_parallel()
    drift.tween_property(value, "position:y", value.position.y - 24, 0.42)
    drift.tween_property(value, "modulate:a", 0.0, 0.42).set_delay(0.14)
    drift.chain().tween_callback(value.queue_free)

func enemy_strike(area: Rect2, origin: Vector2, duelist: Node2D=null) -> bool:
    var space := get_world_2d().direct_space_state
    if not Combat.overlapping(space, area, Combat.HERO_HURT).is_empty() and Combat.ray(space, origin, hero.position, Combat.WORLD).is_empty():
        if duelist!=null and character=="An" and dash_time>0 and skill_time<=0:
            counter_target=duelist
            counter_time=0.78
            var ghost:=Sprite2D.new()
            ghost.texture=actor_anim.sprite_frames.get_frame_texture(actor_anim.animation,actor_anim.frame)
            ghost.transform=actor_anim.global_transform
            ghost.flip_h=actor_anim.flip_h
            ghost.offset=actor_anim.offset
            ghost.modulate=Color("#acffe7bb")
            ghost.z_index=4
            add_child(ghost)
            var fade:=ghost.create_tween()
            fade.tween_property(ghost,"modulate:a",0.0,0.42)
            fade.tween_callback(ghost.queue_free)
            sound.play_cue("light",1.35)
            _say("Sát lưỡi · Đánh để phản kích",0.78)
            return true
        damage_player(1, origin.x)
        return true
    return false

func enemy_time_factor(at: Vector2) -> float:
    return sky.timeline.slow_factor(at) if time_mode else 1.0

func damage_player(amount: int, from_x: float) -> void:
    if character == "An" and skill_time > 0 and not parry_used:
        parry_used = true
        sound.play_cue("contact", 1.5)
        shield_cooldown = 2.2
        _burst(hero.position, Color("#ebfaff"), 24, 230)
        _say("PHẢN ĐÒN · Nguyệt Kiếm!", 1.2)
        _skill_damage(155, 3)
        return
    if i_frames > 0 or dash_time > 0 or dialogue.visible: return
    if time_mode and sky.timeline.block_hit(): return
    health -= amount
    sound.play_cue("hurt")
    i_frames = 0.92
    hurt_time = 0.21
    hero.velocity.x = 220.0 * (1.0 if hero.position.x >= from_x else -1.0)
    shake_time = 0.17
    _burst(hero.position, Color("#ff9484"), 10, 145)
    if health <= 0:
        health = 0
        death_time = 0.55
        _reset_touch()
        actor_anim.play("death")
    _update_hud()

func _respawn() -> void:
    wicks.clear_scene()
    keepers.clear_encounter()
    posts.leave()
    _set_crouch(false,true)
    health = max_health
    death_time = 0
    hurt_time = 0
    if trials.active and is_instance_valid(trials.routes.survey):
        trials.routes.survey.below = false
        cam.position.y = -142
        cam.limit_bottom = 600
    if trials.active and is_instance_valid(trials.routes.mud_bells) and trials.routes.mud_bells.inside:
        trials.routes.mud_bells.reset_room()
    hero.position = checkpoint
    hero.velocity = Vector2.ZERO
    i_frames = 1.0
    dash_time = 0.0
    coyote_clock = 0.0
    attack_windup = 0.0
    strike_emphasis = 0.0
    slash_time = 0.0
    burst_time = 0
    burst_hits.clear()
    attack_buffer = 0.0
    attack_cooldown = 0.0
    combo_step = 0
    combo_window = 0.0
    counter_time = 0.0
    counter_target = null
    jump_buffer_clock = 0.0
    for bolt in bolts:
        if is_instance_valid(bolt): bolt.queue_free()
    bolts.clear()
    _snap_view()
    if sky.active:
        if time_mode: sky.timeline.reset_chain()
        sky.respawn()
    elif is_instance_valid(trials):
        trials.respawn()
        arts.reset()
    _say("Hồi sinh tại điểm lưu gần nhất.", 2)

func _request_attack() -> void:
    if not started or dialogue.visible or death_time > 0 or get_tree().paused or victory_panel.visible: return
    attack_buffer = 0.17

func _attack() -> void:
    attack_buffer = 0.0
    strike_emphasis = 0.0
    attack_facing = facing
    if counter_time>0 and is_instance_valid(counter_target) and character=="An":
        attack_facing=1 if counter_target.position.x>=hero.position.x else -1
        facing=attack_facing
    combo_step = (combo_step % 3) + 1 if combo_window > 0 and character == "An" else 1
    combo_window = 0.61
    attack_cooldown = ATTACK_CYCLE[combo_step - 1] if character == "An" else 0.46
    attack_windup = ATTACK_WINDUP[combo_step - 1] if character == "An" else 0.115
    var pattern:=family.index(self)
    if pattern>=0: attack_cooldown *= family.RECOVERY[pattern]
    else: attack_cooldown *= loadout.ATTACK_RECOVERY[loadout.active_weapon()]
    slash_time = attack_cooldown - 0.03

func _resolve_attack() -> void:
    var pattern:=family.index(self)
    var bonus: int=family.DAMAGE[pattern] if pattern>=0 else loadout.damage_bonus(loadout.active_weapon())
    var wind:=1.15 if posts.inherits_sample(9) else 1.0
    var airborne:=1 if posts.inherits_sample(13) and not hero.is_on_floor() else 0
    if character == "Linh":
        sound.play_cue("cast",1.32)
        var speed: float=830.0*(family.SPEED[pattern] if pattern>=0 else 1.0)
        _arrow(Vector2(wind*speed*attack_facing,0),2+(bonus if pattern>=0 else 0)+airborne)
        if pattern==1: _arrow(Vector2(speed*attack_facing,-85),1)
        return
    sound.play_cue("cast" if character == "Kha" else "slash", 1 + (combo_step - 1) * 0.08)
    if character == "Kha":
        flourish.play(Flourish.CAST, hero.position, attack_facing, 42.0)
        var equipped: int = loadout.active_weapon()
        var direction := Vector2(loadout.BOLT_SPEED[equipped] * attack_facing, 0)
        if pattern>=0: direction=Vector2(570*family.SPEED[pattern]*attack_facing,0)
        direction*=wind
        if pattern==1 or (pattern<0 and equipped == 4):
            for slope in [-0.085, 0.085]:
                spawn_bolt(hero.position, direction.rotated(slope), true, 1 + bonus + airborne)
        else:
            spawn_bolt(hero.position, direction, true, 1 + bonus + airborne)
        return
    blade_flash = 0.11 if combo_step < 3 else 0.16
    var reach := Hit.attack_hitbox(hero.position, attack_facing, false)
    var extra: int = family.REACH[pattern] if pattern>=0 else loadout.EXTRA_MELEE[loadout.active_weapon()]
    reach = reach.grow_individual(extra if attack_facing < 0 else 0, 0, extra if attack_facing > 0 else 0, 0)
    if combo_step == 2:
        reach = reach.grow_individual(0, 15, 0, 0)
    elif combo_step == 3:
        var extension := 14.0
        reach = reach.grow_individual(extension if attack_facing < 0 else 0, 1, extension if attack_facing > 0 else 0, 5)
    var tilt: float = [0.10, -0.34, 0.23][combo_step - 1]
    flourish.play(Flourish.SWEEP, reach.get_center() + Vector2.UP * 6, attack_facing, reach.size.x, tilt)
    var space := get_world_2d().direct_space_state
    var landed := false
    var counter_landed := false
    for hit in Combat.overlapping(space, reach, Combat.HOSTILE_HURT):
        var area: Area2D = hit.collider
        var shape: CollisionShape2D = area.get_child(0)
        var box: RectangleShape2D = shape.shape
        var size := box.size * shape.global_scale.abs()
        var overlap := reach.intersection(Rect2(shape.global_position - size * 0.5, size))
        if not overlap.has_area(): continue
        var point := Vector2(overlap.position.x if attack_facing > 0 else overlap.end.x,
            clampf(hero.position.y, overlap.position.y, overlap.end.y))
        if not Combat.ray(space, hero.position, point, Combat.WORLD).is_empty(): continue
        var foe: CharacterBody2D = area.get_parent()
        var hp_before: int = foe.hp
        var counter:=counter_time>0 and foe==counter_target
        foe.take_hit((2 if counter else 0) + (2 if combo_step == 3 else 1) + bonus + airborne, self, point)
        var damaged: bool = foe.hp < hp_before
        if counter and damaged:
            counter_time = 0.0
            counter_target = null
            _burst(point,Color("#adffe4"),17,175)
        landed = landed or damaged
        counter_landed = counter_landed or (counter and damaged)
    if landed:
        # Accent confirmed hits only; keep simulation and input timing unchanged.
        strike_emphasis = 0.18 if counter_landed else (0.145 if combo_step == 3 else 0.102)
        shake_time = maxf(shake_time, 0.15 if counter_landed else (0.12 if combo_step == 3 else 0.09))
        sound.play_cue("contact", 0.72 if counter_landed else (0.81 if combo_step == 3 else 1.05))

func _skill() -> void:
    if not started or dialogue.visible or shield_cooldown > 0 or death_time > 0: return
    if character == "Linh":
        var anchor: Vector2 = sky.nearest_anchor(hero.position) if sky.active else Vector2.INF
        var target := anchor + Vector2(0,24)
        if anchor == Vector2.INF:
            var gap := 320.0
            for foe in enemies:
                if not is_instance_valid(foe) or foe.state == "dead": continue
                var offset := foe.position - hero.position
                if facing*offset.x <= 0 or offset.length() >= gap: continue
                if not Combat.ray(get_world_2d().direct_space_state,hero.position,foe.position,Combat.WORLD).is_empty(): continue
                gap = offset.length()
                target = foe.position - offset.normalized()*55
        if target == Vector2.INF:
            _say("Dây cứu hộ · Quay về phía đối thủ hoặc lại gần một vòng neo",2)
            return
        if sea.active and sea.in_port and is_instance_valid(sea.port) and wicks.wake_open and anchor==sea.port.to_global(sea.port.MAST):
            sea.port.hull_hooked=true
        arts.grapple_target = target
        arts.grapple_time = 0.8
        arts.vfx.begin(2,hero.position,facing,target)
        shield_cooldown = 2.2
        i_frames = maxf(i_frames,0.23)
        sound.play_cue("dash",1.35)
        return
    shield_cooldown = 4.5 if echo_active() and echoes.known("mage") else 6.0
    skill_time = 0.46
    attack_facing = facing
    anim_label = ""
    parry_used = false
    sound.play_cue("light")
    if character == "Kha":
        health = mini(max_health, health + 1)
        attack_facing = facing
        _skill_damage(145, 2)
        spawn_bolt(hero.position + Vector2(facing * 18, -8), Vector2(470 * facing, 0), true, 2)
        _burst(hero.position, Color("#b1ffdf"), 21, 155)
        _say("Kha · Hồi quang — hồi 1 tim / xung lực", 1.2)
    else:
        _burst(hero.position, Color("#92e9ff"), 16, 140)
        _say("An · Nguyệt Kính — L đúng lúc để phản đòn", 1.2)
    _update_hud()

func _skill_damage(radius: float, amount: int) -> void:
    var space := get_world_2d().direct_space_state
    for foe in enemies:
        if not is_instance_valid(foe) or foe.state == "dead": continue
        if foe.position.distance_to(hero.position) < radius and Combat.ray(space, hero.position, foe.position, Combat.WORLD).is_empty():
            foe.take_hit(amount, self)

func _signature() -> void:
    if not started or dialogue.visible or victory_panel.visible or death_time > 0 or burst_cooldown > 0: return
    burst_cooldown = maxf(3.0, 5.0 - trials.routes.claimed.count(true) * 0.6)
    if echo_active():
        burst_cooldown = maxf(1.6, burst_cooldown - 0.12 * echoes.trophies.size() - (0.7 if echoes.known("golem") else 0.0))
    if (echo_active() or sea.active) and 1 in keepers.trophies: burst_cooldown = maxf(1.2,burst_cooldown-0.5)
    burst_time = 0.38
    burst_facing = facing
    burst_origin = hero.position
    burst_trace = hero.position
    burst_hits.clear()
    attack_windup = 0
    attack_buffer = 0
    slash_time = 0
    anim_label = ""
    trials.routes.resonate(hero.position)
    if character == "Linh":
        for angle in [-0.15,0.0,0.15]:
            _arrow(Vector2(facing*850,0).rotated(angle),2)
        sound.play_cue("cast",1.2)
        _say("Linh · Tam Vũ",1.5)
    elif character == "An":
        sound.play_cue("slash", 0.75)
        _signature_hits()
        flourish.play(Flourish.SWEEP, hero.position + Vector2(facing * 67, -9), facing, 160)
        _burst(hero.position, Color("#bdefff"), 24, 240)
        _say("An · NGUYỆT TRẢM — chém quét ba sát thương", 1.4)
    else:
        # Sweep the full capsule along the path. Blink never crosses a solid wall.
        var motion := Vector2(facing * 155, 0)
        var collision := hero.move_and_collide(motion)
        burst_trace = hero.position
        if collision: emit_impact(collision.get_position(), Color("#c0c9ff"))
        i_frames = maxf(i_frames, 0.22)
        sound.play_cue("dash", 1.1)
        for angle in [-0.16, 0.0, 0.16]:
            spawn_bolt(hero.position, Vector2(500 * facing, 0).rotated(angle), true, 1)
        _burst(burst_origin, Color("#d4bbff"), 16, 190)
        _burst(hero.position, Color("#c3f3f0"), 16, 190)
        _say("Kha · TINH BỘ — dịch chuyển / ba tia sáng", 1.4)
    if has_boss_gift(6): echo_heal()
    if family.index(self)>=0: family.echo(self)
    else: _weapon_echo()
    _update_hud()
    _refresh_effects()
    print("ECLIPSE SIGNATURE: " + character)

func _signature_hits() -> void:
    var area := Rect2(hero.position + Vector2(-22 if burst_facing > 0 else -150, -72), Vector2(172, 140))
    var space := get_world_2d().direct_space_state
    for hit in Combat.overlapping(space, area, Combat.HOSTILE_HURT):
        var foe: CharacterBody2D = hit.collider.get_parent()
        if not is_instance_valid(foe) or foe.state == "dead" or foe.get_instance_id() in burst_hits: continue
        if not Combat.ray(space, hero.position, foe.position, Combat.WORLD).is_empty(): continue
        burst_hits.append(foe.get_instance_id())
        foe.take_hit(3, self)
        sound.play_cue("contact", 0.85)

func guardian_defeated() -> void:
    boss_dead = true
    moon_dash = true
    _persist()
    sound.play_cue("victory")
    _say("Thủ Hộ Tháp Trăng đã gục ngã. Bạn đã mở kỹ năng Nguyệt Lướt!", 12)
    var ending := create_tween()
    ending.tween_interval(0.68)
    ending.tween_callback(_show_victory)

func _show_victory() -> void:
    victory_panel.show()
    arts.layer.hide()
    joystick.accept_touch = false
    _reset_touch()

func _dismiss_victory() -> void:
    victory_panel.hide()
    arts.layer.show()
    joystick.accept_touch = true
    _reset_touch()

func guardian_enraged() -> void:
    boss_shield_time = 0.0
    boss_pedestal_cooldown = 1.45
    emit_impact(guardian.position, Color("#d796ff"))
    sound.play_cue("phase")
    _say("Pha hai · Khi trụ sáng nạp lại, phá khiên. Né ba luồng đạn!", 4.2)


func _dash() -> void:
    if not started or dash_cooldown > 0 or dialogue.visible or death_time > 0: return
    dash_cooldown=1.4 if moon_dash else 2.8
    if echo_active() and echoes.known("wolf"):
        dash_cooldown *= 0.75
        trials.routes.try_open_loft(hero.position)
    if has_boss_gift(8): i_frames = maxf(i_frames,0.36)
    if has_boss_gift(1): _skill_damage(100, 1)
    dash_time=0.18 if moon_dash else 0.13
    if attack_windup > 0:
        attack_windup = 0
        slash_time = 0
    sound.play_cue("dash")
    _burst(hero.position+Vector2(-facing*15,5),Color("#94e9e2"),14,155)
    _say("Moon Dash!" if moon_dash else "Lướt ngắn",0.45)

func _show_dialogue(open: bool) -> void:
    dialogue.visible = open
    joystick.accept_touch = not open
    _reset_touch()
    jump_buffer_clock = 0
    attack_buffer = 0

func _interact() -> void:
    if not started or death_time > 0: return
    if dialogue.visible:
        _show_dialogue(false)
        return
    if wicks.answer_lamp(): return
    if posts.interact() or keepers.interact(): return
    if story_mode and not sky.active and trials.active:
        var local_x := hero.position.x-current_trial*1920
        if current_trial > 0 and absf(local_x-95) < 58 and hero.position.y > 374:
            cross_story_gate(-1)
            return
        if absf(local_x-1810) < 58 and hero.position.y > 374:
            if trials.wins[current_trial]: cross_story_gate(1)
            else: _say("Cổng còn khóa · đánh bại người canh giữ",3)
            return
    if sky.active:
        sky.interact()
        return
    if is_instance_valid(trials) and trials.active:
        if not trials.interact(): _say("E gần pha lê / trụ lưu · nhảy để tìm bí mật trên cao", 2)
        return
    var room := int(hero.position.x / ROOM_W)
    var local_x := fposmod(hero.position.x, ROOM_W)
    if room == 0 and hero.position.distance_to(Vector2(290, 432)) < 92:
        met_npc = true
        _persist()
        dialogue_label.text = "Thợ Lưu Giữ: Xoay hai gương ở Tháp Pha Lê để dẫn tia sáng đến Cổng Đêm. Trụ sáng trong phòng Thủ Hộ sẽ hạ khiên trong giây lát. Nhấn E để đóng."
        _show_dialogue(true)
    elif room == 2 and not found_chest and hero.position.distance_to(Vector2(2 * ROOM_W + 570, 428)) < 70:
        found_chest = true
        scenery.plaza_chest.hide()
        max_health += 1
        health = max_health
        emit_impact(hero.position, Color("#ffd478"))
        _persist()
        _say("Đã tìm thấy Nguyệt Thạch. Sinh lực tối đa tăng 1.", 3.0)
    elif room == 3 and light_circuit.rotate_near(hero.position):
        sound.play_cue("light")
        if not activated: _say("Xoay gương để tia sáng chạm pha lê.", 2.2)
    elif room == 5 and hero.position.distance_to(Vector2(room * ROOM_W + 260, 418)) < 93:
        checkpoint = hero.position
        health = max_health
        _persist()
        _say("Đã lưu tại Đài Quan Sát!", 2)
    elif room == 6 and absf(local_x - 432) < 83 and absf(hero.position.y - 418.0) < 82 and not boss_dead:
        if boss_shield_time <= 0 and boss_pedestal_cooldown <= 0:
            boss_shield_time = 6.5 if guardian.hp > 6 else 5.4
            boss_pedestal_cooldown = boss_shield_time + 1.4
            sound.play_cue("light")
            _say("Khiên Thủ Hộ đã tan. Tấn công ngay!", 3)
        elif boss_shield_time <= 0:
            _say("Trụ sáng đang nạp lại.", 1.25)
    else:
        _say("Đến gần người giữ đèn, gương hoặc trụ sáng rồi tương tác.", 2)

func _light_completed() -> void:
    activated = true
    sound.play_cue("victory")
    _persist()
    _say("Tia sáng đã đánh thức Cổng Đêm.", 4)


func _say(value:String,secs:float) -> void:
    notice=value
    notice_time=secs
    _update_hud()

func _update_hud() -> void:
    if hud==null:return
    var r:=clampi(int(hero.position.x/ROOM_W) if hero else 0,0,6)
    hud.text = ""
    hearts.show_hero(character)
    hearts.show_health(health, max_health)
    chapter.text = ROOMS[r]
    light_status.text = "Ba hồi · Tiếng chuông đã mất"
    help.text = notice if notice_time > 0 else ""
    if is_instance_valid(trials): trials.update_hud()
    if is_instance_valid(sky) and sky.active: sky.update_hud()

func cross_story_gate(direction: int) -> void:
    var destination := current_trial + direction
    if destination < 0 or destination > 6: return
    demo_room_select.select(destination)
    _start(character)
    if sky.active:
        var at: Vector2 = sky.story_exit() if direction < 0 else Vector2(140,432)
        hero.position = sky.point(at + Vector2(0,-24 if direction < 0 else 0))
    else:
        hero.position = Vector2(destination*1920 + (1800 if direction < 0 else 110),432)
    checkpoint = hero.position
    _snap_view()
    _show_dialogue(false)
    sound.play_cue("light")
    atlas.survey()

func mark_chapter_complete(chapter_index: int) -> void:
    journey_next = maxi(journey_next, mini(chapter_index + 1, 6))
    _persist()

func _persist() -> void:
    if not save_enabled or not is_instance_valid(trials) or not practice_snapshot.is_empty(): return
    var f := FileAccess.open(save_file, FileAccess.WRITE)
    if f:
        f.store_string(JSON.stringify(_progress_data()))

func _progress_data() -> Dictionary:
    return {"version":2, "wicks":wicks.state(),"keepers":keepers.trophies.duplicate(),"tempered":family.tempered.duplicate(),"family":family.carried.duplicate(),"posts":posts.state(), "echoes":echoes.save_state(), "journey_next":journey_next, "story_room":story_room, "story_hero":story_hero,"travel_partner":travel_partner, "journey_complete":journey_complete, "atlas":atlas.discovered.keys(), "atlas_floors":atlas.floor_history, "sea":sea.save_state(self), "timeline":sea.standalone if sea.active else sky.timeline.save_state(), "weapon":loadout.weapon, "favorite":loadout.favorite, "met_npc":met_npc, "moon_dash":moon_dash, "secrets":trials.secrets, "wins":trials.wins, "saved":trials.saved, "collected":trials.collected, "air_step":trials.routes.air_step_unlocked, "route_claimed":trials.routes.claimed, "route_roots":trials.routes.roots_awake, "route_opened":trials.routes.opened, "sky":sky.progress if is_instance_valid(sky) else []}

func _restore() -> void:
    if not save_enabled or not FileAccess.file_exists(save_file): return
    var f := FileAccess.open(save_file, FileAccess.READ)
    if not f: return
    var data = JSON.parse_string(f.get_as_text())
    if not data is Dictionary or data.get("version") != 2: return
    _apply_progress(data)

func _apply_progress(data: Dictionary) -> void:
    wicks.restore(data.get("wicks",{}))
    story_room = clampi(int(data.get("story_room", -1)), -1, 7)
    journey_complete = data.get("journey_complete", false) == true
    keepers.restore(data.get("keepers",[]))
    family.restore(data.get("family",{}),data.get("tempered",[]))
    posts.restore(data.get("posts",{}))
    travel_partner = "Kha" if data.get("travel_partner") == "Kha" else "An"
    story_hero = "Kha" if data.get("story_hero") == "Kha" else "An"
    atlas.discovered.clear()
    atlas.restore(data.get("atlas", []), data.get("atlas_floors", {}))
    journey_next = clampi(int(data.get("journey_next", 0)), 0, 7)
    loadout.weapon = clampi(int(data.get("weapon", 0)), 0, loadout.WEAPONS.size() - 1)
    loadout.favorite = clampi(int(data.get("favorite", -1)), -1, 5)
    met_npc = data.get("met_npc", false) == true
    moon_dash = data.get("moon_dash", false) == true
    for key in ["secrets", "wins", "saved"]:
        var values = data.get(key, [])
        if values is Array and values.size() == 3:
            var validated := [false, false, false]
            for i in range(3): validated[i] = values[i] == true
            trials.set(key, validated)
    var fragments = data.get("collected", [])
    if fragments is Array and fragments.size() == 3:
        for i in range(3):
            if fragments[i] is Array and fragments[i].size() == 2:
                trials.collected[i] = [fragments[i][0] == true, fragments[i][1] == true]
    trials.routes.air_step_unlocked = data.get("air_step", false) == true
    trials.routes.roots_awake = data.get("route_roots", false) == true
    for key in ["route_claimed", "route_opened"]:
        var values = data.get(key, [])
        if values is Array and values.size() == 3:
            var clean := [false, false, false]
            for i in range(3): clean[i] = values[i] == true
            trials.routes.set("claimed" if key == "route_claimed" else "opened", clean)
    if is_instance_valid(sky):
        sky.restore(data.get("sky", []))
        sea.restore(data.get("sea",{}))
        if data.get("story_hero") == "Linh" and sea.chain_cut: story_hero = "Linh"
        if story_room == 7 and not sea.available(self): story_room = 0
        if data.get("timeline") is Dictionary: sky.timeline.restore(data.timeline)
    echoes.restore(data.echoes if data.get("echoes") is Dictionary else {})
    if not data.has("echoes"):
        for region in range(7):
            if (trials.wins[region] if region < 3 else (sky.progress[region-3].won or sky.progress[region-3].guardian_down)):
                echoes.claim_boss(region)
    max_health = 5 + trials.secrets.count(true)
    health = max_health

func echo_active() -> bool:
    return story_mode and not harbor_preview and not time_mode

func has_boss_gift(region: int) -> bool:
    return (echo_active() or sea.active) and echoes.trophies.has(region)

func echo_heal() -> void:
    if health >= max_health or death_time > 0: return
    health += 1
    _burst(hero.position, Color("#9be9cb"), 9, 82)
    _update_hud()

func collect_echo(kind: String, at: Vector2) -> void:
    if (not echo_active() and not sea.active) or not echoes.SPECIES.has(kind): return
    var first := echoes.collect(kind)
    if has_boss_gift(2): echo_heal()
    var entry: Dictionary = echoes.SPECIES[kind]
    _burst(at, Color(entry.color), 12, 95)
    var reward := ("+ " + str(entry.gift) + "   ·   " if first else "") + "+1 Tàn quang"
    if first and kind == "mage":
        reward += "   ·   Cùng dấu mực trên đèn đá ở Rừng Vọng"
    _say(reward, 4.0 if first else 1.2)
    _persist()

func _weapon_echo() -> void:
    if not echo_active() or echoes.rank(loadout.active_weapon()) != 2: return
    match loadout.active_weapon():
        0:
            spawn_bolt(hero.position, Vector2(facing * 710, 0), true, 2)
            flourish.play(Flourish.SWEEP, hero.position + Vector2(facing * 92,-8), facing, 130)
        1:
            dash_cooldown = 0
            shield_cooldown = 0
            _burst(hero.position, Color("#99eadc"), 24, 155)
        2:
            _skill_damage(190, 2)
            arts.vfx.begin(4, hero.position, facing, Vector2.ZERO)
        3:
            skill_time = 0.7
            parry_used = false
            _burst(hero.position, Color("#eebb7a"), 14, 110)
        4:
            for spacing in [42, 93, 144]:
                var foot := hero.position + Vector2(facing * spacing, -4)
                if not Combat.ray(get_world_2d().direct_space_state, hero.position, foot, Combat.WORLD).is_empty(): continue
                var top := foot + Vector2.UP * 110
                var roof := Combat.ray(get_world_2d().direct_space_state, foot, top, Combat.WORLD)
                if not roof.is_empty(): top = roof.position + Vector2.DOWN * 3
                spawn_bolt(top, Vector2.DOWN * 430, true, 2)
                _burst(top, Color("#c5b9f0"), 4, 50)
    _say(echoes.TECHS[loadout.active_weapon()], 1.4)

func _draw() -> void:
    if not is_instance_valid(hero): return
    if guardian_shield_visible and is_instance_valid(guardian):
        draw_arc(guardian.position, 81, 0, TAU, 64, Color("#83cfe27e"), 3, true)
    for particle in vfx:
        var opacity := clampf(float(particle["life"])/float(particle["duration"]),0,1)
        var tint:Color = particle["color"]
        tint.a = opacity*0.84
        var at: Vector2 = particle.p
        if particle.dust:
            var drift := Vector2.from_angle(particle.seed) * 2
            draw_circle(at + drift, 1.8 + 3.0 * (1-opacity), Color(tint, opacity * 0.21), true, -1, true)
            draw_line(at, at + drift, Color(tint, opacity * 0.67), 1.2, true)
        else:
            var axis := Vector2(particle.v).normalized()
            var tail := at - axis * (4.0 + 7.0 * opacity)
            draw_line(tail, at, Color(tint, opacity * 0.32), 3.6, true)
            draw_line(tail.lerp(at, 0.25), at, Color(tint.lightened(0.72), opacity), 1.2, true)
    if hero:
        var p:=hero.position
        if burst_time > 0:
            var tint := Color("#9fe4ff") if character == "An" else Color("#d5b4ff")
            var opacity := burst_time / 0.38
            tint.a = opacity * 0.75
            if character == "An":
                # The painted crescent carries the attack. A thin afterimage follows its tip.
                var sweep := (1.0-opacity) * 1.5 - 0.8
                var arc := PackedVector2Array()
                for i in range(22):
                    var angle := sweep - 0.92 + i * 0.075
                    arc.append(p + Vector2(cos(angle) * burst_facing * 127, sin(angle) * 52 - 8))
                draw_polyline(arc, Color(tint, opacity * 0.55), 1.45, true)
            else:
                draw_line(burst_origin, burst_trace, Color(tint, opacity * 0.3), 20, true)
                draw_line(burst_origin, burst_trace, tint, 3, true)
                draw_arc(p, 36 + (1 - opacity) * 35, 0, TAU, 32, tint, 2, true)
        if skill_time > 0:
            var radius := 38.0 + (1.0 - minf(1, skill_time / 0.46)) * (95 if character == "Kha" else 20)
            draw_arc(p, radius, 0, TAU, 48, Color("#a6edffa0"), 4, true)
            draw_arc(p, radius - 7, 0, TAU, 48, Color("#edfff4"), 1, true)
        if i_frames > 0:
            var fade := minf(i_frames * 3, 1.0)
            for side in [-1,1]:
                var tip := p + Vector2(side * 21, -7)
                draw_line(tip, tip + Vector2(side * 4,-9), Color("#fff1c4",fade * 0.7), 1.5, true)
        if blade_flash > 0 and character == "An" and slash_time > 0:
            _draw_blade(p)

func _draw_blade(at: Vector2) -> void:
    var life := blade_flash / 0.16
    var facing_sign := float(attack_facing)
    var reach: float = 71.0 + loadout.EXTRA_MELEE[loadout.active_weapon()] + (10 if combo_step == 3 else 0)
    var tint: Color = [Color("#d1a8ff"),Color("#8ff5ed"),Color("#ffc070"),Color("#ffca89"),Color("#bdabef")][loadout.active_weapon()]
    var pitch := (-0.37 if combo_step == 2 else 0.24) + (1-life)*0.65
    var outer := PackedVector2Array()
    var inner := PackedVector2Array()
    for index in range(25):
        var progress := float(index)/24
        var angle := lerpf(-1.22,1.17,progress) + pitch
        var direction := Vector2(cos(angle)*facing_sign,sin(angle)*0.77)
        var width := pow(maxf(0.0, sin(progress*PI)),1.35)*(24 if combo_step == 3 else 16)
        outer.append(at+Vector2(facing_sign*12,-8)+direction*reach)
        inner.append(at+Vector2(facing_sign*12,-8)+direction*(reach-width))
    var fill := outer.duplicate()
    inner.reverse()
    fill.append_array(inner.slice(1,inner.size()-1))
    draw_polyline(outer,Color(tint,life*0.22),10,true)
    draw_colored_polygon(fill,Color(tint,life*0.8))
    draw_polyline(outer,Color("#fff7e6",life),2.4,true)
    for index in range(3):
        var spark := outer[7+index*5]+Vector2(facing_sign*(1-life)*27,0)
        draw_line(spark,spark+Vector2(facing_sign*9,-5),Color(tint,life),2,true)
