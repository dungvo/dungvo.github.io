extends "res://dew.gd"
const Lake=preload("res://lotus_harbor.gd")
const Art=preload("res://ink.gd")
var route=0
var u=0.
var lean=0.
var caught=0
var total=0
var learned=false
var practiced=false
var passes=0
var prior=0
var moving=false
var manual=false
var auto_helm=false
var tow=0.
var casting=0.
var aim=0.
var hooked=false
var aiming=false
var aim_time=0.
var misses=0
var flash=0.
var alt=Button.new()
var card=Control.new()
var last_u=0.

func _ready():
 grove.free()
 grove=Lake.new()
 hero.position=Lake.PIERS[0]
 var c=journey.bridge_state()
 practiced=c.get_value("thread","skill",false)==true or journey.earned(4)
 var data=journey.logbook.get_value("pages","7","")
 if data!="" and c.parse(data)==OK:prior=int(c.get_value("homecoming","last_choice",0))
 super._ready()
 for n in get_children():
  if n is WorldEnvironment:
   n.environment.background_color=Color("fff1c4")
   n.environment.fog_light_color=Color("78c6cd")
   n.environment.fog_density=.012
   n.environment.ambient_light_energy=.46
  if n is DirectionalLight3D:
   n.light_energy=.51
   n.rotation_degrees=Vector3(-48,-38,0)
 camera.fov=56
 refresh(true)
 print("P08_READY ",stage," ",route," ",practiced," ",learned," ",prior)

func interface_ui():
 super.interface_ui()
 action.custom_minimum_size.x=254
 button(hud,alt,"Theo cành",other)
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

func draw_card():
 if paused:return
 var cx=card.size.x*.5
 var y=card.size.y-162.
 if stage==2:
  Art.tile(card,Rect2(cx-262,y-78,524,97),"073338ef",22,"ffd789")
  var w=216.*window_size()
  Art.tile(card,Rect2(cx-224,y-36,448,31),"75413c",13)
  Art.tile(card,Rect2(cx-w,y-36,2*w,31),"29b99d",10)
  Art.circ(card,cx+aim*216.,y-20,18,"ffe075")
  Art.ring(card,cx+aim*216.,y-20,17,"fff9d5",3)
  var s="Bấm khi hạt vàng vào ô xanh" if aiming else ("Đã móc trúng!" if hooked else "Tung dây tới mũi thuyền")
  if misses>0 and not aiming and not hooked:s="Hụt rồi! Thử lại khi hạt vào giữa."
  Art.label(card,s,cx-242,y-57,484,22,"fff5d4",true,true)
 elif stage==3 or stage==0:
  var person="LAM    /    TỘC SEN NƯỚC" if stage==3 else "MỘC    /    LỐI QUA SÔNG"
  var line="Bè men theo dòng. Lên cành cao để trượt sang bằng đai."
  if prior==1:line="Tớ thấy cậu vẫy tay rồi! Đi bè hay trượt dây, cậu chọn nhé."
  elif prior==2:line="Chuyện ấy để sau nhé. Bên kia đang cần chúng mình!"
  if stage==3:
   line="Từ trên cành mà cậu đã thấy thuyền của mình!" if route==2 else "Thấy đèn vàng trên bè, mình biết sẽ có người tới!"
   line+=" Bơi cùng mình nhé!"
  Art.tile(card,Rect2(cx-367,y-96,734,101),"0e363bf4",18,"eac371")
  Art.label(card,person,cx-350,y-66,700,20,"ffce75",true,true)
  Art.label(card,line,cx-353,y-25,706,23,"fff8dd",false,true)
 elif stage in [1,4]:
  Art.tile(card,Rect2(cx-102,30,204,60),"123a3ced",25,"e9cc79")
  for i in 4:
   var p=Vector2(cx-68+45*i,60)
   var lit=caught&(1<<i)
   Art.circ(card,p.x,p.y,17,"277363" if lit else "0e2834")
   Art.glyph(card,"star",p,28,"ffda68" if lit else "8eaba9")
  if flash>0.:
   Art.label(card,"+ 1 hạt sen",cx-100,115,200,24,"ffec9d",true,true)

