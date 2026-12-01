extends Node2D
const Boss := preload("res://scripts/buoy_keeper.gd")
const REGIONS := [1,2,4]
const POSTS := [Vector2(425,432),Vector2(568,898),Vector2(810,432)]
const NAMES := ["Bà Chúa Tơ Mực","Người Đo Nước","Chồn Xé Buồm"]
const GIFTS := ["Sợi Tầm Tang","Đế Đáy Sông","Dải Buồm Non"]
const COLORS := [Color("#daade7"),Color("#9bdcd9"),Color("#d1dc9d")]
var game: Node2D
var keeper: CharacterBody2D
var index := -1
var trophies: Array[int] = []
var label := Label.new()

func _ready() -> void:
    game = get_parent()
    z_index = 4
    label.position = Vector2(-135,-90)
    label.size = Vector2(270,30)
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.add_theme_font_size_override("font_size",14)
    label.add_theme_constant_override("outline_size",4)
    add_child(label)
    hide()

func restore(raw: Variant) -> void:
    trophies.clear()
    if raw is Array:
        for entry in raw:
            if typeof(entry) not in [TYPE_INT,TYPE_FLOAT]: continue
            var region := int(entry)
            if region in REGIONS and not trophies.has(region): trophies.append(region)

func available() -> bool:
    if not game.echo_active(): return false
    match game.current_trial:
        1: return game.echoes.watch_report
        2: return is_instance_valid(game.trials.routes.survey) and game.trials.routes.survey.below and "rubbing" in game.echoes.survey
        4: return is_instance_valid(game.sky.grove) and game.sky.progress[1].grove_sail
    return false

func clear_encounter() -> void:
    if is_instance_valid(keeper):
        game.enemies.erase(keeper)
        keeper.queue_free()
    keeper = null
    index = -1
    hide()

func tick() -> void:
    if not available():
        if index>=0: clear_encounter()
        return
    index = REGIONS.find(game.current_trial)
    position = POSTS[index]
    position.x += game.sky.grove.position.x if index==2 else game.current_trial*1920
    var distance := position.distance_to(game.hero.position)
    if is_instance_valid(keeper) and distance>620:
        clear_encounter()
        return
    visible = distance<590
    label.visible = distance<78 and not is_instance_valid(keeper)
    label.text = GIFTS[index] if game.current_trial in trophies else "E · Gọi " + NAMES[index]
    queue_redraw()

func interact() -> bool:
    if not available() or index!=REGIONS.find(game.current_trial) or game.hero.position.distance_to(position)>42: return false
    if game.current_trial in trophies:
        game._say("Tín đã buộc " + GIFTS[index] + " lên dây đèn.",2)
        return true
    if is_instance_valid(keeper): return true
    game.curtain.hide()
    keeper = Boss.new()
    keeper.variant_index = index
    keeper.waterline = position.y+24
    keeper.kind = ["mage","golem","wolf"][index]
    keeper.trial = [2,0,1][index]
    keeper.title = NAMES[index]
    keeper.max_hp = [15,18,16][index]
    keeper.position = position+Vector2(145,24-keeper.SIZES[keeper.kind].y*0.5)
    keeper.arena = Vector2(position.x-190,position.x+230)
    keeper.awake = true
    keeper.side_victory.connect(_won)
    game.add_child(keeper)
    game.enemies.append(keeper)
    game._say(NAMES[index] + " · " + ["Đứng giữa hai rèm mực rồi áp sát.","Nhảy lên khi vạch nước sáng sát đất.","Ra khỏi bóng buồm trước khi chồn đáp."][index],3)
    return true

func _won() -> void:
    if index<0 or game.current_trial in trophies: return
    trophies.append(game.current_trial)
    game.echoes.cores += 1
    game._persist()
    game.sound.play_cue("victory")
    game._say(GIFTS[index]+" · "+["Giảm hồi chiêu Q.","Thiên Giáng hồi sớm khi đáp đất.","Móc trúng neo hồi một phần chiêu L."][index],4)

func _draw() -> void:
    if index<0: return
    var color: Color = COLORS[index]
    draw_line(Vector2(-9,24),Vector2(-9,-37),Color("#806655"),4,true)
    draw_line(Vector2(-9,-37),Vector2(7,-35),color,2,true)
    draw_line(Vector2(6,-35),Vector2(6,-23),color,1.6,true)
    draw_arc(Vector2(6,-15),8,0,TAU,24,color,2.2,true)
    if game.current_trial in trophies: draw_circle(Vector2(6,-15),4,color)
    if is_instance_valid(keeper) and keeper.state!="dead":
        var head := to_local(keeper.position)-Vector2(0,keeper.SIZES[keeper.kind].y*0.5+14)
        draw_rect(Rect2(head-Vector2(29,2),Vector2(58,4)),Color("#322638"))
        draw_rect(Rect2(head-Vector2(29,2),Vector2(58.0*keeper.hp/keeper.max_hp,4)),color)
