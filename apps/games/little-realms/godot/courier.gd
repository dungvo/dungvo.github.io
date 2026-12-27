extends "res://dew.gd"
const Yard=preload("res://courtyard.gd")
const START=Vector3(-1,0,3)
const TITLES=["Nhận thư của Mộc","Tới ngã ba cờ","Đến nhà Hạ","Mang hồi âm về","Trở lại rừng cỏ","Thư đã tới nơi"]
var alternate=Button.new()
var compass=Control.new()
var route=0
var outward=0
var index=0
var rest_pos=START
var seeds=0
var mode=0
var waiting=false
var wind=0.
var cycle=0.
var dual=false
var last_saved=0.
var known=false
var notice=""
var prev_zone=-1
var gust_stops=0

func _ready():
 grove.free()
 grove=Yard.new()
 hero.position=START
 path="user://lr-p03-r1.cfg"
 pitch=.24
 super._ready()
 for child in get_children():
  if child is WorldEnvironment:
   child.environment.fog_density=.016
   child.environment.fog_light_color=Color("a4ccbc")
   child.environment.background_color=Color("ffdda0")
  if child is DirectionalLight3D:
   child.light_energy=.63
   child.rotation_degrees=Vector3(-51,43,0)
 if OS.has_feature("web") and not dry:
  await RenderingServer.frame_post_draw
  if hero.body and grove.chunks.size()==5:print("P03_RENDERED ",stage," ",route," ",index," ",zone())

func interface_ui():
 super.interface_ui()
 action.custom_minimum_size=Vector2(238,85)
 button(hud,alternate,"Qua sân",direct)
 alternate.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
 alternate.grow_horizontal=Control.GROW_DIRECTION_BEGIN
 alternate.grow_vertical=Control.GROW_DIRECTION_BEGIN
 alternate.position-=Vector2(51,148)
 alternate.custom_minimum_size=Vector2(238,81)
 cam_btn.custom_minimum_size.x=156
 rest.custom_minimum_size.x=116
 hud.add_child(compass)
 compass.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 compass.mouse_filter=Control.MOUSE_FILTER_IGNORE
 compass.draw.connect(indicators)

func indicators():
 if paused:return
 var w=compass.size.x
 var mid=Vector2(w*.5,61)
 var delta=(goal()-hero.position).rotated(Vector3.UP,-orbit)
 if delta.length()>1.:
  var d=Vector2(delta.x,delta.z).normalized()
  compass.draw_circle(mid,32,Color("102b29e6"))
  compass.draw_arc(mid,31,0,TAU,48,Color("ffdf92"),2,true)
  compass.draw_colored_polygon(PackedVector2Array([mid+d*22.,mid-d*14.+d.orthogonal()*12.,mid-d*7.,mid-d*14.-d.orthogonal()*12.]),Color("ffda70"))
 # A pocket map. The two paths, wind shelters and player use the same world positions.
 var origin=Vector2(w-183,138)
 compass.draw_style_box(box("102e2cde",0),Rect2(origin-Vector2(120,25),Vector2(249,137)))
 for path_id in [1,2]:
  var points=Yard.SHADE if path_id==1 else Yard.OPEN
  var pts=PackedVector2Array()
  for p in [Yard.HOME]+points+[Yard.TREE]:pts.append(origin+Vector2(-p.z-92,p.x+49))
  var c=Color("75dfbc" if path_id==1 else "ffbd69")
  if route!=0 and route!=path_id:c.a=.33
  compass.draw_polyline(pts,c,4 if route==path_id else 2,true)
  for q in pts:compass.draw_circle(q,4,c)
 for i in 3:
  var p=Yard.GOLD[i]
  if (seeds & (1<<i))==0:compass.draw_circle(origin+Vector2(-p.z-92,p.x+49),5,Color("ffdd50"))
 var at=origin+Vector2(-hero.position.z-92,hero.position.x+49)
 compass.draw_circle(at,10,Color("35262d"))
 compass.draw_circle(at,7,Color("fffdf4"))
 var font=ThemeDB.fallback_font
 compass.draw_string(font,origin+Vector2(-96,6),"Mộc",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("fffced"))
 compass.draw_string(font,origin+Vector2(69,6),"Hạ",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("fffced"))
 var wtxt="Gió mạnh" if wind>.43 else "Gió dịu"
 if waiting:wtxt="Chờ gió"
 compass.draw_string(font,origin+Vector2(-102,97),wtxt,HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("fff6d3"))
 for i in 6:
  var c=Color("ffb463" if wind>.43 else "8be6c0") if wind>.16*i else Color("537270")
  compass.draw_rect(Rect2(origin+Vector2(0+17*i,85),Vector2(13,11)),c)

