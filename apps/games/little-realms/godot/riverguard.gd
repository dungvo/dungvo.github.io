extends Node3D
# The yard owns the sign. The river owns its actors only while the player is there.
const Art=preload("res://ink.gd")
const World=preload("res://floodplain.gd")
const Plan=preload("res://estate.gd")
const Map=preload("res://basin.gd")
const F=Plan.TINY
const CLANS=["Kiến lửa","Kiến đen","Kiến vàng"]
const ROUTE=["Bến Cỏ May","Bến Gạo","Cổng làng"]
const RIVALS=["Muỗi kim","Ruồi giáp","Muỗi Chúa"]
const FOE_HP=[6,9,18]
const LIFE=[6,10,7]
const WARN=1.74
const RED=2.38
const REST=2.58
var g
var tour
var clan=-1
var stage=0
var won=false
var medals=0
var lead=0
var hold=0.
var hp=0
var rival=0
var phase="pick"
var cooldown=0.
var shield=0.
var refill=0.
var clock=0.
var attack="wait"
var strike_at=Vector2.ZERO
var burst=0.
var impact=Vector3.ZERO
var missed=false
var arrow=0.
var origin=Vector3.ZERO
var flash=0.
var troop=[]
var next_target=[]
var rail=0.
var choices=[]
var guard_btn=Button.new()
var replay_btn=Button.new()
var overlay=Control.new()
var bonus=0
var notice=""
var timer=0.
var player_hit=0.
var last_move=false
var view_offset=Vector2.ZERO
var last_meter=""

func install(c,o):
 g=c
 tour=o
 overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
 g.hud.add_child(overlay)
 overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 overlay.draw.connect(meter)
 for j in 3:
  var b=Button.new()
  g.button(g.hud,b,CLANS[j]+"\n"+["Đánh mạnh","Nhiều máu","Đỡ để hồi"][j],choose.bind(j))
  b.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
  b.grow_vertical=Control.GROW_DIRECTION_BEGIN
  b.custom_minimum_size=Vector2(225,99)
  b.position+=Vector2(-387+j*239,-134)
  for state in ["normal","hover","pressed"]:
   b.add_theme_stylebox_override(state,g.box(["943224f7","203850fa","99511ffa"][j] if state=="normal" else "217d70"))
   b.add_theme_color_override("font_color" if state=="normal" else "font_"+state+"_color",Color("fff7d0"))
  choices.append(b)
 g.button(g.hud,guard_btn,"Khiên",defend)
 guard_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
 guard_btn.grow_horizontal=Control.GROW_DIRECTION_BEGIN
 guard_btn.grow_vertical=Control.GROW_DIRECTION_BEGIN
 guard_btn.custom_minimum_size=Vector2(219,82)
 guard_btn.position-=Vector2(51,147)
 g.button(g.hud,replay_btn,"Đổi gia tộc",replay,true)
 replay_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
 replay_btn.grow_vertical=Control.GROW_DIRECTION_BEGIN
 replay_btn.custom_minimum_size=Vector2(211,76)
 replay_btn.position+=Vector2(261,-148)
 hide_controls()

func hide_controls():
 for item in choices:item.hide()
 guard_btn.hide()
 overlay.hide()
 replay_btn.hide()

func at_post():
 g.big=true
 g.factor=Plan.U
 g.hero.position=Map.xyz(Plan.SPOTS[19]*Plan.U)
 g.yaw=0.
 g.pitch=Plan.VIEW[19]
 g.eyes=false
 g.hero.rotation.y=0.
 g.refresh(true)
 g.save_game()
 print("POST_READY")

func go_post():
 if tour.kind!=0 or g.paused or g.anim!="":return
 g.set_pin(36)

func outside():
 var yard=g.grove.home
 yard.victory_arch.visible=won
 yard.pennant.rotation.y=.23*sin(g.elapsed*2.9)
 if tour.kind!=8:hide_controls()

