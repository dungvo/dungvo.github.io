extends Node3D
# Optional P04 journey. Progress is independent of the ant, pond and pipe visits.
const World=preload("res://festival.gd")
const SkyGarden=preload("res://nocturne.gd")
const Plan=preload("res://estate.gd")
const Map=preload("res://basin.gd")
const TUNES=[[0,2,1],[1,0,2,0]]
const NOTE_SEC=.88
const JUMP_SEC=.81
var g
var tour
var yard=SkyGarden.new()
var evening=false
var exposure=0.
var stage=0
var finished=false
var rung=0
var clock=0.
var playhead=-1.
var echo=-1.
var choice=-1
var entry=0
var solving=false
var jump=-1.
var source=Vector3.ZERO
var exact=false
var carry=Vector2.ZERO
var misses=0
var was_safe=false
var glow_run=0.
var rest=0.
var stride_dir=Vector2.ZERO
var time_btn=Button.new()
var festival_btn=Button.new()
var run_btn=Button.new()
var notes=[]
var replay_btn=Button.new()
var memory=[]
var best=0
var racing=false
var slips=0
var personal_best=-1
var deck=RandomNumberGenerator.new()
var display=Control.new()
var dock=Control.new()
var flash=0.
var win_fx=[]
var burst_root=Node3D.new()
var ribbon=[]
var river=Node3D.new()

func install(c,owner_tour):
 g=c
 tour=owner_tour
 add_child(yard)
 yard.prepare_yard(g)
 g.button(g.hud,time_btn,"Đêm",switch_hour)
 time_btn.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
 time_btn.grow_horizontal=Control.GROW_DIRECTION_BEGIN
 time_btn.custom_minimum_size=Vector2(137,68)
 time_btn.position+=Vector2(-533,24)
 g.button(g.hud,festival_btn,"Đến khế",go_fruit,true)
 g.button(g.hud,run_btn,"Lướt sáng",boost,true)
 for item in [festival_btn,run_btn]:
  item.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
  item.grow_vertical=Control.GROW_DIRECTION_BEGIN
  item.custom_minimum_size=Vector2(182,76)
  item.position+=Vector2(261,-328)
 g.button(g.hud,replay_btn,"Chơi thêm",challenge,true)
 replay_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
 replay_btn.grow_vertical=Control.GROW_DIRECTION_BEGIN
 replay_btn.custom_minimum_size=Vector2(222,76)
 replay_btn.position+=Vector2(261,-147)
 deck.randomize()
 g.hud.add_child(display)
 display.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 display.mouse_filter=Control.MOUSE_FILTER_IGNORE
 display.draw.connect(paint_meter)
 display.add_child(dock)
 dock.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
 dock.position+=Vector2(-264,-222)
 dock.size=Vector2(528,89)
 dock.mouse_filter=Control.MOUSE_FILTER_IGNORE
 for i in 3:
  var note=Button.new()
  g.button(dock,note,str(i+1)+"  "+World.NAMES[i],press.bind(i))
  note.position=Vector2(i*178,0)
  note.custom_minimum_size=Vector2(168,83)
  for state in ["normal","hover","pressed","disabled"]:
   note.add_theme_stylebox_override(state,g.box(World.DYES[i] if state!="pressed" else "fffbd6"))
   note.add_theme_color_override("font_color" if state=="normal" else "font_"+state+"_color",Color("122635"))
  notes.append(note)
 add_child(burst_root)
 for j in 25:
  var spark=yard.o(0,0,0,.087,.28,.087,["ffdf75","83f4fa","fffebb"][j%3],Vector3.ZERO,burst_root)
  win_fx.append(spark)
 add_child(river)
 for j in 10:
  var dot=yard.o(0,0,0,.12,.12,.12,"83f4fa" if j%2 else "fffebb",Vector3.ZERO,river)
  ribbon.append(dot)
 reset_ui()
 burst_root.hide()
 river.hide()

func reset_ui():
 for b in [time_btn,festival_btn,run_btn,replay_btn,display,dock]:b.hide()

func won(k):
 return stage>=2 if k==6 else finished

func rewards():
 var text=""
 if stage>=2:text="Đốm đồng hành"
 if finished:text+="  •  Lướt sáng  •  Hội hoa đăng"
 return text

