extends Node2D

const SHEET := preload("res://assets/eclipse/wick-apparitions.webp")
const WICKS := ["Bấc Lòng Ghe","Bấc Mắt Nước","Bấc Đom Rừng"]
const PLACES := ["Làng Trăng · sau nhà Thợ Lưu Giữ","Làng Trăng · trước trụ nghỉ","Rừng Vọng · qua cổng làng"]
const MEMORIES := ["Sợi bấc còn thơm mùi dầu trám. Tín quấn nó quanh ngón tay để nhớ bàn tay cha.","Lửa xanh cháy dưới nước. Trên miếng thiếc, mẹ khắc hai rãnh vừa hai sợi bấc.","Khi rừng nuốt tiếng chuông, Linh thả từng đốm lửa cho em lần theo."]
const MARKS := [Vector2(505,427),Vector2(924,427),Vector2(2355,427)]
const TINTS := [Color("#ffb867"),Color("#81e3dc"),Color("#a9b5ff")]
const PAIRS := [3,5,6]
const NAMES := ["Kiếm Rẽ Con Nước","Bàn Tay Giữ Bờ","Mưa Đèn Qua Bãi"]
const TALES := ["Cha bổ mái chèo gãy xuống dòng xiết, chừa một lối cho ghe mẹ qua.","Dấu tay mẹ còn in trên mạn ghe. Đêm nước dâng, một mình mẹ ghì cả con thuyền.","Linh đếm đèn để ru Tín ngủ. Đến ngọn thứ năm, mưa lửa phủ kín bãi bồi."]
const USES := ["Một nhát kiếm từ trời, 7 sát thương dọc cột sáng.","Chưởng ấn quét ngang, gây 5 sát thương. Hỏa tức lóe ở nơi đạn địch bị đốt.","Năm đợt lửa dội qua màn chơi, 3 sát thương mỗi đợt trúng."]
# Shared visual preset: no gameplay timing or damage dependencies.
const RAIN_BLOOM := {"duration":0.34,"radius":78.0,"sparks":5,"rim":Color(0.85,0.90,1.0),"ember":Color(1,0.78,0.43)}
const TIDE_BLOOM := {"duration":0.42,"radius":128.0,"sparks":8,"rim":Color(0.48,0.94,1.0),"ember":Color(0.66,0.96,1.0),"texture":0}
const BREATH_BLOOM := {"duration":0.30,"radius":54.0,"sparks":4,"rim":Color(1,0.65,0.30),"ember":Color(1,0.86,0.53),"texture":2}
const RECOVERY := [10.0,12.0,13.0]
var dusk := Polygon2D.new()
var game: Node2D
var signal_clock:=0.0
var replies:=0
var answered_beat:=-1
var wake_open:=false
var hull_memory:=false
var collected := 0
var learned := 0
var equipped := -1
var cooldown := 0.0
var elapsed := -1.0
var probe_start := 0
var probe_frames := 0
var wave := 0
var focus := Vector2.ZERO
var breath_contacts := PackedVector2Array()
var orientation := 1
var cast_area := Rect2()
var site := -1
var region := -1
var motes: Array[Vector2] = []

static func art(i: int) -> AtlasTexture:
    var texture:=AtlasTexture.new()
    texture.atlas=SHEET
    texture.region=Rect2(i*512,0,512,512)
    texture.filter_clip=true
    return texture

func _ready() -> void:
    game=get_parent()
    z_index=8
    var add:=CanvasItemMaterial.new()
    add.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD
    material=add
    dusk.z_index=-1
    dusk.hide()
    add_child(dusk)

func available() -> bool:
    return game.started and (game.echo_active() or game.sea.active)

func state() -> Dictionary:
    return {"wicks":collected,"learned":learned,"equipped":equipped,"wake_open":wake_open,"hull_memory":hull_memory}

func restore(raw: Variant) -> void:
    var d: Dictionary=raw if raw is Dictionary else {}
    wake_open=bool(d.get("wake_open",false))
    hull_memory=wake_open and bool(d.get("hull_memory",false))
    collected=clampi(int(d.get("wicks",0)),0,7)
    learned=0
    for i in 3:
        if has_pair(i) and int(d.get("learned",0)) & (1<<i): learned |= 1<<i
    equipped=int(d.get("equipped",-1))
    if equipped not in range(3) or not learned & (1<<equipped): equipped=-1
    cooldown=0
    clear_scene()

