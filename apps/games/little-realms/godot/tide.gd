extends "res://dew.gd"
const Chart=preload("res://tide_chart.gd")
const Bay=preload("res://tide_bay.gd")
const Art=preload("res://ink.gd")
const SAVE=["site","distance","offset","elapsed","talking","broadcast","deadline","flight","released","by_hand","landed","relay","tuning","echo","collected","reunited","history","yaw","pitch","far_view","facing"]
var site=""
var distance=0.
var offset=0.
var talking=false
var broadcast=false
var deadline=0.
var flight=0.
var released=-1.
var by_hand=false
var landed=-1.
var relay=0
var tuning=false
var echo=[]
var collected=0
var reunited=false
var history={}
var factor=100.
var zoom_time=0.
var facing=0.
var roll=0.
var manual=false
var assist=false
var flash=0.
var cooldown=0.
var saving=0.
var angle=0.
var asleep=false
var advice=""
var speaker=""
var alt=Button.new()
var card=Control.new()
var board=preload("res://tide_signals.gd").new()
var env
var sun

func _ready():
 grove.free()
 grove=Bay.new()
 pitch=.17
 super._ready()
 for n in get_children():
  if n is WorldEnvironment:env=n.environment
  if n is DirectionalLight3D:
   sun=n
   sun.rotation_degrees=Vector3(-52,-32,0)
 camera.fov=55.
 refresh(true)
 print("TIDE_READY ",stage," ",site," ",relay," ",Chart.berth(self)," ",grove.port.name," ",grove.pilot.name)

func interface_ui():
 super.interface_ui()
 action.custom_minimum_size.x=254
 button(hud,alt,"Để xuống hồ",other)
 alt.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
 alt.grow_horizontal=Control.GROW_DIRECTION_BEGIN
 alt.grow_vertical=Control.GROW_DIRECTION_BEGIN
 alt.custom_minimum_size=Vector2(254,81)
 alt.position-=Vector2(51,146)
 Art.bind_btn(alt,"plain","leaf")
 hud.add_child(card)
 card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 card.mouse_filter=Control.MOUSE_FILTER_IGNORE
 card.draw.connect(draw_card)
 hud.add_child(board)
 board.attach(self)

func course():
 return site if Chart.COURSES.has(site) else Chart.LAKE

func target():
 if stage==1 or stage==2:return Chart.REACH
 if stage in [3,4] and not reunited:return Chart.COURSES[course()].gates[relay]
 return 0.

func near():
 return absf(distance-target())<.79 and absf(offset)<1.47

func stop_name():
 return Chart.COURSES[course()].stops[relay]

func pattern():
 return Chart.COURSES[course()].signs[relay]

func expected():
 var code=pattern().duplicate()
 if relay==1:code.reverse()
 return code

func travel():
 return not talking and not tuning and zoom_time==0. and stage in [1,3,4]

func focus_play():
 return not paused and (tuning or zoom_time>0. or (stage==2 and flight>0.))

func save_game():
 var c=ConfigFile.new()
 for k in SAVE:c.set_value("tide",k,get(k))
 c.set_value("tide","step",stage)
 c.set_value("tide","community",Chart.HOME)
 c.set_value("tide","pilot",Chart.PILOT)
 c.set_value("tide","port",Chart.PORT)
 c.set_value("tide","berth",Chart.berth(self))
 valid=journey.record(c)

