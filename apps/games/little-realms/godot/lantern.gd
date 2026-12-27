extends "res://dew.gd"
const Village=preload("res://hamlet.gd")
const DAY=["Bến tối quá. Bạn tìm dầu giúp mình nhé!","Kho đổi một hạt lấy một bình dầu.","Cho mình hai bông để ép dầu nhé."]
const NIGHT=["Sáng rồi! Thuyền đã nhìn thấy bến.","Mình lại đếm được từng hạt giống.","Ánh sáng dẫn ong về vườn rồi!"]
var route=0
var flowers=0
var found=false
var oil=false
var lit=false
var trusted=0
var visit=0
var mode=0
var ledger=false
var carried=false
var delta_save=0.
var speech=""
var extra=Button.new()
var bag=Button.new()
var map=Control.new()
var equipped=false
var knows=false
var span=false

func _ready():
 grove.free()
 grove=Village.new()
 hero.position=Village.START
 pitch=.26
 var prior=journey.bridge_state()
 equipped=prior.get_value("thread","worn",false)
 knows=prior.get_value("thread","skill",false)
 span=prior.get_value("thread","span",false)
 super._ready()
 if equipped:grove.torus(Vector3.UP*1.02,.41,.99,"ff9836",hero)
 for c in get_children():
  if c is WorldEnvironment:
   c.environment.ambient_light_color=Color("a2c9fa")
   c.environment.ambient_light_energy=.63
   c.environment.background_color=Color("f9a975")
   c.environment.fog_light_color=Color("5276a1")
   c.environment.fog_density=.022
  if c is DirectionalLight3D:
   c.rotation_degrees=Vector3(-39,-45,0)
   c.light_color=Color("ffd8b4")
   c.light_energy=.42
 grove.sun_level=1. if lit else 0.
 refresh(true)
 print("P05_READY ",stage," ",lit," ",equipped," ",knows," ",span," ",journey.sun())

func interface_ui():
 super.interface_ui()
 action.custom_minimum_size=Vector2(242,86)
 cam_btn.custom_minimum_size.x=159
 rest.custom_minimum_size.x=118
 button(hud,extra,"",other)
 button(hud,bag,"Sổ kho",inventory)
 for b in [extra,bag]:
  b.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
  b.grow_horizontal=Control.GROW_DIRECTION_BEGIN
  b.grow_vertical=Control.GROW_DIRECTION_BEGIN
 extra.position-=Vector2(51,148)
 extra.custom_minimum_size=Vector2(242,82)
 bag.position-=Vector2(306,46)
 bag.custom_minimum_size=Vector2(153,86)
 hud.add_child(map)
 map.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 map.mouse_filter=Control.MOUSE_FILTER_IGNORE
 map.draw.connect(markers)

func markers():
 if paused:return
 var font=ThemeDB.fallback_font
 var middle=Vector2(map.size.x*.5,61)
 var v=(goal()-hero.position).rotated(Vector3.UP,-orbit)
 if v.length()>1.49 and stage!=1:
  var d=Vector2(v.x,v.z).normalized()
  map.draw_circle(middle,31,Color("102c38e6"))
  map.draw_colored_polygon(PackedVector2Array([middle+d*22.,middle-d*14.+d.orthogonal()*12.,middle-d*7.,middle-d*14.-d.orthogonal()*12.]),Color("ffd17b"))
 for i in 3:
  var p=grove.villagers[i].position+Vector3.UP*2.96
  if camera.is_position_behind(p) or p.distance_to(hero.position)>20.:continue
  var xy=camera.unproject_position(p)
  if xy.y<129. or xy.y>map.size.y-168. or xy.x<64. or xy.x>map.size.x-64.:continue
  map.draw_style_box(box("0e2536e6",0),Rect2(xy-Vector2(53,22),Vector2(106,45)))
  map.draw_circle(xy-Vector2(34,0),6,Color(Village.HUES[i]))
  map.draw_string(font,xy+Vector2(-23,8),Village.NAMES[i],HORIZONTAL_ALIGNMENT_CENTER,66,22,Color("ffeed5"))

func safe(p):
 if not (p is Vector3 and p.is_finite()) or absf(p.y)>.05 or p.length()>19.4:return false
 if p.distance_to(Village.TOWER)<2.35:return false
 for h in grove.houses:
  if p.distance_to(h)<3.1:return false
 return true

func goal():
 if visit in [1,2]:return Village.AT[visit]
 if stage==0 and visit==3:return Village.BOTTLE
 if stage==2:return Village.SEED if route==1 else Village.BLOOMS[mini(flowers,1)]
 if stage==3:return Village.AT[route]
 if stage==4 and not lit:return Village.BASE
 return Village.AT[0]