func clear_scene() -> void:
    signal_clock=0
    replies=0
    answered_beat=-1
    dusk.hide()
    probe_start=0
    elapsed=-1
    region=-1
    site=-1
    breath_contacts.clear()
    motes.clear()
    hide()

func has_pair(i: int) -> bool:
    return i in range(3) and (collected & PAIRS[i])==PAIRS[i]

func weave(i: int) -> bool:
    if not available() or elapsed>=0 or not has_pair(i): return false
    equipped=i
    learned |= 1<<i
    game.sound.play_cue("light")
    game._persist()
    return true

func lamp_position() -> Vector2:
    return MARKS[0]+Vector2(39- fmod(signal_clock*16,78),0)

func answer_lamp() -> bool:
    if not available() or region!=0 or collected & 1 or game.hero.position.distance_to(lamp_position())>65: return false
    var beat:=int(signal_clock/1.5)
    if answered_beat==beat: return true
    if fmod(signal_clock,1.5)>0.65:
        game._say("Chờ đèn sáng rồi đáp lại.",1)
        return true
    answered_beat=beat
    replies+=1
    game.sound.play_cue("light",1.0+0.2*replies)
    game._burst(lamp_position(),TINTS[0],10,72)
    if replies==2:
        collected |= 1
        game._persist()
        game._say("Bấc Lòng Ghe · Hai tiếng đáp. Cha đã nghe thấy con.",4)
    else: game._say("Đèn gọi lần nữa…",1.4)
    return true

func tick(dt: float) -> void:
    if not available() or game.death_time>0:
        clear_scene()
        return
    var current: int=game.atlas.current_region()
    if current!=region:
        clear_scene()
        region=current
    signal_clock+=dt
    cooldown=maxf(0,cooldown-dt)
    site=-1
    if current in [0,1]:
        for i in 3:
            if (1 if i==2 else 0)!=current or collected & (1<<i): continue
            var d: Vector2=game.hero.position-MARKS[i]
            if i==0:
                if absf(d.x)<320: site=0
                if absf(d.x)>120: replies=0
                continue
            if absf(d.x)<32 and absf(d.y)<78:
                collected |= 1<<i
                game._burst(MARKS[i],TINTS[i],15,95)
                game.sound.play_cue("light")
                game._persist()
                game._say(WICKS[i]+(" · C / Bện bấc để hợp lửa" if collected not in [1,2,4] else " · Dọc bờ còn một đốm xanh"),4)
            elif absf(d.x)<510 and (site<0 or absf(d.x)<absf(game.hero.position.x-MARKS[site].x)):
                site=i
    if elapsed>=0:
        elapsed+=dt
        var count:=5 if equipped==2 else 1
        while wave<count and elapsed>=impact_time(wave):
            _strike(wave)
            wave+=1
        var end:=impact_time(count-1)+0.50
        dusk.color=Color(0.025,0.044,0.09,0.54*minf(clampf(elapsed/0.23,0,1),clampf((end-elapsed)/0.36,0,1)))
        if elapsed>end:
            elapsed=-1
            dusk.hide()
            if probe_start>0:
                var fps:=1000.0*(Engine.get_frames_drawn()-probe_frames)/maxi(1,Time.get_ticks_msec()-probe_start)
                print("ECLIPSE WICK RENDER %.1f FPS" % fps)
                probe_start=0
    visible=site>=0 or elapsed>=0
    if visible: queue_redraw()

func impact_time(i: int) -> float:
    return 0.49+0.135*i if equipped==2 else 0.44