func restore():
 var c=ConfigFile.new()
 var raw=journey.snapshot()
 if raw=="" or c.parse(raw)!=OK:return
 for k in SAVE:
  var v=c.get_value("tide",k,get(k))
  if typeof(v)==typeof(get(k)) and (not v is float or is_finite(v)):set(k,v)
 stage=clampi(int(c.get_value("tide","step",0)),0,5)
 if not Chart.COURSES.has(site):
  site=""
  stage=0
 elapsed=maxf(0.,elapsed)
 relay=2 if stage>=4 else (clampi(relay,0,1) if stage==3 else 0)
 reunited=stage==5 or (stage==4 and reunited)
 factor=100. if stage in [0,5] else 1.
 distance=clampf(distance,0.,Chart.COURSES[course()].gates[2] if reunited else target())
 offset=clampf(offset,-3.68,3.68) if factor==1. else 0.
 flight=Chart.FALL if stage>=3 else (clampf(flight,0.,Chart.FALL) if stage==2 else 0.)
 collected&=63
 pitch=clampf(pitch,.02,.66)
 talking=stage==1 and talking and near()
 tuning=tuning and stage in [3,4] and not reunited and near()
 var code=expected()
 if echo.size()>=code.size() or echo!=code.slice(0,echo.size()):echo=[]
 if tuning:board.open_chart()
 if stage==4 and not reunited and near():welcome()
 cam_btn.text="Nhìn gần" if far_view else "Nhìn xa"
 angle=PI if reunited and distance>1.4 and distance<Chart.COURSES[course()].gates[2]-3.5 else 0.

func show_menu():
 reset_input()
 paused=true
 var done=stage==5
 var place="Tán lá" if stage<2 or (stage==2 and flight==0.) else ("Đang theo dòng" if stage==2 else Chart.COURSES[course()].name)
 var stamps=[]
 for id in [Chart.DISH,Chart.LAKE]:
  if history.has(id):stamps.append(Chart.COURSES[id].name)
 var marks="   ·   ".join(stamps) if stamps.size()>0 else "Chưa có dấu bến"
 var line="Cảng ở "+place+"   ·   "+("đã phát tọa độ" if broadcast else "nhịp riêng") if stage>=2 else "Đưa thuyền đến gặp hoa tiêu Miên."
 var date_line="Làng  "+Chart.date(elapsed,"leaf_post")+"     /     Cảng  "+Chart.date(elapsed,Chart.PORT)
 if landed>=0.:
  date_line=("Rung lá" if by_hand else "Lá tự nghiêng")+"  ·  "+Chart.date(landed,"leaf_post")+"  /  "+Chart.date(landed,Chart.PORT)
 letter.text="SỔ HẢI TRÌNH    •    P10\n\n"+line+"\n"+date_line+"\nVết neo    "+marks+"\nLái bằng cần trái hoặc WASD. Vuốt để nhìn.\nNút vàng đi tới mốc. E bám ngọc. J mở sổ.\nĐồng hồ dừng khi bạn nghỉ."
 if done:
  letter.text="MÙA CÁC THẾ GIỚI GẶP NHAU\n\nBến Trôi đã neo ở "+place+". Miên tặng La bàn triều.\n"+("Đèn công cộng đã sáng. Miên cất hải đồ riêng." if broadcast else "Miên chỉ bạn lối kín. Hai cánh buồm đã về.")+"\n"+date_line+"\nVết neo    "+marks+"   ·   "+str(count_pearls())+"/6 ngọc\nDưới gốc cây, có ai vừa đáp lại ba nhịp đèn…"
 menu.text="Tiếp tục"
 menu.get_parent().get_node("Rescue").visible=not done
 journey.prepare_menu(done)
 modal.show()
 refresh(false)

func resume():
 if stage==5:
  # Rehearsals keep the completed histories and the current world medal.
  site=""
  distance=0.
  offset=0.
  yaw=0.
  facing=0.
  elapsed=0.
  talking=false
  broadcast=false
  deadline=0.
  flight=0.
  released=-1.
  by_hand=false
  landed=-1.
  relay=0
  tuning=false
  echo=[]
  collected=0
  reunited=false
  far_view=false
  stage=0
  pitch=.17
  factor=100.
  hint_time=0.
  angle=0.
  flash=0.
  cam_btn.text="Nhìn xa"
  save_game()
 paused=false
 modal.hide()
 refresh(true)

func checkpoint():
 reset_input()
 yaw=0.
 pitch=.17
 offset=0.
 if stage==3:distance=Chart.COURSES[course()].gates[relay-1] if relay>0 else Chart.REACH
 elif stage==1:distance=0.
 elif stage==4:distance=Chart.COURSES[course()].gates[2]
 talking=false
 tuning=false
 board.hide()
 zoom_time=0.
 factor=100. if stage==0 else 1.
 resume()
 save_game()

func reset_input():
 super.reset_input()
 manual=false
 assist=false
 roll=0.