func near_goal():
 return hero.position.distance_to(goal())<1.39

func save_game():
 if dry:return
 var cfg=ConfigFile.new()
 var data={"step":stage,"pos":hero.position,"yaw":yaw,"mode":mode,"pitch":pitch,"route":route,"flowers":flowers,"seed":found,"oil":oil,"lit":lit,"trust":trusted,"visit":visit,"carried":carried}
 for k in data:cfg.set_value("village",k,data[k])
 valid=journey.record(cfg)
 delta_save=0.

func restore():
 var raw=journey.snapshot()
 var cfg=ConfigFile.new()
 if raw=="" or cfg.parse(raw)!=OK:return
 var data={}
 for k in cfg.get_section_keys("village"):data[k]=cfg.get_value("village",k)
 stage=clampi(data.get("step",0),0,5)
 route=clampi(data.get("route",0),0,3)
 flowers=clampi(data.get("flowers",0),0,2)
 found=data.get("seed",false)
 oil=data.get("oil",false)
 lit=data.get("lit",false)
 trusted=clampi(data.get("trust",0),0,7)
 visit=clampi(data.get("visit",0),0,3)
 carried=data.get("carried",false)
 yaw=float(data.get("yaw",0.))
 hero.rotation.y=yaw
 mode=clampi(data.get("mode",0),0,2)
 pitch=clampf(data.get("pitch",.26),.12,.85)
 var p=data.get("pos",Village.START)
 hero.position=p if safe(p) else Village.START

func checkpoint():
 if stage==5:return
 reset_input()
 hero.position=Village.START
 yaw=0.
 ledger=false
 resume()
 save_game()

func zoom():
 mode=(mode+1)%3
 pitch=[.26,.45,.79][mode]

func say(s):
 speech=s
 hint_time=3.4

func trust():
 return (trusted&1)+((trusted>>1)&1)+((trusted>>2)&1)

func account():
 if route==1 and stage>=4:return "Hạ   +1 hạt   /   −1 dầu"
 if route==2 and stage>=4:return "Sim   +2 hoa   /   +1 dầu ép   /   −1 dầu"
 if route==3 and (oil or lit):return "Bến   −1 dầu"
 return "Chưa xuất dầu"

func inventory():
 if paused:
  if ledger:resume()
  return
 ledger=true
 show_menu()
 print("P05_BAG ",account()," ",oil," ",lit)

func show_menu():
 super.show_menu()
 for b in [bag,map,extra]:b.hide()
 menu.get_parent().get_node("Rescue").visible=not ledger and stage<5
 if stage==5:
  letter.text="BẾN THANH DIỆP   •   ĐÊM ĐẦU\n\nMộc  “Nhìn kìa, thuyền đã về! Nhưng trên\ntán lá vẫn có ai đang gọi. Mai mình đi cùng bạn.”\n\n"+account()+"\nĐã thắp đèn    •    Tin cậy  %d/3"%trust()
 elif ledger:
  var bonds=[]
  for i in 3:
   if trusted&(1<<i):bonds.append(Village.NAMES[i])
  var kit=("Đai đã đeo" if equipped else "Biết bện đai") if knows else "Chưa học bện đai"
  letter.text="SỔ KHO   •   THANH DIỆP\n\nTúi   ·   %d hạt    %d hoa    %d dầu\nKho Hạ   ·   %d bình dầu còn lại\n%s\nĐèn   ·   %s\nTin cậy   ·   %s\n%s   •   %s"%[journey.sun()+int(found and stage<4),flowers if stage<4 else 0,int(oil),2-int(route==1 and stage>=4),account(),"Đã dùng 1 dầu" if lit else "Chưa thắp",", ".join(bonds) if bonds else "Chưa có",kit,"Cầu còn nguyên" if span else "Chưa có cầu"]
 else:
  letter.text="ĐÈN LÀNG THANH DIỆP   /   P05\n\nKéo trái để đi, vuốt phải để nhìn.\nĐi theo đốm sáng hoặc chọn Dẫn đường.\nHạ đổi hạt lấy dầu. Sim ép hai bông thành dầu.\nCó thể tìm trước chai dầu rơi ở bến.\nSpace hành động  •  E lựa chọn khác  •  B sổ kho\nV góc máy  •  J hành trình  •  Esc nghỉ"