func show_menu():
 super.show_menu()
 compass.hide()
 alternate.hide()
 if stage==5:
  letter.text="HỒI ÂM TỪ GỐC CÂY\n\n“Nhờ có thư báo gió, chúng mình đã kịp\ncuốn chỉ vào nhà. Hẹn bạn ở khe lá!”\n\nĐi  •  "+route_name(outward)+"     Về  •  "+route_name(route)+"\nHạt nắng  •  "+str(count_seeds())+" / 3"
  if seeds==7:letter.text+="   ★   Người gom nắng"
 else:
  letter.text="BĂNG QUA SÂN GẠCH   /   P03\n\nKéo trái đi, vuốt phải nhìn. Đẩy hết cần để chạy.\nĐường xanh qua bóng cây, đường cam qua sân.\nChấm vàng là hạt nắng, có thể bỏ qua.\nWASD đi • Shift chạy • V đổi góc • Space hành động\n1 đường râm • 2 qua sân • Esc nghỉ • Enter tiếp tục"

func resume():
 if stage==5:
  stage=0
  seeds=0
  route=0
  outward=0
  index=0
  rest_pos=START
  hero.position=START
  yaw=0.
  hero.rotation.y=0.
  elapsed=0.
  cycle=0.
  wind=0.
  hint_time=0.
  waiting=false
  gust_stops=0
  save_game()
 paused=false
 modal.hide()
 for b in [action,cam_btn,rest,compass]:b.show()
 refresh(true)

func zoom():
 mode=(mode+1)%3
 pitch=[.24,.36,.74][mode]
 print("P03_VIEW ",mode)

func checkpoint():
 if stage==5:return
 reset_input()
 waiting=false
 hero.position=rest_pos
 yaw=PI if stage>=3 else 0.
 resume()
 save_game()
 print("P03_REST ",stage," ",index)

func count_seeds():
 return (seeds&1)+((seeds>>1)&1)+((seeds>>2)&1)

func zone():
 return clampi(floori(-hero.position.z/Yard.BANDS),-1,8)

func save_game():
 if dry:return
 var cfg=ConfigFile.new()
 var data={"step":stage,"pos":hero.position,"yaw":yaw,"mode":mode,"pitch":pitch,"route":route,"out":outward,"index":index,"camp":rest_pos,"seeds":seeds,"time":elapsed,"cycle":cycle}
 for k in data:cfg.set_value("courier",k,data[k])
 if journey:
  valid=journey.record(cfg)
  last_saved=elapsed
  return
 valid=cfg.save(path)==OK
 if OS.has_feature("web"):valid=JavaScriptBridge.get_interface("window").writeCourier(cfg.encode_to_text())
 last_saved=elapsed

func safe(p):
 return p is Vector3 and p.is_finite() and absf(p.y)<.02 and p.x>=-40. and p.x<=37. and p.z>=-183.5 and p.z<=9.

func restore():
 var cfg=ConfigFile.new()
 var prior=ConfigFile.new()
 var raw=""
 if journey:
  raw=journey.snapshot()
  known=journey.earned(2)
  if raw=="":return
 elif OS.has_feature("web"):
  var win=JavaScriptBridge.get_interface("window")
  raw=win.readCourier()
  known=prior.parse(win.readLeaf())==OK and prior.get_value("leaf","step",0)==5
 else:known=prior.load("user://lr-p02-r1.cfg")==OK and prior.get_value("leaf","step",0)==5
 if raw!="":
  if cfg.parse(raw)!=OK:return
 elif cfg.load(path)!=OK:return
 stage=clampi(int(cfg.get_value("courier","step",0)),0,5)
 route=clampi(int(cfg.get_value("courier","route",0)),0,2)
 outward=clampi(int(cfg.get_value("courier","out",0)),0,2)
 index=clampi(int(cfg.get_value("courier","index",0)),0,points().size())
 yaw=float(cfg.get_value("courier","yaw",0.))
 pitch=clampf(float(cfg.get_value("courier","pitch",.24)),.12,.84)
 mode=clampi(int(cfg.get_value("courier","mode",0)),0,2)
 elapsed=maxf(0.,float(cfg.get_value("courier","time",0.)))
 cycle=fposmod(float(cfg.get_value("courier","cycle",0.)),12.)
 wind=gust(cycle)
 last_saved=elapsed
 seeds=clampi(int(cfg.get_value("courier","seeds",0)),0,7)
 var camp=cfg.get_value("courier","camp",START)
 rest_pos=camp if safe(camp) else START
 var p=cfg.get_value("courier","pos",START)
 hero.position=p if safe(p) else rest_pos
 hero.rotation.y=yaw

func route_name(id):
 return ["Chọn đường","Đường râm","Qua sân"][id]

func points():
 return Yard.SHADE if route==1 else Yard.OPEN