func _notification(what):
 if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]:
  asleep=true
 elif what in [NOTIFICATION_APPLICATION_FOCUS_IN,NOTIFICATION_APPLICATION_RESUMED]:
  asleep=false
 # The inherited close/focus handler records the last stable size and the precise flight time.

func _unhandled_input(ev):
 if not paused:
  if ev is InputEventKey and ev.pressed and not ev.echo:
   if ev.keycode==KEY_E:
    other()
    return
   if tuning:
    if ev.keycode==KEY_ESCAPE:board.close_chart()
    elif ev.keycode>=KEY_1 and ev.keycode<=KEY_3:board.send(ev.keycode-KEY_0)
    return
  if focus_play() and not (ev is InputEventKey and ev.keycode==KEY_ESCAPE):return
 super._unhandled_input(ev)

func look(delta):
 if focus_play():return
 yaw-=delta.x*.0037
 pitch=clampf(pitch+delta.y*.0019,.02,.66)

func say(who,message,seconds=5.):
 speaker=who
 advice=message
 hint_time=seconds

func count_pearls():
 var total=0
 for i in 6:total+=(collected>>i)&1
 return total

func choose_site(id):
 site=id
 save_game()
 print("TIDE_ROUTE ",site)

func transmit(public_signal):
 talking=false
 broadcast=public_signal
 stage=2
 deadline=elapsed+Chart.WAIT
 hint_time=0.
 save_game()
 print("TIDE_CALL ",broadcast)

func zoom_here():
 reset_input()
 zoom_time=2.
 hint_time=0.
 print("TIDE_ZOOM ",stage)

func release_drop(touched):
 if stage!=2 or flight>0.:return
 by_hand=touched
 released=elapsed
 flight=.001
 save_game()
 print("TIDE_FALL ",site," ",by_hand)

func welcome():
 say("MIÊN    /    BẾN TRÔI","Hai thuyền đã theo đèn. Tôi sẽ giữ kín bản đồ trú ẩn." if broadcast else "Bạn đã giữ lời. Nhịp riêng sẽ gọi hai thuyền vào lối kín.",9.)

func send(id):
 if not tuning or paused:return
 if expected()[echo.size()]!=id:
  board.reveal=true
  board.mistake=true
  print("TIDE_RETRY ",relay," ",echo.size())
  return
 echo.append(id)
 board.reveal=false
 board.mistake=false
 print("TIDE_NOTE ",relay," ",echo.size())
 if echo.size()==pattern().size():
  echo=[]
  tuning=false
  board.hide()
  cooldown=.29
  if relay<2:
   relay+=1
   if relay==2:stage=4
   say("TẦM    /    NGƯỜI DỆT QUANG","Phao đã bắt sáng. Hãy nhìn bóng đèn phản chiếu." if relay==1 else "Đèn hiệu có ba chấm. Đúng là hải đăng của Miên!")
   print("TIDE_BEACON ",relay)
  else:
   reunite()
 save_game()
 refresh(false)

func reunite():
 reunited=true
 echo=[]
 history[site]={"port":Chart.PORT,"pilot":Chart.PILOT,"witness":"tam","released":released,"arrival":landed,"shaken":by_hand,"public":broadcast,"pearls":collected}
 welcome()
 print("TIDE_MEET ",site," ",broadcast," ",history.size())

func other():
 if paused or cooldown>0. or zoom_time>0.:return
 if tuning:board.clue()
 elif stage==0:choose_site(Chart.DISH if site==Chart.LAKE else Chart.LAKE)
 elif talking:transmit(true)
 elif travel() and stage>=3 and not near() and not reunited:
  if assist:reset_input()
  else:
   assist=true
   walking=true
   hint_time=0.
  print("TIDE_ASSIST ",assist)