func window_size():
 return minf(.8,.31+misses*.175)

func focus_play():
 return stage==2

func mode():
 return 3 if stage==4 else (route if route>0 else 1)

func reset_input():
 super.reset_input()
 moving=false
 manual=false

func save_game():
 var c=ConfigFile.new()
 for key in ["route","u","caught","total","learned","passes","misses","auto_helm","lean"]:
  c.set_value("lotus",key,get(key))
 c.set_value("lotus","step",stage)
 c.set_value("lotus","wide",far_view)
 valid=journey.record(c)

func restore():
 var c=ConfigFile.new()
 var raw=journey.snapshot()
 if raw=="" or c.parse(raw)!=OK:return
 stage=clampi(int(c.get_value("lotus","step",0)),0,5)
 route=clampi(int(c.get_value("lotus","route",0)),0,2)
 u=clampf(float(c.get_value("lotus","u",0.)),0.,1.)
 lean=clampf(float(c.get_value("lotus","lean",0.)),-2.5,2.5)
 if not is_finite(u):u=0.
 if not is_finite(lean):lean=0.
 last_u=u
 caught=int(c.get_value("lotus","caught",0))&15
 total=clampi(int(c.get_value("lotus","total",0)),0,8)
 passes=int(c.get_value("lotus","passes",0))&3
 misses=clampi(int(c.get_value("lotus","misses",0)),0,3)
 auto_helm=c.get_value("lotus","auto_helm",false)==true
 learned=c.get_value("lotus","learned",false)==true or journey.earned(8)
 if stage>0 and not route:stage=0
 if stage>=3:tow=1.
 if c.get_value("lotus","wide",false):zoom()
 locate()

func locate():
 if stage in [0,5]:
  hero.position=Lake.PIERS[0]
  hero.rotation.y=0.
 elif stage in [1,4]:
  var k=mode()
  var a=Lake.axis(u,k)
  hero.position=Lake.trail(u,k)+a*lean
  if k!=2:hero.position.y+=.047*sin(elapsed*3.)
  hero.rotation.y=-atan2(a.z,a.x)
 else:
  hero.position=Lake.PIERS[1]+Vector3(.63,0,.12)
  hero.rotation.y=-2.65

func step(n):
 reset_input()
 stage=n
 u=0.
 lean=0.
 yaw=0.
 pitch=.30
 last_u=0.
 if stage==3:
  learned=true
  tow=1.
  print("P08_LAM ",route," ",prior)
 if stage==4:caught=0
 if stage==5:passes|=1<<(route-1)
 locate()
 save_game()
 print("P08_STEP ",stage," ",route," ",total)
 if stage==5:show_menu()
 refresh(true)

func depart(which):
 if paused or stage!=0:return
 route=which
 auto_helm=false
 step(1)
 print("P08_ROUTE ",which," ",practiced)

func steer():
 if not moving:
  moving=true
  manual=false
  print("P08_GO ",stage," ",auto_helm)
 else:reset_input()

func other():
 if paused:return
 if stage==0:depart(2)
 elif stage in [1,4] and mode()!=2:
  auto_helm=not auto_helm
  print("P08_HELM ",auto_helm)
  if auto_helm and not moving:steer()

func guide():
 if paused:return
 if stage==0:depart(1)
 elif stage in [1,4]:steer()
 elif stage==2 and casting<=0.:
  if aiming:
   hooked=absf(aim)<=window_size()
   casting=1.
   aiming=false
   if not hooked:misses+=1
   save_game()
   print("P08_CAST ",hooked," ",misses)
  else:
   aiming=true
   aim=-1.
   aim_time=0.
   print("P08_AIM ",misses)
 elif stage==3:step(4)
 refresh(false)