func choosing():
 return (stage==2 or stage==3) and route==0

func goal():
 if stage==0 or stage>=4:return Yard.HOME
 if stage==1:return Yard.GATE
 if choosing():return Yard.GATE if stage==2 else Yard.TREE
 var pts=points()
 if stage==2:return pts[index] if index<pts.size() else Yard.TREE
 return pts[pts.size()-1-index] if index<pts.size() else Yard.GATE

func near(p):
 return hero.position.distance_to(p)<1.56

func select_path(id):
 if paused or not choosing():return
 route=id
 if stage==2:outward=id
 index=1 if stage==2 else 0
 if id==2:cycle=0.
 walking=true
 say("Dưới tán lá, gió không đẩy bạn." if id==1 else "Trú bên cờ đỏ khi gió mạnh.")
 save_game()
 print("P03_ROUTE ",stage," ",route)

func direct():
 select_path(2)

func say(msg):
 notice=msg
 hint_time=2.3

func step(n):
 stage=n
 walking=false
 waiting=false
 vel=Vector3.ZERO
 rest_pos=hero.position
 if stage==2 or stage==3:
  route=0
  index=0
 if stage==3:
  yaw=PI
  say("Hạ đã nhận thư. Đưa hồi âm về nhé!")
 save_game()
 print("P03_STEP ",stage)
 if stage==5:
  refresh(true)
  show_menu()

func guide():
 if paused:return
 if choosing():
  select_path(1)
  return
 if stage==0 and near(Yard.HOME):
  step(1)
  return
 if stage==2 and near(Yard.TREE):
  step(3)
  return
 if stage==4 and near(Yard.HOME):
  step(5)
  return
 walking=not walking
 waiting=false
 hint_time=0.
 if walking:print("P03_GUIDE ",stage)

func _unhandled_input(ev):
 if ev is InputEventKey and ev.pressed and not ev.echo and not paused:
  if ev.keycode==KEY_1:select_path(1)
  if ev.keycode==KEY_2:select_path(2)
 if ev is InputEventScreenDrag and ev.index==look_id and finger>=0 and not dual and stick.length()>.2:
  dual=true
  print("P03_DUAL")
 super._unhandled_input(ev)

static func gust(t):
 return smoothstep(0.,1.,t)*(1.-smoothstep(4.,5.,t))

func progress():
 if stage==1 and near(Yard.GATE):
  step(2)
  return
 if choosing():return
 if stage==2 and near(Yard.TREE) or stage in [0,4] and near(Yard.HOME):
  if walking:print("P03_AT ",stage)
  walking=false
  vel=Vector3.ZERO
  return
 if stage==3 and near(Yard.GATE):
  step(4)
  return
 if stage in [2,3] and index<points().size() and near(goal()):
  rest_pos=goal()
  index+=1
  save_game()
  print("P03_POST ",stage," ",route," ",index)

func advance(dt,motion):
 if paused:return
 elapsed+=dt
 cycle=fposmod(cycle+dt,12.)
 wind=gust(cycle)
 hint_time=maxf(0.,hint_time-dt)
 if motion.length()>.11:walking=false
 var dir=Vector3(motion.x,0,motion.y).rotated(Vector3.UP,yaw)
 var speed=6.8 if Input.is_key_pressed(KEY_SHIFT) or stick.length()>.78 else 3.08
 var outside=not Yard.sheltered(hero.position)
 var hold=walking and route==2 and index>0 and stage in [2,3] and not outside and hero.position.distance_to(rest_pos)<5. and (cycle<5. or cycle>8.35) and goal().z<=-32. and goal().z>=-152. and absf(goal().z-rest_pos.z)>26. and absf(goal().z-rest_pos.z)<32.
 if hold and not waiting:
  gust_stops+=1
  print("P03_WAIT ",stage," ",index)
 waiting=hold
 if walking:
  dir=Vector3.ZERO if hold else hero.position.direction_to(goal())
  speed=9.15
  if not hold:yaw=lerp_angle(yaw,atan2(-dir.x,-dir.z),1.-exp(-dt*4.5))
 vel=vel.lerp(dir*speed,1.-exp(-dt*13.))
 var drift=wind*3.45 if outside and not choosing() else 0.
 var applied=vel+Vector3.RIGHT*drift
 hero.position+=applied*dt
 if not safe(hero.position):
  if journey:
   hero.position-=applied*dt
   if motion.length()>.1:journey.outside()
   return
  checkpoint()
  say("Về trạm gần nhất từ rìa vườn.")
  return
 hero.animate(dt,vel,true)
 hero.body.rotation.z-=drift*.039
 for i in 3:
  if (seeds & (1<<i))==0 and near(Yard.GOLD[i]):
   seeds|=1<<i
   say("Đã nhặt hạt nắng • %d/3"%count_seeds())
   save_game()
 progress()
 if zone()!=prev_zone:
  prev_zone=zone()
  save_game()
  print("P03_ZONE ",prev_zone)
 elif elapsed-last_saved>2. and applied.length()>.07:save_game()

