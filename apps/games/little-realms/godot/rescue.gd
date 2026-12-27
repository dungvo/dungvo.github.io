extends "res://dew.gd"
const TreeTop=preload("res://canopy.gd")
const DURATION=7.8
var route=0
var scraps=0
var rescued=false
var learned=false
var stars=0
var mode=0
var anim=""
var timer=0.
var steer=0.
var flash=0.
var shield=0.
var blocked=false
var hit=false
var speech=""
var delta_save=0.
var moc
var van
var alt=Button.new()
var team=Button.new()
var compass=Control.new()
var roster=false
var trust=0
var span=false
var worn=false
var knot=false
var lit=false
var found=true
var flowers=2
var oil=true
var vane=0.
var orbit_focus=Vector3.ZERO

func _ready():
 grove.free()
 grove=TreeTop.new()
 hero.position=TreeTop.BEGIN
 pitch=.29
 var prev=journey.bridge_state()
 span=prev.get_value("thread","span",false)
 worn=prev.get_value("thread","worn",false)
 knot=prev.get_value("thread","skill",false)
 var village=ConfigFile.new()
 var raw=journey.logbook.get_value("pages","5","")
 if raw!="" and village.parse(raw)==OK:
  lit=village.get_value("village","lit",false)
  var bits=int(village.get_value("village","trust",0))
  trust=(bits&1)+((bits>>1)&1)+((bits>>2)&1)
 super._ready()
 moc=grove.villagers[0]
 van=grove.van
 if worn:grove.torus(Vector3.UP*1.02,.41,.99,"ff9836",hero)
 for child in get_children():
  if child is WorldEnvironment:
   var e=child.environment
   e.background_color=Color("ffe8b5")
   e.ambient_light_color=Color("d7efff")
   e.ambient_light_energy=.51
   e.fog_light_color=Color("71acc2")
   e.fog_density=.013
  if child is DirectionalLight3D:
   child.rotation_degrees=Vector3(-44,-41,0)
   child.light_color=Color("ffdfad")
   child.light_energy=.62
 camera.far=140.
 grove.sun_level=1. if lit else 0.
 arrange()
 refresh(true)
 print("P06_READY ",stage," ",route," ",scraps," ",learned," ",lit," ",trust," ",knot," ",worn," ",span," ",stars)

func interface_ui():
 super.interface_ui()
 action.custom_minimum_size=Vector2(258,86)
 cam_btn.custom_minimum_size.x=153
 rest.custom_minimum_size.x=118
 button(hud,alt,"",other)
 button(hud,team,"Nhóm",inspect)
 for b in [alt,team]:
  b.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
  b.grow_horizontal=Control.GROW_DIRECTION_BEGIN
  b.grow_vertical=Control.GROW_DIRECTION_BEGIN
 alt.position-=Vector2(51,147)
 alt.custom_minimum_size=Vector2(258,82)
 team.position-=Vector2(322,46)
 team.custom_minimum_size=Vector2(134,86)
 hud.add_child(compass)
 compass.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 compass.mouse_filter=Control.MOUSE_FILTER_IGNORE
 compass.draw.connect(markers)

