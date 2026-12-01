extends Node2D
const Book := preload("res://scripts/river_book.gd")
const Fauna := preload("res://scripts/river_fauna.gd")
const DIST := [108,233,348]
var game: Node2D
var station := -1
var jobs: Array[int] = []
var samples: Array[int] = []
var tools: Array[int] = []
var equipped := -1
var cooldown := 0.0
var beast: CharacterBody2D
var hint := Label.new()
var villager := Sprite2D.new()

func _ready() -> void:
    game=get_parent()
    z_index=2
    villager.texture=preload("res://assets/eclipse/keeper.webp")
    villager.scale=Vector2.ONE*(64.0/villager.texture.get_height())
    villager.position=Vector2(0,-8)
    add_child(villager)
    hint.position=Vector2(-135,-76)
    hint.size=Vector2(270,32)
    hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    hint.add_theme_font_size_override("font_size",14)
    hint.add_theme_constant_override("outline_size",4)
    add_child(hint)
    hide()

func state() -> Dictionary:
    return {"jobs":jobs.duplicate(),"samples":samples.duplicate(),"tools":tools.duplicate(),"equipped":equipped}

func _ids(raw: Variant,limit: int) -> Array[int]:
    var valid: Array[int] = []
    if raw is Array:
        for item in raw:
            if typeof(item) not in [TYPE_INT,TYPE_FLOAT]: continue
            var id := int(item)
            if id>=0 and id<limit and id not in valid: valid.append(id)
    return valid

func restore(raw: Variant) -> void:
    var data: Dictionary = raw if raw is Dictionary else {}
    jobs = _ids(data.get("jobs",[]),8)
    samples.clear()
    tools.clear()
    for id in _ids(data.get("samples",[]),24):
        if id/3 in jobs: samples.append(id)
    for id in _ids(data.get("tools",[]),8):
        if complete(id): tools.append(id)
    equipped = int(data.get("equipped",-1))
    if equipped not in tools: equipped = -1

func complete(i: int) -> bool:
    return i*3 in samples and i*3+1 in samples and i*3+2 in samples

func leave() -> void:
    if is_instance_valid(beast):
        game.enemies.erase(beast)
        beast.queue_free()
    beast=null
    station=-1
    hide()

func world_x(x: float,region: int) -> float:
    return region*1920+x if region<3 else game.sky.point(Vector2(x,0)).x

func den(j: int) -> float:
    return world_x(Book.X[station]+DIST[j],Book.REGIONS[station])

func tick(dt: float) -> void:
    cooldown=maxf(0,cooldown-dt)
    if not (game.echo_active() or game.sea.in_port):
        if station>=0: leave()
        return
    var region: int = game.atlas.current_region()
    if station<0 or Book.REGIONS[station]!=region:
        leave()
        station=Book.REGIONS.find(region)
        if station<0: return
        position=Vector2(world_x(Book.X[station],region),432)
        hint.text="E · "+Book.PEOPLE[station]+" · "+Book.JOBS[station]
        queue_redraw()
        villager.self_modulate=Color.WHITE.lerp(Color(Book.TINTS[station]),0.3)
    if (region==8 and not game.sea.chain_cut) or (region==9 and not game.sea.dawn):
        hide()
        return
    var p: Vector2 = game.hero.position
    visible=absf(p.x-position.x)<1030 and absf(p.y-position.y)<480
    hint.visible=position.distance_to(p)<75
    if station in jobs and station not in tools:
        if is_instance_valid(beast) and beast.state!="dead" and p.distance_to(beast.position)>690:
            game.enemies.erase(beast)
            beast.queue_free()
            beast=null
        if not is_instance_valid(beast) and absf(p.y-position.y)<110:
            for j in 3:
                var id:=station*3+j
                if id not in samples and absf(p.x-den(j))<62:
                    _encounter(id,j)
                    break

func _encounter(id: int,j: int) -> void:
    var at:=den(j)
    beast=Fauna.new()
    beast.species=id
    beast.position=Vector2(at+(54 if game.hero.position.x<=at else -54),417)
    beast.limits=Vector2(at-170,at+180)
    beast.sample_found.connect(_collect)
    game.add_child(beast)
    game.enemies.append(beast)
    game._say(Book.FAUNA[id][0]+" · Chú ý đòn "+Book.FAUNA[id][2],2)