func post_hud():
 g.title.text="Trạm Kiến"
 g.action.text="Thu nhỏ" if g.big else ("Thăm đội kiến" if stage==3 else "Vào trạm")
 g.hint.text="Dưới cờ đỏ có tiếng gọi cứu viện."
 if stage>0 and stage<3:g.hint.text="Đội hộ tống đang chờ bạn."
 if won:g.hint.text="Thu nhỏ để gọi kiến." if g.big else "Gọi đội kiến để đi cùng bạn."

func record(cfg):
 var info={"v":1,"clan":clan,"post":stage,"medals":medals,"lead":lead,"life":hp}
 for k in info:cfg.set_value("riverguard",k,info[k])

func restore(cfg):
 if cfg.get_value("riverguard","v",0)!=1:return
 clan=clampi(int(cfg.get_value("riverguard","clan",-1)),-1,2)
 stage=clampi(int(cfg.get_value("riverguard","post",0)),0,3) if clan>=0 else 0
 medals=clampi(int(cfg.get_value("riverguard","medals",0)),0,7)
 lead=clampi(int(cfg.get_value("riverguard","lead",0)),0,2)
 if stage==3:medals|=1<<clan
 won=medals!=0
 if clan>=0:
  hp=clampi(int(cfg.get_value("riverguard","life",LIFE[clan])),0,LIFE[clan])
  if hp==0:hp=LIFE[clan]

func prepare():
 var z=World.new()
 if z.build_route(g.grove.home):return z
 z.free()
 g.say("Chưa vào được trạm.")
 return null

func enter_zone():
 if clan>=0 and hp==0:hp=LIFE[clan]
 g.pitch=.338
 g.tilt=g.pitch
 next_target=[]
 troop=[]
 for i in 2:
  troop.append(World.BANK[mini(stage,2)])
 reset_round()
 print("GUARD_ENTER ",clan," ",stage," ",medals)

func reset_round():
 hold=0.
 phase="pick" if clan<0 else ("won" if stage==3 else "trail")
 tour.local=World.BANK[stage]+Vector2.DOWN*(1.53 if stage==0 else 0.)
 view_offset=tour.local
 g.hero.rotation.y=0.
 g.yaw=0.
 g.orbit=0.
 attack="wait"
 shield=0.
 refill=0.
 burst=0.
 cooldown=0.
 arrow=0.
 flash=0.
 player_hit=0.
 notice=""
 timer=0.
 clock=0.
 next_target.clear()
 rail=float(stage)
 last_move=false
 g.vel=Vector3.ZERO
 place()

func place():
 g.hero.position=tour.anchor+World.point(tour.local,.11 if clan<0 else .802+.044*sin(g.elapsed*10.))*F

func choose(i):
 if g.paused or tour.kind!=8 or phase!="pick" or i<0 or i>2:return
 clan=i
 hp=LIFE[i]
 reset_round()
 g.save_game()
 announce(CLANS[i]+" sẵn sàng qua cầu!",1.45)
 print("GUARD_CLAN ",clan," ",hp)

func replay():
 if g.paused or tour.kind!=8 or phase!="won":return
 stage=0
 clan=-1
 hp=0
 reset_round()
 g.save_game()
 print("GUARD_REPLAY ",medals)

func announce(msg,period=1.):
 notice=msg
 timer=period

func help_text():
 return "ĐÀN KIẾN VƯỢT LŨ   •   TRẠM 20\n\nChọn kiến bằng nút hoặc phím 1, 2, 3.\nKéo cần hoặc nhấn nút vàng để tới bến.\nRa khỏi vòng đỏ hoặc dùng Khiên (E).\nKhi địch hạ thấp, chạm Bắn hạt (Space).\nĐỡ đúng nhịp để cả đàn phản công.\nC hoặc Trở ra đưa bạn về luống củ mì.\n\nCờ đã nhận   "+flags()

func flags():
 var count=0
 for i in 3:count+=int((medals&(1<<i))!=0)
 return str(count)+"/3"

func foe_center():
 return World.BANK[mini(3,stage+1)]+Vector2(0,-1.27)