func markers():
 if paused or not moc:return
 var font=ThemeDB.fallback_font
 var middle=Vector2(compass.size.x*.5,62)
 if stage==3:
  compass.draw_style_box(box("103546eb",0),Rect2(middle-Vector2(133,30),Vector2(266,60)))
  if anim=="glide":
   for i in 3:
    var c="ffd665" if stars&(1<<i) else "8dafaa"
    compass.draw_arc(middle+Vector2((i-1)*63,0),14.,0.,TAU,24,Color(c),6.,true)
  else:
   compass.draw_string(font,middle+Vector2(-123,8),"GIÓ",HORIZONTAL_ALIGNMENT_CENTER,58,20,Color("ffffff"))
   compass.draw_line(middle-Vector2(54,0),middle+Vector2(111,0),Color("375a5e"),13.)
   compass.draw_line(middle-Vector2(54,0),middle+Vector2(wind()*165.-54.,0),Color("86f4bc" if wind()>.6 else "ffce73"),13.)
 elif stage!=1 and anim=="" and not near_goal():
  var v=(goal()-hero.position).rotated(Vector3.UP,-orbit)
  var d=Vector2(v.x,v.z).normalized()
  compass.draw_circle(middle,30,Color("113341df"))
  compass.draw_colored_polygon(PackedVector2Array([middle+d*22.,middle-d*14.+d.orthogonal()*12.,middle-d*7.,middle-d*14.-d.orthogonal()*12.]),Color("ffda79"))
 if anim=="glide":
  for target in TreeTop.RINGS:
   if target.z>=hero.position.z:continue
   var offset=clampf((target.x-hero.position.x)*19.,-92.,92.)
   var color=Color("a3ffba" if absf(offset)<=26.9 else "ffe279")
   var pos=middle+Vector2(0,51)
   compass.draw_style_box(box("103546eb",0),Rect2(pos-Vector2(118,13),Vector2(236,26)))
   compass.draw_line(pos-Vector2(26,0),pos+Vector2(26,0),Color("45876e"),10.)
   compass.draw_circle(pos+Vector2(offset,0),9,color)
   break
  return
 for n in [moc,van]:
  var p=n.position+Vector3.UP*2.91
  if camera.is_position_behind(p) or (n==van and stage==0 and hero.position.z>46.):continue
  var at=camera.unproject_position(p)
  if at.y<92. or at.y>compass.size.y-156. or at.x<62. or at.x>compass.size.x-62.:continue
  if at.y<169. and (at.x<488. or at.x>compass.size.x-418.):continue
  compass.draw_style_box(box("103546ed",0),Rect2(at-Vector2(53,21),Vector2(106,42)))
  compass.draw_circle(at-Vector2(35,0),6,Color("ff7b48" if n==moc else "73ffe3"))
  compass.draw_string(font,at+Vector2(-25,8),"Mộc" if n==moc else "Vân",HORIZONTAL_ALIGNMENT_CENTER,67,21,Color("fff7e0"))

func goal():
 if stage<=1:return TreeTop.LOOK
 if stage==2:
  if route==2 and scraps<2:return TreeTop.PIECES[scraps]
  return TreeTop.POST-Vector3(1,0,-.43)
 if stage==3:return TreeTop.LIP
 return TreeTop.FINISH

func waypoint():
 return grove.around_lamp(hero.position,goal(),3.38) if stage>=4 else goal()

func near_goal():
 return goal().distance_to(hero.position)<1.25

func wind():
 return .5+.5*sin(vane*1.12)

func burr_pos():
 return Vector3(10.*cos(vane*1.18),15.13,47.)

func flight():
 return clampf(timer/DURATION,0.,1.) if anim=="glide" else 0.

func rings():
 return (stars&1)+((stars>>1)&1)+((stars>>2)&1)

func valid_point(p):
 if not (p is Vector3 and p.is_finite()):return false
 if stage>=4:
  if absf(p.y)>.01 or p.length()>18.9 or p.distance_to(TreeTop.TOWER)<2.86:return false
  for h in grove.houses:
   if p.distance_to(h)<3.35:return false
  return true
 var offset=p-TreeTop.TOP
 return absf(offset.y)<.01 and (Vector2(offset.x,offset.z)/TreeTop.EXTENT).length()<.935

func base():
 return [TreeTop.BEGIN,TreeTop.LOOK,TreeTop.LOOK,TreeTop.POST-Vector3(1.5,0,0),TreeTop.BEACH,TreeTop.FINISH][stage]

func save_game():
 if dry:return
 var cfg=ConfigFile.new()
 # A cutscene resumes on the stable side of the gap.
 var pos=TreeTop.LIP if anim in ["glide","wind"] else hero.position
 var data={"step":stage,"pos":pos,"yaw":yaw,"pitch":pitch,"mode":mode,"route":route,"scraps":scraps,"learned":learned,"blocked":blocked,"stars":stars if stage>=4 else 0,"vane":vane}
 for k in data:cfg.set_value("rescue",k,data[k])
 valid=journey.record(cfg)
 delta_save=0.