func guide():
 if paused or tuning or zoom_time>0. or cooldown>0.:return
 if stage==0:
  if site=="":choose_site(Chart.DISH)
  else:zoom_here()
  return
 if talking:
  transmit(false)
  return
 if stage==2:
  release_drop(true)
  return
 if walking:
  reset_input()
  return
 if not near() or (reunited and (distance>.001 or absf(offset)>.001 or angle>.01)):
  hint_time=0.
  walking=true
  assist=false
  print("TIDE_SAIL ",stage," ",relay)
  return
 reset_input()
 hint_time=0.
 if stage==1:
  talking=true
  print("TIDE_PILOT")
 elif stage==4 and reunited:zoom_here()
 elif stage==4 and broadcast:reunite()
 else:
  tuning=true
  board.open_chart()
 save_game()
 refresh(false)

func sail(dt,motion):
 var steering=motion.length_squared()>.012
 if steering:
  walking=false
  assist=false
 if not steering and manual:save_game()
 manual=steering
 var heading_home=reunited and distance>1.4
 # Keep the pilot in shot until the camera arm has cleared the port.
 var clear_port=distance<Chart.COURSES[site].gates[2]-3.5
 angle=move_toward(angle,PI if heading_home and clear_port else 0.,dt*2.84)
 var old=Chart.point(distance,site)+Vector3.RIGHT*offset
 var dx=offset
 var speed=13. if reunited else 6.75
 if walking:
  distance=move_toward(distance,target(),dt*speed)
  var seek=0.
  if assist:
   for i in 6:
    if collected&(1<<i):continue
    var q=Chart.pearl(i,site)
    if -q.z>target() or -q.z<distance-.35:continue
    if -q.z-distance<4.6:seek=q.x-Chart.point(-q.z,site).x
    break
  offset=move_toward(offset,seek,dt*7.7)
 elif steering:
  var delta=motion.rotated(-yaw)*(-1. if heading_home else 1.)
  distance=clampf(distance-delta.y*dt*speed,0.,Chart.COURSES[site].gates[2] if reunited else target())
  offset=clampf(offset+delta.x*dt*6.21,-3.68,3.68)
 var p=Chart.point(distance,site)+Vector3.RIGHT*offset
 vel=(p-old)/maxf(dt,.001)
 roll=lerpf(roll,clampf((dx-offset)/maxf(dt*6.,.001),-1.,1.),1.-exp(-dt*8.))
 if vel.length()>.11:facing=lerp_angle(facing,atan2(-vel.x,-vel.z),1.-exp(-dt*8.))
 else:facing=lerp_angle(facing,PI if heading_home else 0.,1.-exp(-dt*6.))
 if stage>=3 and not reunited:
  for i in 6:
   if collected&(1<<i):continue
   var q=Chart.pearl(i,site)
   if Vector2(p.x,p.z).distance_to(Vector2(q.x,q.z))<1.03:
    collected|=(1<<i)
    flash=.91
    save_game()
    print("TIDE_PEARL ",i)
 if walking and is_equal_approx(distance,target()) and is_zero_approx(offset) and angle<.01:
  reset_input()
  save_game()
  if stage==4 and not reunited and near():welcome()
  print("TIDE_AT ",stage," ",relay," ",reunited)

func advance(dt,motion):
 if paused or asleep or stage==5 or journey.cover.visible:return
 cooldown=maxf(0.,cooldown-dt)
 hint_time=maxf(0.,hint_time-dt)
 flash=maxf(0.,flash-dt)
 if tuning or talking:return
 if zoom_time>0.:
  var before=zoom_time
  zoom_time=maxf(0.,zoom_time-dt)
  var u=smoothstep(0.,2.,2.-zoom_time)
  factor=pow(100.,1.-u if stage==0 else u)
  if before>1. and zoom_time<=1.:print("TIDE_HALF ",stage)
  if zoom_time==0.:
   if stage==0:
    stage=1
    say("TẦM    /    NGƯỜI DỆT QUANG","Đèn dưới chiếc lá là cả một bến cảng. Miên đang đợi!",5.)
   else:
    stage=5
    show_menu_after_save()
   if stage==1:save_game()
   print("TIDE_SIZE ",stage)
  return
 if stage==0:return
 elapsed+=dt
 saving+=dt
 if stage==2:
  if flight==0. and elapsed>=deadline:release_drop(false)
  if flight>0.:
   flight=minf(Chart.FALL,flight+dt)
   if flight==Chart.FALL:
    stage=3
    landed=elapsed
    say("TẦM    /    PHÍA DƯỚI LÁ","Phao còn ở đây. Theo vệt đèn để tìm bến mới!",6.)
    save_game()
    print("TIDE_LANDED ",site," ",grove.port.name)
 elif travel():sail(dt,motion)
 if saving>=(.36 if stage==2 else 1.61):
  saving=0.
  save_game()