func checkpoint():
 if stage in [1,4]:
  u=0.
  last_u=0.
  lean=0.
  for i in 4:
   if caught&(1<<i):total=maxi(0,total-1)
  caught=0
 elif stage==2:
  casting=0.
  hooked=false
  aiming=false
  aim=0.
  tow=0.
 locate()
 yaw=0.
 resume()
 save_game()

func show_menu():
 reset_input()
 paused=true
 var done=stage==5
 if done:
  var line="Cả hai tuyến đã mở!" if passes==3 else ("Thử leo lên cành ở lượt sau nhé." if route==1 else "Lượt sau thử đi bè giữa đầm sen nhé.")
  letter.text="BẾN SEN   •   P08 r1\n\nLam và thuyền đã về an toàn.\nBạn đã bơi qua sông và mang theo %d/8 hạt sen.\n\nBơi được ở khe lá.     "+line
  letter.text=letter.text%total
 else:
  letter.text="ĐƯỜNG TỚI BẾN SEN   •   P08 r1\n\nSpace đi, dừng hoặc tung dây. E chọn lối phụ.\nKéo trái hoặc phải để bắt các hạt trong vòng.\nDùng Bám vòng để Lam chỉ đường qua hạt.\nKhi cứu thuyền, thả dây lúc chấm vàng vào ô xanh.\n\n"+("Đã học bơi cùng Lam" if learned else ("Đang dùng đai của bạn" if practiced else "Mộc mang theo một đai dự phòng"))
 menu.text="Tiếp tục"
 var rescue=menu.get_parent().get_node("Rescue")
 rescue.visible=not done
 rescue.text="Làm lại đoạn này"
 journey.prepare_menu(done)
 modal.show()
 refresh(false)

func resume():
 if stage==5:
  stage=0
  route=0
  total=0
  caught=0
  u=0.
  lean=0.
  misses=0
  aim=0.
  hooked=false
  casting=0.
  aiming=false
  tow=0.
  locate()
  save_game()
 paused=false
 modal.hide()
 refresh(true)

func _unhandled_input(ev):
 if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode==KEY_E:
  other()
  return
 super._unhandled_input(ev)

func advance(dt,motion):
 if paused:return
 elapsed+=dt
 flash=maxf(0.,flash-dt)
 var k=mode()
 if stage==2:
  if aiming:
   aim_time+=dt
   aim=-cos(aim_time*(1.89-minf(2.,misses)*.32))
   if misses>=2 and aim_time>=1.24:aim=0.
  elif casting>0.:
   casting=maxf(0.,casting-dt*(.5 if hooked else 1.55))
   if hooked:tow=smoothstep(.09,.99,1.-casting)
   if casting<=0.:
    if hooked:
     step(3)
     return
    else:print("P08_AGAIN ",misses)
 if stage in [1,4]:
  if motion.y<-.18:
   moving=true
   manual=true
  elif manual:
   moving=false
   manual=false
  if moving:
   var prev=u
   var speed=.102 if k==1 else (.079 if k==3 else (.092 if u<.28 else .19))
   u=minf(1.,u+dt*speed)
   if k!=2:
    if absf(motion.x)>.12:
     auto_helm=false
     lean=clampf(lean+motion.x*dt*4.55,-2.5,2.5)
    elif auto_helm:
     var next=0.
     for i in 4:
      if u<=Lake.BUOYS[i]+.014:
       next=Lake.LANE[i]*1.65
       break
     lean=move_toward(lean,next,dt*4.6)
    elif u>=.88:lean=move_toward(lean,0.,dt*5.)
   for i in 4:
    if prev<Lake.BUOYS[i] and u>=Lake.BUOYS[i]:
     if (k==2 or absf(lean-Lake.LANE[i]*1.65)<1.18) and not (caught&(1<<i)):
      caught|=1<<i
      total+=1
      flash=.68
      print("P08_SEED ",stage," ",i," ",total)
     save_game()
   if u-last_u>.072:
    last_u=u
    save_game()
   if u>=1.:
    step(2 if stage==1 else 5)
    return
 locate()
 var walk=k==2 and stage==1 and u<.28
 var sliding=k==2 and stage==1 and not walk
 hero.animate(dt,Vector3(1.82,0,-4.) if walk and moving else Vector3.ZERO,not sliding)
 for s in [-1,1]:
  var limb=hero.parts[s]
  if stage==4:
   var phase=elapsed*5.6+(PI if s<0 else 0.)
   limb[3].rotation=Vector3(phase if moving else .66,0.,.82*s)
   limb[4].rotation.x=.49
   limb[0].rotation.x=-1.03+.4*sin(phase)
   limb[1].rotation.x=-.33-.25*cos(phase)
  elif sliding:limb[3].rotation.z=2.81*s
  elif stage==1 and k==1:limb[3].rotation.x=.53+.43*sin(elapsed*4.87)
  elif casting>0.:limb[3].rotation.x=1.23
 hero.body.rotation.x=-.52 if stage==4 and moving else 0.