func restore():
 var raw=journey.snapshot()
 var cfg=ConfigFile.new()
 if raw=="" or cfg.parse(raw)!=OK:return
 stage=clampi(cfg.get_value("rescue","step",0),0,5)
 route=clampi(cfg.get_value("rescue","route",0),0,2)
 if stage>=2 and route==0:stage=1
 scraps=clampi(cfg.get_value("rescue","scraps",0),0,2)
 rescued=stage>=3
 learned=cfg.get_value("rescue","learned",false) or journey.earned(6) or stage>=4
 blocked=cfg.get_value("rescue","blocked",false)
 stars=clampi(cfg.get_value("rescue","stars",0),0,7) if stage>=4 else 0
 mode=clampi(cfg.get_value("rescue","mode",0),0,2)
 pitch=clampf(cfg.get_value("rescue","pitch",.29),.12,.85)
 yaw=float(cfg.get_value("rescue","yaw",0.))
 vane=float(cfg.get_value("rescue","vane",0.))
 hero.rotation.y=yaw
 var p=cfg.get_value("rescue","pos",base())
 hero.position=p if valid_point(p) else base()

func arrange():
 moc.position=companion(-1)
 van.position=companion(1) if rescued else TreeTop.LOST

func companion(side):
 var center=hero.position
 var offset=Vector3(1.76*side,0,.6)
 if stage==1 or (stage==2 and near_goal()):offset=Vector3(-1.23,0,-1.81)
 if stage==3 and center.distance_to(TreeTop.POST)<3.8 and side==1:offset=Vector3(.92,0,-1.79)
 if stage==5:offset.z=-.51
 var q=center+offset
 if valid_point(q):return q
 return center.lerp(TreeTop.FINISH if stage>=4 else TreeTop.TOP,.26)+Vector3(side*.69,0,0)

func checkpoint():
 if stage==5:return
 reset_input()
 anim=""
 timer=0.
 steer=0.
 if stage<4:stars=0
 hero.position=base()
 yaw=0.
 pitch=.3
 hero.rotation.y=0.
 arrange()
 resume()
 save_game()

func zoom():
 mode=(mode+1)%3
 pitch=[.29,.48,.78][mode]

func say(msg):
 speech=msg
 hint_time=3.4

func inspect():
 if paused:
  if roster:resume()
  return
 roster=true
 show_menu()
 print("P06_TEAM ",lit," ",trust," ",knot," ",worn," ",span," ",learned," ",rings())

func show_menu():
 super.show_menu()
 for b in [alt,compass,team]:b.hide()
 menu.get_parent().get_node("Rescue").visible=not roster and stage<5
 if stage==5:
  var line="Vân  “Sợi dây của hai bạn đã giữ được mình!”" if route==1 else "Vân  “Hai mảnh lá nhỏ đỡ được cả mình!”"
  letter.text="THANH DIỆP    •    CẢ NHÓM ĐÃ VỀ\n\n"+line+"\nMộc  “Tối nay, cậu sẽ kể mình nghe về nhà chứ?”\n\nĐã học lượn lá   •   Vòng phấn  %d/3\n"%rings()+("Móc gai đã chặn quả gai." if blocked else "Cả nhóm an toàn.")
 elif roster:
  var path_text="Chưa chọn" if route==0 else "Dây cứu hộ" if route==1 else "Cánh ghép lá"
  letter.text="NHÓM CỨU HỘ   •   TÁN LÁ\n\nMộc  ·  Đồng hành     Vân  ·  "+("Đã cứu" if rescued else "Chờ cứu")+"\nĐèn làng  ·  "+("Đang sáng" if lit else "Chưa thắp")+"     Tin cậy  %d/3\n"%trust+("Đang đeo đai" if worn else "Chưa đeo đai")+"   •   "+("Cầu còn nguyên" if span else "Chưa bắc cầu")+"\n"+("Biết bện đai" if knot else "Mộc hỗ trợ bện dây")+"   •   "+("Biết lượn" if learned else "Chưa học lượn")+"\n"+path_text+"   •   Vòng phấn  %d/3"%rings()
 else:
  letter.text="GIẢI CỨU TRÊN TÁN LÁ   /   P06\n\nQua quả gai khi đường trống hoặc dùng móc đỡ.\nCứu Vân bằng dây hoặc ghép hai mảnh lá.\nLên mép cao, đón gió và lái trái phải qua vòng.\nKéo trái để đi, vuốt phải để nhìn.\nSpace hành động  •  E lựa chọn khác  •  B nhóm\nV góc máy  •  J hành trình  •  Esc nghỉ"