func show_menu_after_save():
 save_game()
 show_menu()
 print("TIDE_DONE ",site," ",count_pearls())

func refresh(snap,dt=0.):
 var f=1. if snap else 1.-exp(-dt*8.7)
 var big=clampf(log(factor)/log(100.),0.,1.)
 var flight_cam=0.
 if stage==2 and flight>0.:
  flight_cam=smoothstep(0.,1.15,flight)*(1.-smoothstep(4.16,Chart.FALL,flight))
 var night=grove.update_bay(self,0. if snap or paused or asleep else dt)
 if env:
  env.fog_light_color=Color("86ccca").lerp(Color("415489"),night)
  env.fog_density=lerpf(.015,.0022,big)/maxf(1.,factor*.12)
  env.background_color=Color("ffe9b5").lerp(Color("6860a8"),night)
  env.ambient_light_energy=.46-night*.21
  sun.light_energy=.57-night*.41
  sun.directional_shadow_max_distance=23.*factor
  sun.shadow_enabled=factor<15.
 hero.position=Chart.point(distance,course())+Vector3.RIGHT*offset
 hero.rotation.y=facing
 hero.scale=Vector3.ONE*factor
 if dt>0. and not asleep:hero.animate(dt,Vector3.ZERO,true)
 orbit=lerp_angle(orbit,yaw,f)
 tilt=lerpf(tilt,pitch,f)
 dist=lerpf(dist,10.9 if far_view else 7.29,f)
 var high=stage in [1,2] and distance>5.
 var gaze=smoothstep(5.,16.,distance) if high else 0.
 var focus=hero.position+Vector3(.74*big,1.36-.64*big,-1.04*big)*factor
 focus+=Vector3(0,2.83*gaze,-1.54*(1.-big)-.77*gaze)
 focus=focus.lerp(grove.port.position+Vector3.UP*.89,flight_cam)
 var arm=tilt+.12-.18*gaze+.19*big+.28*flight_cam
 var radius=lerpf(dist,dist*.436,big)*factor+flight_cam*7.46
 camera.near=clampf(.042*factor,.032,3.)
 camera.far=maxf(124.,factor*38.)
 camera.position=focus+Vector3(0,sin(arm),cos(arm)).rotated(Vector3.UP,orbit+angle+.47*flight_cam)*radius
 camera.look_at(focus,Vector3.UP)
 refresh_hud()
 card.queue_redraw()

func refresh_hud():
 var busy=paused or focus_play()
 action.visible=not busy
 alt.visible=not busy and (stage==0 or talking or (stage>=3 and not reunited and not near()))
 pad.visible=not busy and travel()
 cam_btn.visible=not busy
 rest.visible=not paused and not tuning
 status.text="P10  /  "+("CỠ NGƯỜI" if factor==100. else "TÍ HON    •    1/100")
 title.text="Giọt thứ ba"
 hint.text="Đưa giọt nước về đâu?"
 action.text="Đặt đĩa"
 alt.text="Để xuống hồ"
 if stage==0 and site!="":
  title.text=Chart.COURSES[site].name
  hint.text="Qua vòm men lam." if site==Chart.DISH else "Giữa cánh đồng lau sậy."
  action.text="Thu nhỏ"
  if site==Chart.LAKE:alt.text="Đặt đĩa"
 if stage==1:
  title.text="Hoa tiêu Miên"
  hint.text="Lái tới ánh đèn dưới lá."
  action.text="Gặp Miên" if near() else "Tới chân lá"
  if talking:
   hint.text="Chọn cách gọi đoàn tàu."
   action.text="Gửi nhịp riêng"
   alt.text="Phát tọa độ"
 elif stage==2:
  title.text="Mùa di cư"
  hint.text="Giọt rơi sau %d giây chơi"%ceili(maxf(0.,deadline-elapsed))
  action.text="Rung nhẹ lá"
  if flight>0.:
   title.text="Giọt đang rơi"
   hint.text="Cảng trôi theo dòng!"
 elif stage in [3,4]:
  title.text=stop_name()
  hint.text="Đã nối %d/2 phao    ·    %d/6 ngọc"%[relay,count_pearls()]
  alt.text="Thôi bám" if assist else "Bám ngọc"
  action.text="Giải tín hiệu" if near() else "Đi tới  ·  %d"%ceili(absf(target()-distance))
  if stage==4:
   hint.text="Cờ đỏ, ba chấm sáng!"
   if near():action.text="Gặp lại Miên" if broadcast else "Đáp nhịp riêng"
   if reunited:
    title.text="Đã gặp Miên"
    hint.text="Về bờ nhận La bàn triều."
    action.text="Lớn lên" if near() else "Về bờ"
 if walking:action.text="Dừng lại"
 if zoom_time>0.:
  title.text="Đang thu nhỏ…" if stage==0 else "Đang lớn lên…"
  hint.text="Mắt kính   •   1/%d"%roundi(100./factor)
 if not valid:hint.text="Máy chưa cho phép lưu."