func _collect(id: int) -> void:
    if id in samples: return
    samples.append(id)
    queue_redraw()
    game.echoes.sparks+=1
    game._persist()
    game.sound.play_cue("light")
    if Book.INHERITED.has(id):
        game._say(Book.FAUNA[id][4]+" · Thừa hưởng "+Book.INHERITED[id][0],3)
        return
    game._say(Book.FAUNA[id][4]+(" · Mang đủ ba mẫu về trạm" if complete(id/3) else " · Theo dấu kế tiếp"),3)

func interact() -> bool:
    if not visible or station<0 or game.hero.position.distance_to(position)>32: return false
    var words: String = Book.LETTERS[station]
    if station not in jobs: jobs.append(station)
    elif complete(station):
        if station not in tools: tools.append(station)
        equipped=station
        words="Ba dấu đã khớp. Ta làm cho con "+Book.TOOLS[station]+". H hoặc Sổ đường sông để "+Book.USES[station]+"."
    else:
        for j in 3:
            var id:=station*3+j
            if id not in samples:
                words="Còn thiếu "+Book.FAUNA[id][4]+". Tìm "+Book.FAUNA[id][0]+" ở dấu thứ "+str(j+1)+" dọc đường bờ."
                break
    game.dialogue_label.text=Book.PEOPLE[station]+" · "+Book.JOBS[station]+"\n"+words+"\nE · Cất sổ"
    queue_redraw()
    game._show_dialogue(true)
    game._persist()
    return true

func inherits_sample(id: int) -> bool:
    return (game.echo_active() or game.sea.active) and id in samples

func use_tool() -> bool:
    if not (game.echo_active() or game.sea.active) or equipped not in tools or cooldown>0 or game.death_time>0 or game.dialogue.visible or not game.started or game.get_tree().paused: return false
    match equipped:
        0: game.arts._damage(145,1,true)
        6: game.echo_heal()
        _: game.arts.cooldowns[[-1,3,5,1,2,0,-1,4][equipped]]=0
    cooldown=7 if inherits_sample(8) else 9
    if inherits_sample(17): game.i_frames=maxf(game.i_frames,0.45)
    game.sound.play_cue("light")
    game._say(Book.TOOLS[equipped]+" · "+Book.USES[equipped],2)
    return true

func _draw() -> void:
    if station<0: return
    var ink:=Color(Book.TINTS[station])
    draw_line(Vector2(22,23),Vector2(22,-60),Color("#665447"),4,true)
    draw_colored_polygon(PackedVector2Array([Vector2(22,-61),Vector2(51,-54),Vector2(22,-39)]),ink)
    var bench := Vector2(-29,15)
    draw_line(bench+Vector2(-16,0),bench+Vector2(14,0),Color("#705849"),4,true)
    match station:
        0,4:
            for j in 5:
                var cord:=bench+Vector2(-16+j*6,-26)
                draw_line(cord,cord+Vector2(9,23),ink,1.3,true)
                if station==0: draw_line(cord+Vector2(9,0),cord+Vector2(-2,23),ink,1.3,true)
        1,7:
            draw_rect(Rect2(bench-Vector2(7,11),Vector2(15,10)),Color("#61617e"))
            draw_line(bench+Vector2(0,-8),bench+Vector2(8,-27),ink,2.5,true)
            if station==7: draw_circle(bench+Vector2(7,-25),4,Color("#ffcf85"))
        2,3:
            draw_line(bench,bench+Vector2(10,-34),ink,3,true)
            for j in 3: draw_line(bench+Vector2(6,-17-j*5),bench+Vector2(12,-18-j*5),ink,1.4,true)
        5: draw_arc(bench-Vector2(0,15),11,0,TAU,20,ink,3,true)
        6:
            draw_arc(bench-Vector2(0,12),13,0,PI,18,ink,3,true)
            draw_line(bench+Vector2(-13,-12),bench+Vector2(13,-12),ink,2,true)
    if station not in jobs or station in tools: return
    for j in 3:
        var x:=den(j)-position.x
        draw_line(Vector2(x,23),Vector2(x,-8),Color("#716253"),3,true)
        for k in range(j+1):
            draw_circle(Vector2(x-4+k*4,-10),2.6,Color("#74af98") if station*3+j in samples else ink,true)