func resume():
 if stage==5:
  stage=0
  route=0
  scraps=0
  stars=0
  blocked=false
  hit=false
  rescued=false
  timer=0.
  anim=""
  yaw=0.
  mode=0
  pitch=.29
  vane=0.
  hint_time=0.
  hero.position=TreeTop.BEGIN
  hero.rotation.y=0.
  arrange()
  save_game()
 roster=false
 team.show()
 compass.show()
 super.resume()

func _unhandled_input(ev):
 if ev is InputEventKey and ev.pressed and not ev.echo:
  if ev.keycode==KEY_B:
   inspect()
   return
  if ev.keycode==KEY_E and not paused:
   other()
   return
 super._unhandled_input(ev)

func step(n):
 stage=n
 reset_input()
 save_game()
 print("P06_STEP ",stage," ",route," ",scraps," ",learned," ",stars)
 refresh(false)
 if stage==5:show_menu()

func choose_route(id):
 route=id
 say(("Mộc  “Dùng nút bện ở khe lá nhé!”" if knot else "Mộc  “Mình giữ dây, bạn thả móc!”") if route==1 else "Mộc  “Gom hai mảnh lá màu ngọc nhé!”")
 step(2)
 walk()

func other():
 if paused or anim!="":return
 if stage==1:choose_route(2)
 elif stage==0 and not blocked:
  shield=2.3
  say("Đưa móc ra trước để đỡ quả gai.")
  print("P06_GUARD")

func walk():
 walking=true
 print("P06_WALK ",stage)

func guide():
 if paused:return
 if anim=="wind":
  anim=""
  return
 if anim!="":return
 if walking:
  reset_input()
  return
 if stage==1:
  choose_route(1)
  return
 if not near_goal():
  walk()
  return
 if stage==0:
  say("Vân  “Cứu mình với, lá sắp rách rồi!”")
  yaw=-.94
  pitch=.23
  step(1)
 elif stage==2:
  if route==2 and scraps<2:
   scraps+=1
   say("Còn một mảnh cạnh cờ gió." if scraps==1 else "Đã ghép cánh. Tới cọc gỗ cùng Mộc!")
   step(2)
   return
  anim="rope" if route==1 else "leaf"
  timer=0.
  yaw=-.74
  save_game()
  print("P06_CAST ",anim)
 elif stage==3:
  if not learned:
   learned=true
   say("Mộc  “Kéo trái phải để lái cánh!”")
   save_game()
   print("P06_LEARN")
   return
  anim="wind"
  timer=0.
  yaw=0.
  save_game()
  print("P06_ARMED")
 elif stage==4:
  if moc.position.distance_to(hero.position)>3.8 or van.position.distance_to(hero.position)>3.8:
   say("Đợi hai bạn tới gần nhé.")
   return
  step(5)

func follow(n,target,dt):
 var old=n.position
 n.position=n.position.move_toward(target,dt*7.9)
 n.animate(dt,(n.position-old)/maxf(.001,dt),true)

func cross(dt):
 var u=clampf((timer-1.18)/3.2,0.,1.)
 var k=smoothstep(0.,1.,u)
 var end=hero.position+Vector3(1.31,0,-.96)
 van.position=TreeTop.LOST.lerp(end,k)
 if anim=="leaf":van.position.y+=3.55*sin(k*PI)
 else:van.position.y+=(.52*k-.47*sin(k*PI))*(1.-smoothstep(.88,1.,k))
 van.rotation.y=2.42
 van.animate(dt,Vector3.ZERO,timer<1.18)
 hero.animate(dt,Vector3.ZERO,true)
 follow(moc,TreeTop.POST+Vector3(-.67,0,-1.32),dt)
 for side in [-1,1]:
  van.parts[side][3].rotation.x=2.72 if u>0. else .33
  if anim=="rope":moc.parts[side][3].rotation.x=1.31
 if timer>=4.39:
  var line="Vân  “May có sợi dây của hai bạn!”" if route==1 else "Vân  “Gió đã đưa mình qua rồi!”"
  say(line)
  rescued=true
  anim=""
  yaw=.66
  pitch=.35
  van.position=end
  step(3)