func save(cfg):
 cfg.set_value("festival","version",1)
 cfg.set_value("festival","evening",evening)
 cfg.set_value("festival","song",stage)
 cfg.set_value("festival","landing",4 if finished else rung)
 cfg.set_value("festival","best",best)
 cfg.set_value("festival","clean",personal_best)
 cfg.set_value("festival","parade",finished)

func restore(cfg):
 evening=cfg.get_value("festival","evening",false)==true
 stage=clampi(int(cfg.get_value("festival","song",0)),0,2)
 rung=clampi(int(cfg.get_value("festival","landing",0)),0,4) if stage==2 else 0
 finished=cfg.get_value("festival","parade",false)==true and rung==4
 best=clampi(int(cfg.get_value("festival","best",0)),0,8)
 personal_best=clampi(int(cfg.get_value("festival","clean",-1)),-1,4)
 exposure=float(evening)

func switch_hour():
 if g.paused or tour.kind!=0 or g.anim!="":return
 evening=not evening
 g.save_game()
 print("FEST_HOUR ",evening)
 g.say("Đom đóm dẫn đường đến khế sao." if evening and stage<2 else "Đèn vừa lên trong vườn." if evening else "Nắng đã về.")

func go_fruit():
 if g.paused or tour.kind!=0 or g.anim!="":return
 var id=34 if not won(6) else 35
 if tour.near()==id-28:g.guide()
 else:g.set_pin(id)

func boost():
 if not finished or g.paused or g.big or g.anim!="" or tour.kind!=0 or rest>0.:return
 g.reset_input()
 g.pin=-1
 glow_run=.96
 rest=3.6
 # A stationary tap launches in camera direction. Steering and collision stay active.
 stride_dir=Vector2.UP.rotated(-g.yaw)
 for dot in ribbon:dot.position=g.hero.position+Vector3.UP*.26
 print("FEST_DASH ",tour.mount)

func reset_action():
 memory.clear()
 racing=false
 misses=0
 if finished:rung=4
 playhead=-1.
 echo=-1.
 solving=false
 entry=0
 jump=-1.
 flash=0.
 glow_run=0.
 clock=0.
 carry=Vector2.ZERO
 was_safe=false
 river.hide()
 burst_root.hide()
 reset_ui()

func visit(k):
 if g.big:g.resize_here()
 elif k==7 and not won(6):
  g.say("Cần ánh sáng của Đốm ở cây khế.")
  g.set_pin(34)
 else:tour.enter(k)

func prepare(k):
 var zone=World.new()
 if not zone.build_habitat(k,g.grove.home):
  zone.free()
  g.say("Chưa vào được. Bạn vẫn ở vườn.")
  return null
 return zone

func enter_zone():
 reset_action()
 g.pitch=.32 if tour.kind==6 else .51
 g.tilt=g.pitch
 tour.local=World.MOUTHS[tour.kind-6]
 if tour.kind==7 and finished:rung=4
 update_position()

func clamp_position(p):
 if tour.kind==7:
  var center=Map.flat(World.seed_position(rung,clock))
  return center+(p-center).limit_length(World.radius(rung)-.37)
 # Three chimes have solid bases. Slide around them and keep the dais reachable.
 var pt=p.limit_length(6.68)
 for i in 3:
  var base=Vector2((i-1)*3.2,-2.18 if i!=1 else -3.35)
  if pt.distance_squared_to(base)<1.26:
   var d=pt-base
   pt=base+(d.normalized() if d.length()>.001 else Vector2.DOWN)*1.13
 return pt

func update_position():
 var at=Map.xyz(tour.local,.153)
 if tour.kind==7:
  at=World.seed_position(rung,clock)+Map.xyz(carry)
  if jump>=0.:at=arc_point()
  tour.local=Map.flat(at)
 g.hero.position=tour.anchor+at*Plan.TINY

func pattern():
 if not memory.is_empty():return memory
 return TUNES[stage] if stage<2 else []

func challenge():
 if g.paused or not replay_btn.visible:return
 g.hint_time=0.
 if tour.kind==6:
  # Replays use a separate sequence. Keep the rescued firefly and rewards.
  memory.clear()
  for i in clampi(best+1,4,8):
   var col=deck.randi_range(0,2)
   if not memory.is_empty() and col==memory.back():col=(col+1+deck.randi_range(0,1))%3
   memory.append(col)
  tour.target=World.DAIS
  g.yaw=0.
  g.reset_input()
  print("FEST_MEMORY ",memory.size())
 elif tour.kind==7:
  racing=true
  rung=0
  misses=0
  slips=0
  jump=-1.
  carry=Vector2.ZERO
  clock=0.
  g.yaw=0.
  g.pitch=.51
  update_position()
  print("FEST_RACE")
 replay_btn.hide()