func refresh(snap,dt=0.):
 var f=1. if snap else 1.-exp(-dt*9.)
 orbit=lerp_angle(orbit,yaw,f)
 tilt=lerpf(tilt,pitch,f)
 dist=lerpf(dist,float([6.,10.65,12.][mode]),f)
 var focus=hero.position+Vector3.UP*1.32
 var back=Vector3(0,sin(tilt),cos(tilt)).rotated(Vector3.UP,orbit)
 var arm=dist
 if back.z<0.:arm=minf(dist,maxf(2.,(hero.position.z+181.6)/-back.z))
 camera.position=focus+back*arm
 camera.look_at(focus,Vector3.UP)
 grove.present(elapsed,hero,stage,goal(),wind,seeds)
 compass.queue_redraw()
 var area="RỪNG CỎ" if hero.position.z>-37. else ("GỐC CÂY" if hero.position.z< -147. else ("LỐI RÂM" if hero.position.x<=-15. else "SÂN GẠCH"))
 status.text="P03 r1   •   %s    %d/5   •   NẮNG %d/3"%[area,stage,count_seeds()]
 title.text=TITLES[stage]
 hint.text=["Mộc gửi tin báo gió cho Hạ.","Theo đường đất đến hai lá cờ.","Trao thư cho Hạ ở cửa tròn.","Trở về theo cờ và mũi tên.","Đưa hồi âm cho Mộc.","Thư báo gió đã tới nơi."][stage]
 if known and stage==0:hint.text="Bản đồ trên lá chỉ tới nhà Hạ."
 if stage in [2,3] and route>0 and index<points().size():hint.text=route_name(route)+"  •  Trạm %d/%d"%[index+1,points().size()]
 if hint_time>0.:hint.text=notice
 cam_btn.text=["Góc gần","Góc xa","Góc cao"][mode]
 alternate.visible=choosing() and not paused
 action.text="Dừng dẫn" if walking else "Dẫn đường"
 if choosing():
  title.text="Chọn lối đi" if stage==2 else "Chọn đường về"
  hint.text="Xanh tránh gió, cam qua sân."
  action.text="Đường râm"
 elif waiting:
  title.text="Đang trú gió"
  hint.text="Tự đi sau %d giây • Kéo cần để đi ngay."%ceili(fposmod(5.-cycle,12.))
 elif stage==2 and near(Yard.TREE):action.text="Trao thư"
 elif stage==0 and near(Yard.HOME):action.text="Nhận thư"
 elif stage==4 and near(Yard.HOME):action.text="Báo tin"
 if not valid:hint.text="Không lưu được trên máy này."

func test_run():
 set_process(false)
 path="user://courier-test-%d.cfg"%OS.get_process_id()
 dry=false
 for a in [1,2]:
  for b in [1,2]:
   guide()
   move_until(0)
   guide()
   guide()
   move_until(2)
   select_path(a)
   move_until(2)
   assert(near(Yard.TREE))
   guide()
   select_path(b)
   move_until(4)
   guide()
   move_until(4)
   guide()
   assert(paused and stage==5)
   if a==2 or b==2:assert(gust_stops>0)
   restore()
   assert(stage==5 and outward==a and route==b)
   resume()
   restore()
   assert(stage==0 and route==0 and not paused)
 cycle=1.
 hero.position=Vector3(0,0,-75)
 for j in 30:advance(1./60.,Vector2.ZERO)
 assert(hero.position.x>1.)
 hero.position=Vector3(-23,0,-75)
 for j in 30:advance(1./60.,Vector2.ZERO)
 assert(hero.position.x==-23.)
 for p in Yard.GOLD:
  hero.position=p
  advance(.01,Vector2.ZERO)
 assert(seeds==7)
 guide()
 advance(.02,Vector2.RIGHT)
 assert(not walking)
 dry=true
 DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
 print("PASS P03 four journeys, crosswind, shade, seeds, chunks, save and replay")
 get_tree().quit()

func move_until(expected):
 for j in 4800:
  var old=zone()
  advance(1./60.,Vector2.ZERO)
  if old!=zone():
   var p=hero.position
   var look=yaw
   var t=cycle
   var i=index
   restore()
   assert(hero.position.distance_to(p)<.001 and absf(look-yaw)<.001 and absf(cycle-t)<.001 and i==index)
   refresh(true)
   assert(grove.chunks.size()==5)
  if not walking:break
 assert(stage==expected and not walking)