func cast() -> bool:
    if not available() or equipped<0 or cooldown>0 or elapsed>=0 or not game.loadout.can_open() or game.get_tree().paused: return false
    cast_area=get_viewport().get_canvas_transform().affine_inverse()*get_viewport_rect()
    dusk.polygon=PackedVector2Array([cast_area.position,Vector2(cast_area.end.x,cast_area.position.y),cast_area.end,Vector2(cast_area.position.x,cast_area.end.y)])
    dusk.color=Color.TRANSPARENT
    dusk.show()
    game.curtain.hide()
    orientation=game.facing
    focus=game.hero.position+Vector2(orientation*158,0)
    var nearest:=INF
    for foe in game.enemies:
        if not is_instance_valid(foe) or foe.state=="dead" or not cast_area.has_point(foe.position): continue
        var gap: Vector2=foe.position-game.hero.position
        if gap.x*orientation < -18 or gap.length()>=nearest: continue
        nearest=gap.length()
        focus=foe.position
    focus.x=clampf(focus.x,cast_area.position.x+55,cast_area.end.x-55)
    breath_contacts.clear()
    motes.clear()
    for i in 5:
        var offset: float=[0.0,-0.22,0.22,-0.40,0.40][i]*cast_area.size.x
        motes.append(Vector2(clampf(focus.x+offset,cast_area.position.x+18,cast_area.end.x-18),focus.y))
    if OS.has_feature("web") and "--eclipse-render-probe" in OS.get_cmdline_user_args():
        probe_start=Time.get_ticks_msec()
        probe_frames=Engine.get_frames_drawn()
    wave=0
    elapsed=0
    cooldown=RECOVERY[equipped]
    show()
    game.sound.play_cue("cast",[1.14,0.73,0.89][equipped])
    game._say(NAMES[equipped],1.8)
    print("ECLIPSE WICK CAST ",equipped)
    return true

func _strike(i: int) -> void:
    var at:=motes[i]
    if game.trials.active and is_instance_valid(game.trials.routes.survey):
        game.trials.routes.survey.wick_impact(equipped,at,cast_area)
    for foe in game.enemies.duplicate():
        if not is_instance_valid(foe) or foe.state=="dead" or not cast_area.has_point(foe.position): continue
        var gap: Vector2=foe.position-at
        var within: bool=absf(gap.x)<99 if equipped==0 else (absf(gap.y)<136 if equipped==1 else absf(gap.x)<112)
        if within: foe.take_hit([7,5,3][equipped],game,foe.position)
    if equipped==1:
        if game.sea.active and game.sea.in_port and is_instance_valid(game.sea.port):
            game.sea.port.still_wake(cast_area,focus)
        for shot in game.bolts.duplicate():
            if is_instance_valid(shot) and not shot.friendly and cast_area.has_point(shot.position) and absf(shot.position.y-focus.y)<136:
                if breath_contacts.size() < 4: breath_contacts.append(shot.position)
                game.bolts.erase(shot)
                shot.queue_free()
        if not breath_contacts.is_empty():
            game.sound.play_cue("dash",0.72)
            game._say("Hỏa tức · Đã đốt luồng đạn",1.3)
    game.shake_time=maxf(game.shake_time,0.10 if i==0 else 0.045)
    game.emit_impact(at,TINTS[1 if equipped==0 else 0])
    game.sound.play_cue("contact",[1.18,0.68,0.85][equipped]+0.08*i)

func _stamp(i: int,at: Vector2,size: Vector2,angle: float,opacity: float) -> void:
    draw_set_transform(at,angle)
    draw_texture_rect_region(SHEET,Rect2(-size/2,size),Rect2(512*i,0,512,512),Color(1,1,1,clampf(opacity,0,1)))
    draw_set_transform(Vector2.ZERO)