func foe_pos():
 var p=World.point(foe_center(),1.4+float(stage)*.29)
 var t=g.elapsed
 p+=Vector3(1.14*sin(t*1.53),.18*sin(t*3.),.28*cos(t))
 if phase!="battle":return p
 if attack=="mark":
  p.y+=1.15*(1.-clock/WARN)
 elif attack=="dive":
  var u=clampf(1.-clock/.55,0.,1.)
  p.y+=1.15
  p=p.lerp(World.point(strike_at,.85),sin(PI*u))
 elif attack=="low":
  p.y=.74+.097*cos(t*4.)
 p.y+=flash*1.55
 return p

func exposed():
 return stage<2 or (attack=="low" and not missed)

func go():
 next_target.clear()
 var pos=tour.local
 var b=World.BANK[stage+1]
 # Rejoin the route from any previously rescued island, including the middle of a bridge.
 var resume_at=stage+1
 for i in range(stage+1,-1,-1):
  if pos.distance_to(World.BANK[i])<=World.RAD[i]-.48:
   resume_at=i
   break
  if i>0:
   var q=Geometry2D.get_closest_point_to_segment(pos,World.BANK[i-1],World.BANK[i])
   if pos.distance_to(q)<=World.HALF-.405:
    next_target.append(q)
    resume_at=i
    break
 for i in range(resume_at,stage+1):next_target.append(World.BANK[i])
 next_target.append(b+Vector2.DOWN*2.54)
 print("GUARD_MOVE ",stage)

func act():
 if tour.kind!=8 or g.paused or hold>0.:return
 match phase:
  "pick":
   announce("Chọn bạn đồng hành bên dưới.")
  "won":
   tour.leave()
   print("GUARD_HOME ",medals)
  "lost":
   hp=LIFE[clan]
   reset_round()
   g.save_game()
   print("GUARD_RETRY ",stage)
  "trail":
   if next_target.is_empty():go()
   else:next_target.clear()
  "battle":
   if cooldown>0.:return
   if not exposed():
    announce("Đỡ cú lao để phá lớp giáp!",.79)
    print("GUARD_ARMOR")
    return
   cooldown=.59
   arrow=.39
   origin=World.point(tour.local,2.29)
   var d=tour.local.direction_to(foe_center())
   g.hero.rotation.y=atan2(-d.x,-d.y)
   print("GUARD_SHOT ",stage)
  "safe":
   evacuate()

func defend():
 if g.paused or tour.kind!=8 or phase!="battle" or refill>0.:return
 shield=1.5
 refill=2.05
 print("GUARD_SHIELD ",stage)

func fight():
 phase="battle"
 next_target.clear()
 attack="wait"
 rival=FOE_HP[stage]
 clock=1.76
 shield=0.
 refill=0.
 arrow=0.
 cooldown=0.
 timer=0.
 g.yaw=0.
 g.pitch=.367
 g.hero.rotation.y=0.
 print("GUARD_BATTLE ",stage," ",rival)

func hit(n):
 if phase!="battle":return
 rival=maxi(0,rival-n)
 flash=.29
 burst=.47
 impact=foe_pos()
 print("GUARD_HIT ",stage," ",rival)
 if rival==0:
  phase="safe"
  hold=.76
  attack="wait"
  arrow=0.
  shield=0.
  next_target.clear()
  timer=0.
  print("GUARD_SAFE ",stage)

func evacuate():
 hold=.34
 if stage<2:
  troop[stage]=World.BANK[stage+1]+Vector2(-2.63,-1.)
 stage+=1
 rail=float(stage-1)
 phase="won" if stage==3 else "trail"
 tour.local=World.BANK[stage]
 view_offset=tour.local
 g.yaw=0.
 g.hero.rotation.y=0.
 place()
 hp=mini(hp+2,LIFE[clan])
 timer=0.
 if stage==3:
  won=true
  lead=clan
  medals|=1<<clan
  print("GUARD_VICTORY ",medals)
 else:
  announce("Cầu đã nối. Có thêm một đồng đội!",1.75)
  print("GUARD_RESCUE ",stage)
 g.save_game()