func play():
 if pattern().is_empty() or playhead>=0.:return
 g.hint_time=0.
 solving=true
 entry=0
 echo=-1.
 choice=-1
 playhead=0.
 g.yaw=0.
 g.pitch=.268
 g.reset_input()
 tour.target=null
 print("FEST_PATTERN ",stage)

func lit_id():
 if echo>0.:return choice
 if playhead<0. or pattern().is_empty():return -1
 var n=floori(playhead/NOTE_SEC)
 return pattern()[n] if n<pattern().size() and fmod(playhead,NOTE_SEC)<NOTE_SEC*.77 else -1

func press(i):
 if g.paused or tour.kind!=6 or not solving or playhead>=0. or pattern().is_empty():return
 choice=i
 echo=.29
 if i!=pattern()[entry]:
  entry=0
  g.say("Khác nhịp rồi. Xem lại đèn nhé!")
  print("FEST_RETRY ",stage)
  return
 g.hint_time=0.
 entry+=1
 print("FEST_NOTE ",stage," ",entry)
 if entry!=pattern().size():return
 entry=0
 if not memory.is_empty():
  best=maxi(best,memory.size())
  memory.clear()
  solving=false
  g.say("Đốm nhớ được "+str(best)+" tín hiệu!")
  flash=1.25
  g.save_game()
  print("FEST_BEST ",best)
  return
 stage+=1
 flash=1.26
 solving=false
 if stage==2:
  evening=true
  g.say("Đốm tự do rồi! Hẹn ở Bến Mít.")
  print("FEST_FRIEND")
 else:g.say("Nụ khế hé mở! Còn một nhịp nữa.")
 g.save_game()

func tide():
 # A pulse travels along the sap. The target segment lights up on the crest.
 return .5+.5*cos(1.86*clock+1.49*rung)

func threshold():
 return maxf(.13,.50-.14*misses)

func safe():
 return tide()>=threshold()

func jump_now():
 if jump>=0. or rung>=4:return
 g.hint_time=0.
 source=World.seed_position(rung,clock)+Map.xyz(carry)
 exact=safe()
 jump=0.
 var d=World.SEEDS[rung+1]-source
 g.hero.rotation.y=atan2(-d.x,-d.z)
 g.yaw=0.
 g.pitch=.51
 g.reset_input()
 print("FEST_LAUNCH ",rung," ",exact)

func arc_point():
 var t=clampf(jump/JUMP_SEC,0.,1.)
 var goal=World.seed_position(rung+1,clock)
 if not exact:
  # Bounce to the current platform. Never advance or lose a save on a miss.
  goal=World.seed_position(rung,clock)
  return source.lerp(goal,t)+Vector3(0,1.15,-1.47)*sin(PI*t)
 return source.lerp(goal,t)+Vector3.UP*7.92*t*(1.-t)

func guide():
 if tour.kind==6:
  if won(6) and memory.is_empty():tour.leave()
  elif tour.target!=null:tour.target=null
  elif tour.local.distance_to(World.DAIS)>1.75:tour.target=World.DAIS
  else:play()
 elif finished and not racing:
  tour.leave()
  if not g.big and Map.allows(g.where(),true,g.opened):
   tour.auto_next=17
   g.resize_here()
  else:g.set_pin(17)
 elif rung<4:jump_now()
 else:
  finished=true
  evening=true
  flash=1.55
  g.say("Cả vườn sáng đèn. Đã học lướt sáng!")
  g.save_game()
  print("FEST_PARADE")