func draw_card():
 if paused or tuning or zoom_time>0.:return
 var x=card.size.x*.5
 var y=card.size.y-181.
 var w=clampf(card.size.x-650.,558.,786.)
 if stage>0 and card.size.x>1190.:
  var left=x-95.
  Art.tile(card,Rect2(left,22,190,93),"0b3440ec",23,"6fc4b9",2,4)
  for i in 2:
   var p=Vector2(left+28,46+i*42)
   var id=["leaf_post",Chart.PORT][i]
   var a=elapsed*TAU/Chart.CLOCKS[id]-PI/2.
   Art.ring(card,p.x,p.y,17,"5f897e",3.)
   card.draw_arc(p,17,-PI/2.,a,48,Color("ffdf83" if i==0 else "7bf9e1"),3.,true)
   Art.glyph(card,"leaf" if i==0 else "moon",p,25)
   Art.label(card,("Lá   " if i==0 else "Bến ")+Chart.date(elapsed,id),left+54,p.y,127,19,"fff2c3" if i==0 else "b8ffef",true)
 var top=speaker
 var text=advice
 var more=""
 if stage==0:
  top="MÙA CÁC THẾ GIỚI GẶP NHAU"
  text="Trong giọt nước có một ngọn hải đăng đang chớp."
  if site==Chart.DISH:text="Đĩa đã đặt. Dòng nước sẽ qua hai vòm men lam."
  elif site==Chart.LAKE:text="Để giọt rơi tự do. Dòng chảy sẽ đưa cảng ra hồ."
 elif talking:
  top="MIÊN    /    "+Chart.PEOPLE[Chart.HOME].name.to_upper()
  text="Xin giữ kín bến của tôi. Chỉ đoàn tàu biết nhịp đèn."
  more="Phát tọa độ giúp tàu đến sớm nhưng sẽ lộ nơi trú."
 elif stage==2 and flight==0.:
  top="MIÊN    /    NGƯỜI DẪN TRIỀU"
  text="Tàu đã biết đường. Tôi sẽ cất hải đồ riêng." if broadcast else "Cảm ơn bạn. Hẹn gặp dưới lá cờ ba chấm!"
  more="Chờ giọt rơi tự nhiên hoặc rung lá để đi ngay."
 elif stage==2:
  return
 elif hint_time<=0. or walking:
  if flash>0.:Art.label(card,"+ 1 ngọc",x-110,y,220,26,"fff39c",true,true)
  return
 var h=96. if more=="" else 129.
 Art.tile(card,Rect2(x-w*.5,y-h+14,w,h),"0e343df5",25,"fecb75",2,6)
 Art.label(card,top,x-w*.5+22,y-h+42,w-44,19,"ffce77",true,true)
 Art.label(card,text,x-w*.5+22,y-h+81,w-44,24,"fff2cf",true,true)
 if more!="":Art.label(card,more,x-w*.5+22,y-h+113,w-44,21,"b8f1dd",false,true)