func refresh(snap,dt=0.):
 var k=mode()
 var travel=stage in [1,4]
 rest.visible=not paused
 cam_btn.visible=not paused
 action.visible=not paused
 action.disabled=stage==2 and casting>0.
 alt.visible=not paused and (stage==0 or (travel and k!=2))
 pad.visible=not paused and travel
 card.visible=not paused
 if not paused:
  status.text="TỘC SEN NƯỚC   /   P08 r1" if valid else "MÁY CHƯA LƯU ĐƯỢC"
  title.text=["Bên kia dòng chảy","Theo dòng","Thuyền mắc cạn","Lam đã về bến","Bơi về bờ","Đã qua sông"][stage]
  hint.text=["Bè tre hay dây trượt?","Lái trái phải để gom hạt.","Móc vào mũi thuyền của Lam.","Cùng Lam bơi về bờ." if journey.earned(8) else "Lam dạy bạn cách bơi.","Theo vòng sáng để lấy hạt.","Đã học bơi."][stage]
  action.text=["Đi bè tre","Chèo bè","Ngắm dây","Theo Lam" if journey.earned(8) else "Học bơi","Bơi về","Về bờ"][stage]
  alt.text="Theo cành" if stage==0 else ("Tự lái" if auto_helm else "Bám vòng")
  if travel:
   title.text=["","Bè tre",("Leo cành" if u<.28 else "Trượt dây"),"Bơi về bờ"][k]+"  ·  %d%%"%int(u*100.)
   if k==2:
    hint.text="Dùng lại đai trượt từ khe lá." if practiced else "Mộc cho mượn đai dự phòng."
    action.text="Leo cành" if u<.28 else "Trượt dây"
   elif auto_helm:hint.text="Kéo cần ngang để tự lái."
   if moving:action.text="Dừng lại"
  if stage==2:
   if aiming:action.text="Tung dây"
   elif casting>0.:action.text="Kéo về" if hooked else "Hụt rồi"
   elif misses>0:action.text="Ngắm lại"
  card.queue_redraw()
 grove.present_water(self,dt)
 var focus=hero.position+Vector3(0,.48,-2.28)
 var offset=Vector3(1.86,3.42,9.46)
 if travel:
  focus=hero.position+Vector3(0,1.13 if k!=3 else 1.82,-2.35 if k!=3 else 2.69)
  offset=Vector3(1.24,3.55,8.26) if k!=3 else Vector3(-1.36,3.53,-8.44)
  if k==2:offset=Vector3(4.91,2.09,8.99)
 elif stage in [2,3]:
  focus=hero.position.lerp(grove.canoe.position,.5)+Vector3.UP*.86
  offset=Vector3(-7.65,3.36,4.4) if stage==2 else Vector3(-4.7,1.82,4.69)
 if far_view:offset*=1.49
 offset=offset.rotated(Vector3.RIGHT,(.30-pitch)*(-1. if k==3 else 1.)).rotated(Vector3.UP,yaw)
 camera.position=focus+offset if snap else camera.position.lerp(focus+offset,1.-exp(-dt*6.))
 camera.look_at(focus)