func resolve_dive():
 attack="low"
 clock=REST
 var inside=tour.local.distance_to(strike_at)<RED
 bonus=0
 missed=inside and shield<=0.
 if inside and shield<=0.:
  hp=maxi(0,hp-(3 if stage==2 else 2))
  player_hit=.49
  announce("Trúng đòn! Đợi nhịp tiếp theo." if stage==2 else "Trúng đòn! Bắn trả ngay.",1.)
  print("GUARD_HURT ",hp)
  if hp==0:
   phase="lost"
   attack="wait"
   arrow=0.
   timer=0.
   print("GUARD_LOST ",stage)
   return
 elif shield>0.:
  if clan==2:hp=mini(LIFE[clan],hp+2)
  announce("Đỡ trúng! Cả đội phản công.",1.02)
  print("GUARD_PARRY ",stage)
  bonus=stage
  hit(1+stage)
 else:
  announce("Né đẹp! Bắn hạt ngay.",.95)
  print("GUARD_DODGE ",stage)
 if phase=="battle":print("GUARD_OPEN ",stage)

func update_fight(dt):
 if arrow>0.:
  arrow=maxf(0.,arrow-dt)
  if arrow<=0.:
   hit(3 if clan==0 else 2)
   if phase!="battle":return
 var previous=clock
 clock-=dt
 if attack=="mark" and previous>.64 and clock<=.64:print("GUARD_CUE ",stage)
 if clock>0.:return
 match attack:
  "wait":
   attack="mark"
   strike_at=tour.local
   clock=WARN
   print("GUARD_MARK ",stage)
  "mark":
   attack="dive"
   clock=.55
  "dive":resolve_dive()
  "low":
   attack="wait"
   clock=.93 if stage==2 else 1.43

func move(dt,motion):
 if hold>0.:
  hold=maxf(0.,hold-dt)
  if hold==0.:print("GUARD_READY ",phase," ",stage)
 cooldown=maxf(0.,cooldown-dt)
 shield=maxf(0.,shield-dt)
 refill=maxf(0.,refill-dt)
 burst=maxf(0.,burst-dt)
 flash=maxf(0.,flash-dt)
 timer=maxf(0.,timer-dt)
 player_hit=maxf(0.,player_hit-dt)
 rail=move_toward(rail,float(stage),dt*1.23)
 var old=tour.local
 if phase in ["trail","battle","safe"]:
  if motion.length()>.12:
   next_target.clear()
   var dest=tour.local+motion.rotated(-g.orbit)*8.7*dt
   if phase=="trail":tour.local=World.stop_edge(dest,stage+1 if rail>=stage-.05 else stage)
   else:tour.local=foe_center()+(dest-foe_center()).limit_length(World.RAD[stage+1]-1.93)
  elif not next_target.is_empty() and rail>=stage-.05:
   tour.local=tour.local.move_toward(next_target.front(),dt*7.3)
   if tour.local.distance_squared_to(next_target.front())<.0001:next_target.pop_front()
  if phase=="trail" and tour.local.distance_to(World.BANK[stage+1])<2.92:fight()
  if phase=="battle":update_fight(dt)
 var v=tour.local-old
 last_move=v.length_squared()>.000001
 if last_move:
  g.hero.rotation.y=lerp_angle(g.hero.rotation.y,atan2(-v.x,-v.y),1.-exp(-dt*13.))
  if not next_target.is_empty():g.yaw=lerp_angle(g.yaw,atan2(-v.x,-v.y)*.59,1.-exp(-dt*6.))
 g.vel=World.point(v)*F/maxf(.001,dt)
 g.hero.animate(dt,Vector3.ZERO,true)
 place()
 for i in mini(stage,2):
  var wanted=tour.local+Vector2(-1.27 if i==0 else 1.27,1.71+.28*i)
  var q=World.stop_edge(wanted,mini(3,stage+1))
  troop[i]=World.stop_edge(troop[i].move_toward(q,dt*10.4),mini(stage+1,3))