func resume():
 if stage==5:
  stage=0
  route=0
  trusted=0
  flowers=0
  visit=0
  carried=false
  oil=false
  found=false
  lit=false
  hint_time=0.
  hero.position=Village.START
  yaw=0.
  pitch=.26
  mode=0
  hero.rotation.y=0.
  grove.sun_level=0.
  save_game()
 ledger=false
 for b in [bag,map]:b.show()
 super.resume()

func _unhandled_input(ev):
 if ev is InputEventKey and ev.pressed and not ev.echo:
  if ev.keycode==KEY_B:
   inventory()
   return
  if ev.keycode==KEY_E and not paused:
   other()
   return
 super._unhandled_input(ev)

func step(n):
 stage=n
 reset_input()
 save_game()
 print("P05_STEP ",stage," ",route," ",flowers," ",oil," ",lit," ",trust())
 refresh(false)
 if stage==5:show_menu()

func walk():
 hint_time=0.
 walking=true
 print("P05_WALK ",stage," ",visit)

func start_route(id):
 route=id
 carried=id==1 and journey.sun()>0
 step(3 if carried else 2)
 walk()

func other():
 if paused or walking:return
 if stage==0 and not oil:
  visit=0 if visit==3 else 3
  save_game()
  walk()
 elif stage==1:start_route(2)
 elif stage==4 and lit:
  if visit!=0:visit=0
  else:visit=1 if (trusted&2)==0 else 2 if (trusted&4)==0 else 1
  save_game()
  walk()

func guide():
 if paused:return
 if walking:
  reset_input()
  return
 if stage==1:
  start_route(1)
  return
 if not near_goal():
  walk()
  return
 if stage==0:
  if visit==3:
   route=3
   oil=true
   visit=0
   say("Nhặt được dầu! Về báo với Mộc.")
   step(0)
   return
  trusted|=1
  say("Mộc  “Mang dầu đến đèn sen nhé!”" if oil else "Mộc  “Đổi hạt hay hái hoa cùng Sim?”")
  step(4 if oil else 1)
 elif stage==2:
  if route==1:
   found=true
   say("Đã nhặt hạt. Đem đổi tại kho Hạ.")
   step(3)
  else:
   flowers+=1
   say("Còn một bông bên lối rẽ." if flowers==1 else "Đủ hai bông. Mang đến cho Sim.")
   step(2 if flowers==1 else 3)
 elif stage==3:
  if route==1:
   if carried and journey.sun()>0:
    journey.logbook.set_value("book","spent",1+int(journey.logbook.get_value("book","spent",0)))
   elif not found:
    carried=false
    step(2)
    return
   say("Hạ  “Hạt này sẽ mọc thành cây đấy!”")
  else:
   if flowers!=2:return
   say("Sim  “Hai bông vừa đủ một bình!”")
  trusted|=1<<route
  oil=true
  step(4)
 elif stage==4:
  if not lit and oil:
   face_lamp()
   oil=false
   lit=true
   say("Đèn sáng rồi! Ghé thăm mọi người nhé.")
   print("P05_LIGHT ",route)
   step(4)
  elif lit and visit!=0:
   trusted|=1<<visit
   say(Village.NAMES[visit]+"  “"+NIGHT[visit]+"”")
   print("P05_VISIT ",visit)
   visit=0
   step(4)
  elif lit:step(5)

func face_lamp():
 yaw=.18
 mode=1
 pitch=.34
 hero.rotation.y=atan2(hero.position.x-Village.TOWER.x,hero.position.z-Village.TOWER.z)

func waypoint():
 var p=hero.position
 var q=goal()
 var to=q-p
 if p.length()>16.5 and p.normalized().dot(q.normalized())<.966:return p.normalized()*14.
 if to.length_squared()<.02:return q
 var a=Village.TOWER-p
 var foot=p+to*clampf(a.dot(to)/to.length_squared(),0.,1.)
 if foot.distance_to(Village.TOWER)<2.87:
  var r=p-Village.TOWER
  var theta=r.signed_angle_to(q-Village.TOWER,Vector3.UP)
  if r.length()<2.95:return Village.TOWER+r.normalized()*3.8
  return Village.TOWER+r.normalized().rotated(Vector3.UP,clampf(theta,-.72,.72))*4.2
 return q

