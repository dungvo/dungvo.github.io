extends RefCounted
## Tín's patterns fit the same materials to three different fighting styles.
const NAMES := {
    "An":["Đoản đao Bến Vắng","Song liềm Mắt Lưới","Trường kiếm Ngấn Sông","Đao Chẻ Cọc","Kiếm Buồm Mỏng","Trọng kiếm Đế Đèn"],
    "Kha":["Trượng Dò Nước","Bút Nét Đôi","Trượng Kính Xa","Quyền trượng Chân Cầu","Bút Cánh Én","Trượng Than Sâu"],
    "Linh":["Cung Gỗ Ghe","Cung Song Tiêu","Trường cung Neo Bạc","Nỏ Đục Ván","Cung Cánh Buồm","Nỏ Bấc Đỏ"]}
const ARTS := {"An":["Nguyệt Kính","Nguyệt Trảm","Chém Ngược Dòng","Bước Giữ Cầu"],"Kha":["Hồi Quang","Tinh Bộ","Vòng Sao Lặn","Đổi Nhịp Triều"],"Linh":["Dây Cứu Hộ","Tam Vũ","Tên Hải Âu","Lùi Khỏi Mép"]}
const GUIDES := {"An":["Phản đòn sát lúc bị đánh.","Chém rộng qua mặt trước.","Hất kiếm thành sóng sáng bay ngược ra sau.","Lấn tới một thân người, chắn đòn rồi đánh gần."],"Kha":["Hồi một tim và đẩy xung lực.","Lướt tới và thả ba tia.","Bắn hai sao về hai phía để thoát vây.","Rút ngắn hồi L và Q đang chạy."],"Linh":["Móc vào vòng neo hoặc đối thủ.","Bắn ba tên xòe.","Bắn một mũi chếch lên diệt thú bay.","Bật lùi khỏi mép đòn và bắn trả."]}
const NEED := [0,1,2,3,5,8]
const SPEED := [1.0,0.8,1.35,0.9,1.16,0.85]
const RECOVERY := [0.92,1.12,1.14,1.38,0.70,1.59]
const DAMAGE := [0,0,0,1,0,2]
const REACH := [6,11,35,15,-9,24]
var carried := {}
var tempered: Array[String] = []
const ECHO_NAMES := ["Tia chân đèn","Chỉ đôi","Sóng dài","Dội cọc","Cánh bạc","Than vỡ"]
var recovery := [0.0,0.0]

func restore(raw: Variant, upgrades: Variant=[]) -> void:
    carried.clear()
    tempered.clear()
    if upgrades is Array:
        for who in NAMES:
            for i in 6:
                var key: String=who+str(i)
                if key in upgrades: tempered.append(key)
    recovery=[0.0,0.0]
    if raw is Dictionary:
        for who in NAMES:
            var value=raw.get(who,-1)
            if (value is int or value is float) and int(value) in range(6): carried[who]=int(value)

func campaign(g) -> bool:
    return g.echo_active() or g.sea.active

func index(g) -> int:
    if not campaign(g): return -1
    var i: int=carried.get(g.character,-1)
    return i if i in range(6) and g.posts.tools.size()>=NEED[i] else -1

func equip(g,i: int) -> bool:
    if not campaign(g) or i not in range(6) or g.posts.tools.size()<NEED[i]: return false
    carried[g.character]=i
    g._persist()
    return true

func temper(g) -> bool:
    var i:=index(g)
    var key: String=g.character+str(i)
    if i<0 or key in tempered or g.echoes.sparks<3: return false
    g.echoes.sparks-=3
    tempered.append(key)
    g._persist()
    return true

func echo(g) -> void:
    var i:=index(g)
    if i<0 or g.character+str(i) not in tempered: return
    var rays: Array=[[0.0],[-0.15,0.15],[0.0],[-0.40],[0.12,-0.32],[-0.25,0.0,0.25]][i]
    var velocity: float=[620,510,900,450,720,360][i]
    for angle in rays:
        var motion:=Vector2(g.facing*velocity,0).rotated(angle*g.facing)
        if g.character=="Linh": g._arrow(motion,2)
        else: g.spawn_bolt(g.hero.position,motion,true,2)
    g._say(ECHO_NAMES[i],1.2)

func tick(dt: float) -> void:
    for i in 2: recovery[i]=maxf(0,recovery[i]-dt)

func cast(g,i: int) -> bool:
    if i not in range(2) or not campaign(g) or not g.started or g.death_time>0 or g.dialogue.visible or g.victory_panel.visible or g.get_tree().paused or recovery[i]>0: return false
    var p: Vector2=g.hero.position
    var side: int=g.facing
    match g.character:
        "An":
            if i==0:
                g.flourish.play(g.Flourish.SWEEP,p+Vector2(-side*32,-8),-side,85)
                g.spawn_bolt(p,Vector2(-side*580,0),true,3)
            else:
                g.hero.move_and_collide(Vector2(side*66,0))
                g.i_frames=maxf(g.i_frames,0.45)
                g._skill_damage(82,2)
        "Kha":
            if i==0:
                for direction in [-1,1]: g.spawn_bolt(p,Vector2(direction*530,0),true,2)
            else:
                g.shield_cooldown=maxf(0,g.shield_cooldown-2.5)
                g.burst_cooldown=maxf(0,g.burst_cooldown-2.5)
        "Linh":
            if i==0: g._arrow(Vector2(side*720,-320),4)
            else:
                g.hero.move_and_collide(Vector2(-side*70,0))
                g._arrow(Vector2(side*805,-15),2)
    recovery[i]=4.0 if i==0 else 7.0
    if i==0 and g.posts.inherits_sample(1): recovery[i]-=0.7
    if i==1 and g.posts.inherits_sample(5): recovery[i]-=1.0
    if i==1 and g.posts.inherits_sample(22): g.posts.cooldown=maxf(0,g.posts.cooldown-1)
    g.sound.play_cue("cast",1.18 if i==0 else 0.87)
    g._burst(g.hero.position,Color("#b1e3d1") if i==0 else Color("#ecbd88"),11,115)
    g._say(ARTS[g.character][i+2],1.4)
    print("ECLIPSE FAMILY ART: ",g.character," / ",ARTS[g.character][i+2])
    g._update_hud()
    return true