func _draw() -> void:
    if site>=0:
        var where: Vector2=lamp_position() if site==0 else MARKS[site]
        if site==0:
            var pulse:=1.0 if fmod(signal_clock,1.5)<=0.65 else 0.15
            draw_circle(where+Vector2(0,-24),18,Color(1,0.66,0.28,pulse*0.52))
            for j in 6:
                var leaf:=MARKS[0]+Vector2(fmod(signal_clock*27+j*36,216)-108,12+4*sin(j+signal_clock))
                draw_line(leaf,leaf+Vector2(8,-2),Color("#a0bba3"),2,true)
            if game.hero.position.distance_to(where)<65:
                draw_string(ThemeDB.fallback_font,where+Vector2(-64,-65),"E · Đáp đèn  %d/2" % replies,HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("#ffe4ad"))
        var t: float=game.visual_clock
        draw_arc(where+Vector2(0,-23),19+2*sin(t*3),t,t+4.9,24,TINTS[site],1.8,true)
        _stamp(2,where+Vector2(0,-28+3*sin(t*3)),Vector2(39,59),-0.28,0.92)
        for j in 5:
            var rise:=fmod(t*18+j*9,46)
            draw_circle(where+Vector2(sin(j*3+t+rise/17)*12,-20-rise),1.6,Color(TINTS[site],1-rise/48))
    if elapsed<0: return
    var pace:=clampf(elapsed/0.44,0,1)
    var fade:=clampf(1.0-(elapsed-0.48)/0.46,0,1)
    var h:=cast_area.size.y
    if equipped==0:
        pace=smoothstep(0.18,0.44,elapsed)
        var tip:=focus+Vector2(0,25)
        var pivot:=tip+Vector2((1-pace)*170*orientation,-0.45*h-(1-ease(pace,3))*h*0.62)
        draw_line(tip,tip+Vector2(16*orientation,-h*0.82),Color(0.40,0.95,1.0,(1-pace)*0.75),2,true)
        if elapsed<0.44:
            var mirror:=tip+Vector2(-64+48*pace,8)
            draw_set_transform(mirror,0,Vector2(1,0.21))
            draw_colored_polygon(PackedVector2Array([Vector2(-104,0),Vector2(-45,-14),Vector2(72,-7),Vector2(102,0),Vector2(-45,15)]),Color(0.46,0.89,1,(1-pace)*0.85))
            draw_set_transform(Vector2.ZERO)
            for strand in 2:
                var coils:=PackedVector2Array()
                for j in 22:
                    var u:=j/21.0
                    coils.append(pivot+Vector2(sin(u*TAU*1.5+elapsed*11+strand*PI)*29,(u-0.5)*h*0.68))
                draw_polyline(coils,Color(TINTS[strand],1-pace),3,true)
        _stamp(0,pivot,Vector2(h*0.72,h*0.99),orientation*lerpf(0.64,0.025,ease(pace,2.4)),fade)
        _draw_impact_bloom(tip,elapsed-impact_time(0),pace,0,TIDE_BLOOM)
    elif equipped==1:
        var x:=lerpf(focus.x-orientation*cast_area.size.x*0.48,focus.x+orientation*55,ease(pace,2.1))
        var center:=Vector2(x,focus.y-h*0.21)
        # Breath flares at the intercepted projectile rather than at the caster.
        var age:=clampf((elapsed-0.44)/0.34,0,1)
        for point in breath_contacts:
            var length:=18+44*age
            var tip:=point+Vector2(orientation*length,-14*age)
            var base:=point-Vector2(orientation*10,0)
            draw_colored_polygon(PackedVector2Array([base+Vector2(0,-6),tip,base+Vector2(0,7)]),Color(1,0.46,0.21,1-age))
            draw_line(base,tip,Color(1,0.86,0.53,1-age),2,true)
            _draw_impact_bloom(point,elapsed-impact_time(0),1.0,0,BREATH_BLOOM)
        # Streamers point back to the caster as the flame front advances.
        for j in 4:
            var plume := center+Vector2(-orientation*39,(j-1.5)*20)
            draw_line(plume,plume+Vector2(-orientation*(42+pace*75),sin(elapsed*9+j)*13),Color(1,0.51,0.22,fade*0.7),3,true)
        for ring in 3:
            draw_arc(center,76+ring*26+pace*28,-2.4+elapsed,2.5+elapsed,50,Color(1,0.61,0.30,fade*0.43),2,true)
        _stamp(1,center,Vector2(h*0.79,h*0.79)*(0.45+0.55*pace),orientation*0.14,fade)
    else:
        for i in motes.size():
            var drop:=clampf((elapsed-i*0.135)/0.49,0,1)
            if drop<=0: continue
            var end:=motes[i]
            var fall:=1-ease(drop,1.8)
            var opacity:=clampf(1.0-(elapsed-impact_time(i))/0.34,0,1)
            _stamp(2,end+Vector2(fall*165+32,-fall*h*0.86-75),Vector2(145,230),0.12,opacity)
            # Preview the landing point before the falling texture obscures it.
            var warning_age:=elapsed-impact_time(i)
            if warning_age<0.0:
                var warning:=smoothstep(0.0,1.0,drop)
                var landing:=end+Vector2(0,20)
                draw_set_transform(landing,0,Vector2(1,0.24))
                draw_arc(Vector2.ZERO,112.0,0,TAU,48,Color(1,0.68,0.32,0.18+0.42*warning),2,true)
                draw_set_transform(Vector2.ZERO)
                _stamp(2,landing+Vector2(0,-12),Vector2(32,48),0.0,warning*0.65)
            _draw_impact_bloom(end+Vector2(0,20),warning_age,drop,i,RAIN_BLOOM)
    if equipped!=2 and elapsed>=0.44:
        var swell:=(elapsed-0.44)/0.5
        draw_set_transform(focus+Vector2(0,20),0,Vector2(1,0.24))
        var rim := Color(0.55,0.94,1,fade*0.85) if equipped==0 else Color(1,0.79,0.48,fade*0.8)
        draw_arc(Vector2.ZERO,34+swell*285,0,TAU,40,rim,3,true)
        if equipped==0:
            draw_arc(Vector2.ZERO,24+swell*207,0.15,PI*0.98,22,rim,5,true)
        draw_set_transform(Vector2.ZERO)