func advance(dt,motion):
 if paused:return
 elapsed+=dt
 delta_save+=dt
 hint_time=maxf(0.,hint_time-dt)
 if motion.length()>.11:walking=false
 var dir=Vector3(motion.x,0,motion.y).rotated(Vector3.UP,yaw)
 var speed=5.7 if stick.length()>.78 or Input.is_key_pressed(KEY_SHIFT) else 3.12
 if walking:
  dir=hero.position.direction_to(waypoint())
  yaw=lerp_angle(yaw,atan2(-dir.x,-dir.z),1.-exp(-dt*4.8))
  speed=5.8
 vel=vel.lerp(dir*speed,1.-exp(-dt*13.))
 var p=hero.position+vel*dt
 if safe(p):hero.position=p
 else:
  vel=Vector3.ZERO
  if walking:
   reset_input()
   say("Đổi hướng hoặc về mốc ở bến.")
 hero.animate(dt,vel,true)
 if walking and near_goal():
  reset_input()
  if stage==4 and not lit:face_lamp()
  elif stage==2 or visit==3:yaw+=.71
  save_game()
  print("P05_AT ",stage," ",visit)
 elif delta_save>1.7 and vel.length()>.08:save_game()

func refresh(snap,dt=0.):
 var f=1. if snap else 1.-exp(-dt*8.)
 orbit=lerp_angle(orbit,yaw,f)
 tilt=lerpf(tilt,pitch,f)
 dist=lerpf(dist,float([6.6,10.,13.][mode]),f)
 # Lift the view at the foot of the lamp, then ease it back as the player leaves.
 var close=1.-smoothstep(1.4,4.5,hero.position.distance_to(Village.BASE))
 var lift=1.79*close if stage==4 and mode==1 else 0.
 var focus=hero.position+Vector3.UP*(1.31+lift)
 var arm=Vector3(0,sin(tilt),cos(tilt)).rotated(Vector3.UP,orbit)
 var reach=dist
 for h in grove.houses+[Village.TOWER]:
  var a=h-hero.position
  var flat=Vector3(arm.x,0,arm.z)
  var u=clampf(a.dot(flat)/flat.length_squared(),0.,dist)
  var r=2.42 if h==Village.TOWER else 3.48
  if (a-flat*u).length()<r:reach=minf(reach,maxf(2.53,u-r))
 camera.position=focus+arm*reach
 camera.look_at(focus,Vector3.UP)
 grove.present(self,dt)
 map.queue_redraw()
 status.text="P05 r1  •  THANH DIỆP   %d/5   •   TIN CẬY %d/3"%[stage,trust()]
 title.text=["Tìm Mộc ở bến","Chọn cách lấy dầu","Tìm hạt nắng","Đến kho của Hạ","Đèn sen giữa làng","Đêm ở Thanh Diệp"][stage]
 hint.text=["Lối bên trái có một chai dầu.","Một hạt nắng hoặc hai bông hoa.","Hạt rơi trên bãi cỏ phía tây.","Đổi một hạt lấy một bình dầu.","Đổ dầu vào đèn rồi châm bấc.","Thuyền đã thấy đường về bến."][stage]
 action.text=["Gặp Mộc","Đổi ở kho","Nhặt hạt","Đổi lấy dầu","Thắp đèn","Đã xong"][stage]
 extra.visible=not paused and not walking and ((stage==0 and not oil) or stage==1 or (stage==4 and lit))
 extra.text="Dầu ở bến" if visit==0 else "Về chỗ Mộc"
 if stage==0 and visit==3:
  action.text="Nhặt dầu"
  title.text="Chai dầu thất lạc"
 if stage==0 and oil:hint.text="Có sẵn dầu. Mang đến cho Mộc."
 if stage==1:extra.text="Tự hái hoa"
 if stage==2 and route==2:
  title.text="Hái hoa vàng    %d/2"%flowers
  hint.text="Sim cần hai bông để ép dầu."
  action.text="Hái hoa"
 if stage==3 and route==2:
  title.text="Gặp Sim ở vườn"
  hint.text="Ép hai bông thành một bình dầu."
  action.text="Ép dầu"
 if lit and stage==4:
  title.text="Báo tin cho Mộc" if visit==0 else "Thăm "+Village.NAMES[visit]
  hint.text="Có thể ghé kho và vườn trước khi về."
  action.text="Báo tin" if visit==0 else "Trò chuyện"
  if visit==0:extra.text="Thăm Hạ" if (trusted&2)==0 or (trusted&4)!=0 else "Thăm Sim"
 if stage not in [1,5] and not near_goal():action.text="Dẫn đường"
 if walking:action.text="Dừng dẫn"
 if not walking:
  for i in 3:
   if hero.position.distance_to(Village.AT[i])<2.8:hint.text=Village.NAMES[i]+"  “"+(NIGHT if lit else DAY)[i]+"”"
 if hint_time>0.:hint.text=speech
 if not valid:hint.text="Máy chưa cho phép lưu."
 cam_btn.text=["Góc gần","Góc xa","Góc cao"][mode]