func render(snap,dt):
 if not g.world_env:return
 var reg=g.world_env
 reg.fog_light_color=Color("a3dacb")
 reg.background_color=Color("ffebac")
 reg.fog_density=.024
 reg.ambient_light_energy=.424
 var t=g.elapsed
 var mode=g.mode
 var car=clan>=0
 var ease=1. if snap else 1.-exp(-7.5*dt)
 var yaw=g.yaw
 var pitch=clampf(g.pitch,.23,.92)
 var aim=tour.local
 var dist=[10.2,12.1,15.8][mode]
 if phase=="pick":
  aim=World.BANK[0]+Vector2(0,-.56)
  dist=9.9
  pitch=.422
  yaw=0.
 elif phase in ["battle","safe","lost"]:
  aim=aim.lerp(foe_center(),.48)
  pitch=maxf(pitch,.498)
  yaw+=.71 if stage==2 else .57
  dist+=2.31 if stage==2 else 1.19
 elif phase=="trail":
  aim+=Vector2(0,-2.22).rotated(-yaw)
 elif phase=="won":
  aim=World.BANK[3]+Vector2(0,-1.92)
  dist=12.2
  pitch=.42
  yaw=-.18
 g.dist=lerpf(g.dist,dist,ease)
 view_offset=view_offset.lerp(aim,ease)
 g.orbit=lerp_angle(g.orbit,yaw,ease)
 g.tilt=lerpf(g.tilt,pitch,ease)
 var axis=Vector3(0,sin(g.tilt),cos(g.tilt)).rotated(Vector3.UP,g.orbit)
 var cam=g.camera
 var focus=tour.anchor+World.point(view_offset,1.36)*F
 cam.near=.018
 cam.far=43.
 cam.position=focus+axis*g.dist*F
 cam.look_at(focus,Vector3.UP)
 g.hero.scale=Vector3.ONE*F
 g.hero.visible=phase!="pick"
 tour.shadow.visible=g.hero.visible
 tour.shadow.position=tour.anchor+World.point(tour.local,.123)*F
 tour.shadow.scale=Vector3(2.04,.017,2.41)*F
 if car:
  for s in [-1,1]:
   g.hero.parts[s][0].rotation=Vector3(1.23,0,.72*s)
   g.hero.parts[s][1].rotation.x=-1.33
   g.hero.parts[s][3].rotation.x=.66+(.81 if arrow>0. else 0.)
 g.hero.rotation.z=player_hit*.44*sin(player_hit*26.)
 tour.zone.draw_encounter(self,t)