func move(dt,motion):
 var old=tour.local
 clock+=dt
 echo-=dt
 if playhead>=0.:
  playhead+=dt
  if playhead>=pattern().size()*NOTE_SEC:
   playhead=-1.
   print("FEST_LISTEN ",stage)
 if tour.kind==6:
  if motion.length()>.1:
   tour.target=null
   if solving:
    solving=false
    playhead=-1.
  if tour.target!=null:
   tour.local=tour.local.move_toward(tour.target,dt*5.6)
   g.yaw=lerp_angle(g.yaw,0.,1.-exp(-dt*6.))
   if tour.local.distance_to(tour.target)<.15:
    tour.target=null
    print("FEST_DAIS")
    if not memory.is_empty():play()
  elif not solving:
   tour.local=clamp_position(tour.local+motion.rotated(-g.yaw)*(7.8 if g.running else 4.68)*dt)
 elif jump>=0.:
  jump+=dt
  if jump>=JUMP_SEC:
   jump=-1.
   carry=Vector2.ZERO
   if exact:
    rung+=1
    flash=.56
    misses=0
    print("FEST_LAND ",rung)
    if racing and rung==4:
     racing=false
     personal_best=maxi(personal_best,4-slips)
     g.say("Nhảy chuẩn ngay lần đầu    "+str(4-slips)+"/4")
     print("FEST_RECORD ",personal_best)
    g.save_game()
   else:
    if misses==0:slips+=1
    misses=mini(3,misses+1)
    g.say("Chờ vòng sáng xanh rồi nhảy.")
    print("FEST_BOUNCE ",rung)
 elif rung<4 or finished:
  carry=(carry+motion.rotated(-g.yaw)*dt*3.71).limit_length(World.radius(rung)-.42)
 if tour.kind==7 and jump<0. and rung<4:
  if safe()!=was_safe:
   was_safe=safe()
   if was_safe:print("FEST_GO ",rung)
 update_position()
 g.vel=Map.xyz(tour.local-old)*Plan.TINY/maxf(dt,.001)
 g.hero.animate(dt,g.vel/Plan.TINY if jump<0. else Vector3.ZERO,jump<0.)
 if jump>=0.:
  for side in [-1,1]:
   g.hero.parts[side][3].rotation.x=1.16*sin(PI*jump/JUMP_SEC)
   g.hero.parts[side][0].rotation.x=.68*side
 if g.elapsed-g.save_time>1. and (tour.local-old).length()>.01 and jump<0. and tour.kind==6:g.save_game()

func fx(dt):
 flash=maxf(0.,flash-dt)
 burst_root.visible=flash>0. and tour.kind>=6
 if burst_root.visible:
  burst_root.position=g.hero.position+Vector3.UP*.24
  burst_root.scale=Vector3.ONE*Plan.TINY
  var x=1.-minf(1.,flash/1.26)
  for i in win_fx.size():
   var a=2.4*i
   var d=(.15+3.2*x)*(1. if i%3 else .62)
   var n=win_fx[i]
   n.position=Vector3(d*cos(a),x*(7.+i%5-8.*x),d*sin(a))
   n.rotation.z=a+x*6.
   n.scale=Vector3.ONE*(1.-x)
 river.visible=glow_run>0. and tour.kind==0
 if river.visible:
  for i in range(ribbon.size()-1,-1,-1):
   var n=ribbon[i]
   n.position=ribbon[i-1].position if i>0 else g.hero.position+Vector3.UP*.318
   n.scale=Vector3.ONE*(1.-.071*i)

func illuminate(dt,snap):
 var target=float(evening)
 exposure=target if snap else move_toward(exposure,target,dt*.88)
 yard.illuminate(g,exposure,won(6),finished,glow_run>0.)
 fx(dt)