# A textured impact core and tapered embers give each wave a layered silhouette.
# Presets can vary palette, lifetime, radius and particle count independently.
func _draw_impact_bloom(ground: Vector2, age: float, charge: float, seed_index: int, preset: Dictionary) -> void:
    var duration: float=maxf(0.01,float(preset["duration"]))
    var radius: float=float(preset["radius"])
    var rim: Color=preset["rim"]
    var ember: Color=preset["ember"]
    if age < 0.0:
        draw_set_transform(ground,0,Vector2(1,0.24))
        draw_arc(Vector2.ZERO,18+26*charge,0,TAU,28,Color(rim,0.55),2,true)
        draw_set_transform(Vector2.ZERO)
        return
    if age >= duration: return
    var bloom:=clampf(age/duration,0,1)
    var fade:=1.0-bloom
    var spread:=ease(bloom,0.55)
    # Layer the existing painted atlas: broad afterglow behind a compact bright core.
    var texture_index:=int(preset.get("texture",2))
    var scale_factor:=clampf(radius/78.0,0.65,1.65)
    var core:=ground+Vector2(0,-(28+20*bloom)*scale_factor)
    _stamp(texture_index,core,Vector2(120,76)*scale_factor*(0.8+spread*0.7),0.0,fade*fade*0.22)
    _stamp(texture_index,core,Vector2(80,100)*scale_factor*(0.7+spread*0.6),0.0,fade*0.65)
    _stamp(texture_index,core+Vector2(0,12*scale_factor),Vector2(42,58)*scale_factor,0.0,fade*fade*0.48)
    draw_set_transform(ground,0,Vector2(1,0.24))
    draw_arc(Vector2.ZERO,18+radius*spread,0,TAU,32,Color(rim,fade*0.85),3,true)
    draw_set_transform(Vector2.ZERO)
    var count:=clampi(int(preset["sparks"]),1,12)
    for spark in count:
        var angle:=float(spark)*TAU/float(count)+float(seed_index)*0.7
        var ray:=Vector2(cos(angle)*radius*0.67,-absf(sin(angle))*radius*0.62-radius*0.15)
        var tip:=ground+ray*spread+Vector2(0,radius*0.23*bloom*bloom)
        var tail:=tip-ray.normalized()*(7+12*fade)
        var side:=ray.normalized().orthogonal()*2.5*fade
        # A dim, wider wake and a hot tapered core follow the same ballistic path.
        # Keep the outer wake short so overlapping impacts remain readable.
        var wake_tail:=tail-ray.normalized()*radius*0.10*fade
        draw_colored_polygon(PackedVector2Array([tip,tail+side*2.0,wake_tail,tail-side*2.0]),Color(ember,fade*0.24))
        draw_colored_polygon(PackedVector2Array([tip,tail+side,tail-side]),Color(ember,fade*0.82))
        var hot:=ember.lerp(Color.WHITE,0.65)
        draw_colored_polygon(PackedVector2Array([tip,tip.lerp(tail,0.55)+side*0.35,tip.lerp(tail,0.55)-side*0.35]),Color(hot,fade*fade))