func hud():
 g.home_button.hide()
 g.pace_button.hide()
 g.map_button.text="Cách chơi"
 g.backpack.hide()
 overlay.visible=not g.paused and clan>=0
 if overlay.visible:
  var info=str(hp,"/",stage,"/",clan,"/",rival,"/",phase)
  if last_meter!=info or player_hit>0. or last_meter.ends_with("!"):
   last_meter=info+("!" if player_hit>0. else "")
   overlay.queue_redraw()
 g.status.text="1/100    •    TRẠM KIẾN    /    "+("GIA TỘC" if clan<0 else CLANS[clan].to_upper())
 g.action.visible=not g.paused and phase!="pick"
 for b in choices:b.visible=not g.paused and phase=="pick"
 guard_btn.visible=not g.paused and phase=="battle"
 replay_btn.visible=not g.paused and phase=="won"
 guard_btn.disabled=refill>0.
 guard_btn.text="Khiên" if refill<=0. else ("Đang đỡ" if shield>0. else "Chờ %.1f"%refill)
 g.action.disabled=hold>0.
 match phase:
  "pick":
   g.title.text="Chọn kiến để cưỡi"
   g.hint.text="Hộ tống hai kiến thợ về làng."
  "trail":
   g.title.text=ROUTE[stage]+"   •   "+str(stage)+"/2"
   g.hint.text="Qua cầu, tìm người mắc kẹt." if stage<2 else "Giữ khiên khi vòng đỏ thu nhỏ."
   if timer>0.:g.hint.text=notice
   g.action.text=("Qua cầu" if stage<2 else "Đến cổng") if next_target.is_empty() else "Dừng lại"
  "battle":
   g.title.text=RIVALS[stage]+"    "+str(rival)+"/"+str(FOE_HP[stage])
   g.action.text="Bắn hạt" if exposed() else "Giáp kín"
   g.action.disabled=cooldown>0. or not exposed()
   g.hint.text="Né vòng đỏ hoặc bật khiên!"
   if attack=="mark" and clock>.77:g.hint.text="Vòng đỏ! Chờ vòng vàng co lại."
   elif attack in ["mark","dive"]:g.hint.text="Bật khiên ngay!"
   elif attack=="low":g.hint.text="Địch hạ thấp! Bắn ngay!" if exposed() else "Cần né hoặc đỡ đòn lao."
   elif stage==2:g.hint.text="Chờ đòn lao rồi phản công."
   else:g.hint.text="Chạm Bắn hạt để đẩy lùi địch."
   if timer>0.:g.hint.text=notice
   if attack=="mark" and clock<=.77:guard_btn.text="Đỡ ngay!" if refill<=0. else guard_btn.text
  "safe":
   g.title.text="Đường về đã mở"
   g.hint.text="Cắt tơ để kiến thợ đi cùng." if stage<2 else "Thổi tù và để báo tin về làng."
   g.action.text="Cứu kiến" if stage<2 else "Thổi tù và"
  "lost":
   g.title.text="Giữ vững đội hình!"
   g.hint.text="Hết máu. Thử lại từ bến vừa qua."
   g.action.text="Thử lại"
  "won":
   g.title.text="Đàn kiến đã về!"
   g.hint.text="Đã có tù và   •   Cờ "+flags()
   g.action.text="Về vườn"

func meter():
 if clan<0 or phase=="pick":return
 var w=overlay.size.x*.5
 var c=overlay
 var total=LIFE[clan]
 Art.tile(c,Rect2(w-168,22,336,86),"102e35f2",25,"c2eaccba",2,6)
 Art.glyph(c,"heart",Vector2(w-134,51),39,"ff826b" if hp>2 else "ff493f")
 Art.label(c,str(hp)+"/"+str(total),w-109,51,66,22,"fff5db",true)
 var bar=182./total
 for i in total:
  Art.tile(c,Rect2(w-37+i*bar,41,bar-3,20),("79eac0" if hp>2 else "ff8e72") if i<hp else "4a5455",5)
 for i in 3:
  var x=w-109+i*109.
  if i<2:c.draw_line(Vector2(x+9,85),Vector2(x+100,85),Color("f8cd67" if i<stage else "42615d"),4.,true)
  Art.circ(c,x,85,10,"fcd374" if i<stage else "284d48")
  Art.ring(c,x,85,9,"ffda76" if i<=stage else "83b8ae",2.)
  if i<stage:Art.glyph(c,"check",Vector2(x,85),16,"113435")
  elif i==stage:Art.glint(c,x,85,7,"ffdb73")
 if phase=="battle":
  Art.tile(c,Rect2(w-155,114,310,48),"331f30f4",17,"ea9974",2)
  Art.glyph(c,"sword",Vector2(w-130,138),30)
  Art.tile(c,Rect2(w-104,130,166,16),"653d46",7)
  Art.tile(c,Rect2(w-104,130,166.*rival/FOE_HP[stage],16),"ff735f",7)
  Art.label(c,str(rival)+"/"+str(FOE_HP[stage]),w+68,137,79,20,"fff1da",true,true)
 if player_hit>0.:
  c.draw_rect(Rect2(Vector2.ZERO,overlay.size),Color(1.,.26,.14,player_hit*.36),false,20.)