func render(snap,dt):
 var t=g.elapsed
 var fc=Plan.TINY
 var p=g.hero.position
 var k=tour.kind
 var focus=p+Vector3.UP*1.26*fc
 var ease=1. if snap else 1.-exp(-dt*7.6)
 g.orbit=lerp_angle(g.orbit,g.yaw,ease)
 g.tilt=lerpf(g.tilt,clampf(g.pitch,-.18 if k==6 else .13,1.),ease)
 var arm=[7.08,8.87,10.7][g.mode] if k==6 else [8.7,10.3,11.8][g.mode]
 g.dist=lerpf(g.dist,arm,ease)
 var axis=Vector3(0,sin(g.tilt),cos(g.tilt)).rotated(Vector3.UP,g.orbit)
 var len_arm=g.dist
 if k==6:
  for i in range(1,19):
   var sample=tour.local+Map.flat(axis)*len_arm*i/18.
   var clear_rear=sample.y>6. and absf(sample.x)<2.6
   if sample.length()>(12.6 if clear_rear else 8.72):
    len_arm=maxf(1.,len_arm*(i-1)/18.)
    break
 var offset=axis*len_arm
 if k==6 and len_arm<4.2:offset.y=maxf(offset.y,sqrt(4.2*4.2-len_arm*len_arm))
 if k==7:
  # Dampen the jump vertically. The player must see both the feet and the moving target.
  var level=World.seed_position(rung,clock).y
  if jump>=0.:level=lerpf(source.y,World.seed_position(rung+1,clock).y,jump/JUMP_SEC)
  focus.y=lerpf(focus.y,tour.anchor.y+(level+1.24)*fc,.7)
  focus.z-=fc*1.19
 var cam=g.camera
 cam.near=.018
 cam.far=42.
 cam.position=focus+offset*fc
 cam.position.y=maxf(cam.position.y,tour.anchor.y+.24*fc)
 cam.look_at(focus,Vector3.UP)
 g.hero.show()
 g.hero.scale=Vector3.ONE*fc
 if g.world_env:
  var e=g.world_env
  e.fog_density=.052 if k==6 else .061
  e.fog_light_color=Color("9b4566" if k==6 else "d77b45")
  e.background_color=e.fog_light_color
  e.ambient_light_energy=.436
 var local_hero=(p-tour.anchor)/fc
 tour.zone.animate_habitat(t,self,local_hero)
 tour.shadow.position=Vector3(p.x,tour.anchor.y+(.181 if k==6 else World.seed_position(rung,clock).y+.053)*fc,p.z)
 if jump>=0.:tour.shadow.hide()

func external_hud():
 var ready_for_use=not g.paused and g.anim=="" and tour.kind==0
 time_btn.visible=ready_for_use
 time_btn.text="Bật ngày" if evening else "Bật đêm"
 var hidden_here=not ready_for_use or g.walking or Map.little(g.where())
 festival_btn.visible=not hidden_here and not finished and tour.near()!=(6 if stage!=2 else 7) and (evening or stage>0 or g.home_place()==0)
 festival_btn.text="Đến khế" if stage<2 else "Bến Mít"
 if not tour.quest_button.visible:festival_btn.position.y=g.pad.size.y-306.
 else:festival_btn.position.y=g.pad.size.y-408.
 run_btn.visible=ready_for_use and finished and not g.big and not g.walking
 run_btn.disabled=rest>0.
 run_btn.text="Lướt sáng" if rest<=0. else "Lướt %.1f"%rest
 replay_btn.visible=not g.paused and tour.kind in [6,7] and won(tour.kind) and memory.is_empty() and not racing
 display.visible=not g.paused and tour.kind in [6,7]
 dock.visible=display.visible and tour.kind==6 and solving
 if display.visible:display.queue_redraw()

func outside(k):
 var first=k==6
 g.title.text="Khế sao" if first else "Bến Mít"
 if g.big:
  g.hint.text="Thu nhỏ để vào trong trái khế." if first else "Thu nhỏ để sang xưởng đèn."
  g.action.text="Thu nhỏ"
  g.size_button.hide()
 elif first:
  g.hint.text="Đốm mắc kẹt trong nụ hoa." if stage<2 else "Đốm đã về với bạn."
  g.action.text="Vào khế"
 else:
  g.hint.text="Mang Đốm đến xưởng đèn." if not finished else "Lễ hội đang chờ ở sân nhà."
  g.action.text="Vào trái mít" if won(6) else "Tìm Đốm"

func instructions():
 var key="Đã cứu Đốm" if won(6) else "Cứu Đốm trong khế"
 var text="ĐÊM HỘI ĐOM ĐÓM\n\n18    "+key+"   •   "+str(stage)+"/2\n19    Xưởng đèn trong mít   •   "+str(rung)+"/4\n\n"
 if tour.kind==6:
  text+="Đến giữa hoa. Nhìn ba đèn lần lượt sáng.\nKhi đèn tắt, chạm các hình theo đúng thứ tự.\nCó thể xem lại mà không mất lượt."
 else:
  text+="Vòng xanh báo múi đã gần. Chạm Nhảy.\nNếu hụt, bạn trở về vị trí trước đó.\nNhờ kiến thợ bật đèn rồi về sân xem hội."
 return text+"\n\n"+rewards()