func glide(dt,motion):
 var u=flight()
 var old=hero.position
 steer=lerpf(steer,motion.x,1.-exp(-dt*8.))
 var pos=TreeTop.LIP.lerp(TreeTop.BEACH,u)
 pos.y+=.67*sin(PI*u)
 pos.x=clampf(old.x+5.74*steer*dt,-4.4,4.4)
 hero.position=pos
 hero.rotation.y=-steer*.52
 hero.animate(dt,Vector3.ZERO,false)
 if timer-dt<3.38 and timer>=3.38:print("P06_AIR")
 for i in 3:
  var center=TreeTop.RINGS[i]
  if old.z>center.z and pos.z<=center.z and absf(pos.x-center.x)<=1.42:
   stars|=1<<i
   flash=.5
   print("P06_RING ",i)
 for side in [-1,1]:
  var n=moc if side<0 else van
  var half=sin(PI*u)
  n.position=pos+Vector3(side*(1.78+3.22*half)-pos.x*.49*half,.37*half,.69+.61*half)
  n.rotation.y=hero.rotation.y*.23
  n.animate(dt,Vector3.ZERO,false)
 if u>=1.:
  anim=""
  yaw=0.
  pitch=.34
  steer=0.
  say("Mộc  “Đèn sen kia rồi!”" if lit else "Mộc  “Kia là quảng trường!”")
  step(4)

func advance(dt,motion):
 if paused:return
 elapsed+=dt
 vane+=dt
 delta_save+=dt
 hint_time=maxf(0.,hint_time-dt)
 flash=maxf(0.,flash-dt)
 shield=maxf(0.,shield-dt)
 if anim!="":
  timer+=dt
  if anim=="wind":
   if wind()>.6 and near_goal() and hero.position.y>12.:
    anim="glide"
    timer=0.
    stars=0
    hero.position=TreeTop.LIP
    arrange()
    print("P06_TAKEOFF ",wind())
  elif anim=="glide":glide(dt,motion)
  else:cross(dt)
  return
 if motion.length()>.11:walking=false
 var dir=Vector3(motion.x,0,motion.y).rotated(Vector3.UP,yaw)
 var speed=5.9 if stick.length()>.78 or Input.is_key_pressed(KEY_SHIFT) else 3.25
 if walking:
  dir=hero.position.direction_to(waypoint())
  yaw=lerp_angle(yaw,atan2(-dir.x,-dir.z),1.-exp(-dt*4.35))
  speed=5.42
  if stage==0 and not blocked and shield<=0. and hero.position.z>49.1 and hero.position.z<49.84 and absf(10.*cos((vane+.47)*1.18)-hero.position.x)<5.85:
   dir=Vector3.ZERO
   say("Mộc  “Chờ quả gai lăn qua!”")
 vel=vel.lerp(dir*speed,1.-exp(-dt*13.))
 var q=hero.position+dt*vel
 if stage>=4 and q.length()>18.9 and motion.length()>.1:
  journey.outside()
  return
 if valid_point(q):hero.position=q
 else:
  vel=Vector3.ZERO
  if walking:
   reset_input()
   say("Quay về mốc để tìm đường nhé.")
 if stage==0 and not blocked and (hero.position+Vector3.UP).distance_to(burr_pos())<(2.88 if shield>0. else 1.49):
  if shield>0.:
   blocked=true
   flash=.5
   say("Mộc  “Móc đã gạt quả gai rồi!”")
   print("P06_DEFLECT")
   save_game()
  else:
   hit=true
   hero.position=TreeTop.BEGIN
   vel=Vector3.ZERO
   arrange()
   say("Lùi lại! Chờ quả gai hoặc dùng móc.")
   print("P06_RETREAT")
 hero.animate(dt,vel,true)
 follow(moc,companion(-1),dt)
 if rescued:follow(van,companion(1),dt)
 if walking and near_goal():
  reset_input()
  if stage==0:yaw=-.58
  if stage==2:yaw=-.79 if route==1 or scraps==2 else yaw+.72
  if stage==3:
   yaw=0.
   pitch=.52
  if stage==4:
   yaw=0.
   pitch=.28
  save_game()
  print("P06_AT ",stage," ",scraps)
 elif delta_save>1.8 and vel.length()>.11:save_game()

func refresh(snap,dt=0.):
 if not moc:return
 var f=1. if snap else 1.-exp(-dt*5.3)
 var flight_view=anim=="glide"
 var crossing=anim in ["leaf","rope"]
 var turn=yaw
 var angle=pitch
 var radius=float([7.6,11.2,14.5][mode])
 var focus=hero.position+Vector3.UP*1.35
 if crossing:
  focus=hero.position.lerp(TreeTop.LOST,.5)+Vector3.UP*2.05
  turn=.09
  angle=.41
  radius=13.6
 elif stage==1 or (stage==2 and (route==1 or scraps==2) and near_goal()):
  focus=hero.position.lerp(TreeTop.LOST,.43)+Vector3.UP*1.47
  turn=-.21 if stage==1 else .13
  angle=.45
  radius=16.9 if stage==1 else 12.6
 elif flight_view:
  turn=0.
  angle=1.08-.16*smoothstep(.3,.69,flight())
  radius=14.3
  focus+=Vector3(0,-1.52,-3.)
 elif stage==3 and near_goal():
  angle=maxf(.57,angle)
  radius=maxf(9.,radius)
 elif stage>=4 and hero.position.distance_to(TreeTop.FINISH)<4.:
  focus.y+=1.54
  radius=maxf(radius,10.2)
 orbit=lerp_angle(orbit,turn,f)
 tilt=lerpf(tilt,angle,f)
 dist=lerpf(dist,radius,f)
 orbit_focus=focus if snap else orbit_focus.lerp(focus,1.-exp(-dt*10.))
 var arm=Vector3(0,sin(tilt),cos(tilt)).rotated(Vector3.UP,orbit)
 var reach=dist
 if stage>=4:
  var flat=Vector3(arm.x,0,arm.z)
  for h in grove.houses+[TreeTop.TOWER]:
   var a=h-hero.position
   var u=clampf(a.dot(flat)/flat.length_squared(),0.,dist)
   var r=2.6 if h==TreeTop.TOWER else 3.45
   if (a-flat*u).length()<r:reach=minf(reach,maxf(2.7,u-r))
 camera.position=orbit_focus+arm*reach
 camera.look_at(orbit_focus,Vector3.UP)
 grove.present(self,dt)
 compass.queue_redraw()
 status.text="P06 r1   •   TÁN LÁ   %d/5   •   NHÓM %d/3"%[stage,3 if rescued else 2]
 title.text=["Theo tiếng gọi","Vân mắc kẹt bên kia","Đến cọc dây","Tới mép lá cao","Về đèn sen","Cả nhóm đã về"][stage]
 hint.text=["Tránh quả gai hoặc dùng móc đỡ.","Mộc  “Mình có dây. Hay ghép lá?”","Mộc giữ nút, bạn tung móc.","Cờ căng là lúc có thể lượn.","Đưa Vân và Mộc về quảng trường.","Vân đã an toàn."][stage]
 action.text=["Gọi Vân","Dùng dây","Thả móc","Học lượn","Báo an","Đã xong"][stage]
 alt.visible=not paused and anim=="" and ((stage==0 and not blocked) or stage==1)
 alt.text="Đỡ quả gai" if stage==0 else "Ghép lá"
 if stage==2 and route==2:
  if scraps<2:
   title.text="Ghép cánh lá    %d/2"%scraps
   action.text="Nhặt mảnh lá"
   hint.text="Tìm hai mảnh lá màu ngọc."
  else:
   title.text="Tới cọc đón gió"
   action.text="Gửi cánh lá"
   hint.text="Thả cánh theo chiều gió sang Vân."
 if stage==3 and near_goal():
  title.text="Cất cánh về làng" if learned else "Học lượn với Mộc"
  if learned:action.text="Đón gió"
 if stage not in [1,5] and not near_goal():action.text="Dẫn đường"
 if walking:action.text="Dừng dẫn"
 if hint_time>0.:hint.text=speech
 if crossing:
  title.text="Kéo Vân qua khe" if route==1 else "Cánh lá đón Vân"
  hint.text="Mộc giữ chắc dây." if route==1 else "Hai mảnh lá đã đón được gió."
 if anim=="wind":
  title.text="Chờ gió nâng cánh"
  action.text="Dừng chờ"
  hint.text="Cánh lá sẽ tự mở khi đủ gió."
 if flight_view:
  title.text="Lượn về làng   •   %d/3"%rings()
  hint.text="Lái để đưa chấm vàng vào giữa."
 action.visible=not paused and not (flight_view or crossing)
 if not valid:hint.text="Trình duyệt chưa lưu được."
 cam_btn.text=["Góc gần","Góc xa","Góc cao"][mode]