func habitat_hud():
 var k=tour.kind
 g.status.text="1/100    •    "+("KHẾ SAO" if k==6 else "BẾN MÍT")+"    /    ĐÊM HỘI"
 g.home_button.hide()
 g.pace_button.visible=k==6 and not solving
 g.map_button.text="Cách chơi"
 g.backpack.visible=not solving
 if k==6:
  g.title.text="Đốm trong nụ hoa"
  g.hint.text="Đến giữa hoa để đánh thức Đốm."
  g.action.text="Tới đài hoa" if tour.local.distance_to(World.DAIS)>1.75 else "Xem nhịp đèn"
  if tour.target!=null:g.action.text="Dừng đi"
  if stage==1 and not solving:
   g.hint.text="Nhớ thêm một nhịp để cứu Đốm."
   g.action.text="Nhịp hai" if tour.local.distance_to(World.DAIS)<=1.75 else "Tới đài hoa"
  if solving:
   g.title.text=("Nhìn nhịp đèn" if playhead>=0. else "Chạm theo thứ tự")+"   "+str(stage+1)+"/2"
   if not memory.is_empty():g.title.text="Trí nhớ   •   "+str(memory.size())+" tín hiệu"
   g.hint.text="Ghi nhớ hình và số đang sáng." if playhead>=0. else "Nhớ được "+str(entry)+"/"+str(pattern().size())+"   •   Có thể xem lại."
   g.action.text="Đang chiếu" if playhead>=0. else "Xem lại"
   g.action.disabled=playhead>=0.
   for i in 3:
    notes[i].disabled=playhead>=0.
    notes[i].modulate=Color.WHITE if lit_id()==i or lit_id()==-1 and playhead<0. else Color("807590")
  if not memory.is_empty() and not solving and tour.target==null:
   g.title.text="Luyện trí nhớ"
  if won(6) and memory.is_empty():
   replay_btn.text="Thử trí nhớ"
   g.title.text="Đốm bay cùng bạn"
   g.hint.text="Trở ra, chọn Bến Mít để đi tiếp."
   g.action.text="Về gốc khế"
   if best>0:g.hint.text="Kỷ lục trí nhớ   •   "+str(best)+" tín hiệu"
 else:
  g.title.text=("Thử lại    " if racing else "Qua múi nổi    ")+str(rung)+"/4"
  g.hint.text="Nhảy sang vòng xanh!" if safe() else "Chờ vạch sáng sang phần xanh."
  g.action.text="Nhảy ngay!" if safe() else "Nhảy"
  if jump>=0.:
   g.action.text="Đang nhảy"
   g.action.disabled=true
  if rung==4:
   g.title.text="Bác thợ đèn"
   g.hint.text="Đốm ơi, thắp sáng xưởng nhé!"
   g.action.text="Thắp đèn"
   if finished:
    replay_btn.text="Đua lại"
    g.title.text="Lễ hội bắt đầu!"
    g.hint.text="Về sân xem đèn và thử Lướt sáng."
    if personal_best>=0:g.hint.text="Kỷ lục   •   "+str(personal_best)+"/4 cú nhảy chuẩn"
    g.action.text="Về sân"
 if g.hint_time>0.:g.hint.text=g.note
 if not g.valid:g.hint.text="Máy chưa lưu được tiến độ."

func paint_meter():
 if not display.visible or g.paused:return
 var x=display.size.x*.5
 var f=ThemeDB.fallback_font
 if tour.kind==6 and solving:
  var id=lit_id()
  if id>=0:
   display.draw_style_box(g.box("17263fe9",0),Rect2(x-109,111,218,62))
   display.draw_string(f,Vector2(x-108,154),str(id+1)+"   "+World.NAMES[id],HORIZONTAL_ALIGNMENT_CENTER,216,37,Color(World.DYES[id]))
  var n=pattern().size()
  for i in n:
   var p=Vector2(x+44*(i-(n-1)*.5),display.size.y-247)
   var j=floori(playhead/NOTE_SEC) if playhead>=0. else -1
   display.draw_circle(p,13.,Color("fff7ce" if i<entry or i==j else "243453"))
   display.draw_arc(p,13.,0,TAU,20,Color("ffe997"),2.5,true)
 if tour.kind==7 and rung<4:
  var y=display.size.y-177
  display.draw_style_box(g.box("11263eeb",0),Rect2(x-169,y-34,338,68))
  display.draw_line(Vector2(x-138,y),Vector2(x+138,y),Color("d56d54"),13.)
  display.draw_line(Vector2(x-138+276*threshold(),y),Vector2(x+138,y),Color("69edd8"),13.)
  display.draw_circle(Vector2(x-138+276*tide(),y),14.,Color("fff6cc"))
