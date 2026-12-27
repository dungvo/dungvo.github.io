extends "res://dew.gd"
const Pond=preload("res://pond.gd")
const SMALL=1./36.
const START=Vector3(-.95,0,3.55)
const NAMES=["Cắm cờ trên lá","Theo đom đóm","Mảnh bản đồ","Đưa lá qua ao","Tìm lại cờ đỏ","Đường sang sân gạch"]
const VERBS=["Cắm cờ","Hứng sương","Lấy bản đồ","Đẩy lá","Mở đường","Đã tìm thấy"]
var mark=Pond.STEM
var tiny=false
var factor=1.
var motion_kind=""
var clock=0.
var anchor=Vector3.ZERO
var heading=0.
var facing=0.
var mode=0
var has_strap=false
var compass=Control.new()
var resize_btn=Button.new()
var toast=""
var saving=0.
var dual=false
var exit_needed=false
var view_range=5.7



func _ready():
 grove.free()
 grove=Pond.new()
 path="user://lr-p02-r1.cfg"
 hero.position=START
 pitch=.51
 super._ready()
 for child in get_children():
  if child is WorldEnvironment:
   child.environment.fog_density=.019
   child.environment.fog_light_color=Color("91c9b4")
   child.environment.background_color=Color("ffe2aa")
  if child is DirectionalLight3D:
   child.rotation_degrees=Vector3(-51,48,0)
   child.light_energy=.67
   child.directional_shadow_max_distance=13.
 if OS.has_feature("web") and not dry:
  await RenderingServer.frame_post_draw
  if hero.body and grove.shape.size()>70:print("P02_RENDERED ",stage," ",tiny," ",grove.host(hero.position))

func interface_ui():
 super.interface_ui()
 action.pressed.disconnect(guide)
 action.pressed.connect(interact)
 action.custom_minimum_size=Vector2(220,85)
 hud.add_child(compass)
 compass.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 compass.mouse_filter=Control.MOUSE_FILTER_IGNORE
 compass.draw.connect(draw_compass)
 button(hud,resize_btn,"Thu nhỏ",change_size)
 resize_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
 resize_btn.grow_horizontal=Control.GROW_DIRECTION_BEGIN
 resize_btn.grow_vertical=Control.GROW_DIRECTION_BEGIN
 resize_btn.position-=Vector2(291,46)
 resize_btn.custom_minimum_size=Vector2(170,85)
 cam_btn.custom_minimum_size.x=164
 rest.custom_minimum_size.x=118

func draw_compass():
 if stage>=5 or close_enough() or motion_kind!="":return
 var target=(goal()-hero.position).rotated(Vector3.UP,-orbit)
 var d=Vector2(target.x,target.z).normalized()
 var center=Vector2(compass.size.x*.5,62.)
 compass.draw_circle(center,32,Color("102b29de"))
 compass.draw_arc(center,31,0,TAU,40,Color("ffe5929c"),2,true)
 var arrow=PackedVector2Array([center+d*22.,center-d*13.+d.orthogonal()*12.,center-d*7.,center-d*13.-d.orthogonal()*12.])
 compass.draw_colored_polygon(arrow,Color("ffdc77"))

func show_menu():
 super.show_menu()
 compass.hide()
 resize_btn.hide()
 letter.text="CHIẾC LÁ RÁCH ĐÔI   /   P02\n\nĐi bằng cần trái, vuốt phải để nhìn.\nTheo đom đóm đến vòng vàng.\nWASD đi  •  V góc máy  •  G dẫn đường\nC đổi cỡ  •  Space hành động  •  Esc nghỉ" if stage<5 else "MẢNH BẢN ĐỒ   /   01\n\nLá đã trôi qua ao, cờ vẫn bên đường gân cũ.\nDưới ánh sương, dòng chữ của Mộc hiện ra.\n\n“Qua sân gạch, cứ đi theo bóng cây.”\n\nĐã mở đường  •  Sân gạch"

func resume():
 if stage==5:
  stage=0
  tiny=false
  factor=1.
  mark=Pond.STEM
  mode=0
  yaw=0.
  pitch=.51
  hero.position=START
  hero.rotation.y=0.
  grove.move_leaf(0.)
  hint_time=0.
  exit_needed=false
  save_game()
 paused=false
 modal.hide()
 for b in [rest,cam_btn,compass,action,resize_btn]:b.show()
 refresh(true)

func checkpoint():
 if stage==5:return
 reset_input()
 motion_kind=""
 grove.move_leaf(1. if stage>=4 else 0.)
 tiny=stage==1 or stage==2 or stage==4
 factor=SMALL if tiny else 1.
 hero.position=START if stage==0 else grove.world([Pond.STEM,mark,Pond.DROP,Pond.OPEN,Pond.OPEN][stage])
 heading=grove.blade.rotation.y
 yaw=heading+(PI if stage==4 else 0.)
 hero.rotation.y=yaw
 pitch=.26 if tiny else .54
 exit_needed=false
 hint_time=0.
 resume()
 save_game()
 print("P02_CHECKPOINT ",stage)

func zoom():
 mode=(mode+1)%3
 pitch=[.23 if tiny else .51,.44,.93][mode]
 print("P02_VIEW ",mode)

func remember():
 var host_id=grove.host(hero.position)
 var on_leaf=host_id=="leaf"
 var rot=grove.blade.rotation.y if on_leaf else 0.
 return {"host":host_id,"point":grove.local(hero.position) if on_leaf else hero.position,"look":yaw-rot,"face":hero.rotation.y-rot}

func save_game():
 if dry or motion_kind!="":return
 var cfg=ConfigFile.new()
 var data=remember()
 data.merge({"step":stage,"tiny":tiny,"pin":mark,"pitch":pitch,"mode":mode})
 for key in data:cfg.set_value("leaf",key,data[key])
 if journey:
  valid=journey.record(cfg)
  saving=0.
  return
 valid=cfg.save(path)==OK
 if OS.has_feature("web"):valid=JavaScriptBridge.get_interface("window").writeLeaf(cfg.encode_to_text())
 saving=0.

func restore():
 var prev=ConfigFile.new()
 var cfg=ConfigFile.new()
 var raw=""
 if journey:
  raw=journey.snapshot()
  has_strap=journey.earned(1)
  if raw=="":return
 elif OS.has_feature("web"):
  var win=JavaScriptBridge.get_interface("window")
  raw=win.readLeaf()
  has_strap=prev.parse(win.readMail())==OK and prev.get_value("mail","strap",false)==true
 else:has_strap=prev.load("user://lr-p01-r1.cfg")==OK and prev.get_value("mail","strap",false)==true
 if raw!="":
  if cfg.parse(raw)!=OK:return
 elif cfg.load(path)!=OK:return
 stage=clampi(int(cfg.get_value("leaf","step",0)),0,5)
 var pin=cfg.get_value("leaf","pin",Pond.STEM)
 if pin is Vector3 and pin.is_finite() and pin.distance_to(Pond.STEM)<.25:mark=pin
 grove.move_leaf(1. if stage>=4 else 0.)
 tiny=cfg.get_value("leaf","tiny",false)==true
 factor=SMALL if tiny else 1.
 var p=cfg.get_value("leaf","point",START)
 var id=cfg.get_value("leaf","host","soil")
 if not p is Vector3 or not p.is_finite() or p.length()>10.:p=START
 var rot=grove.blade.rotation.y if id=="leaf" else 0.
 hero.position=grove.world(p) if id=="leaf" else p
 hero.position.y=grove.floor_at(hero.position)
 if grove.host(hero.position)!=id or (not tiny and grove.under(hero.position)):
  hero.position=grove.world(Pond.OPEN)
 yaw=float(cfg.get_value("leaf","look",0.))+rot
 hero.rotation.y=float(cfg.get_value("leaf","face",0.))+rot
 mode=clampi(int(cfg.get_value("leaf","mode",0)),0,2)
 pitch=clampf(float(cfg.get_value("leaf","pitch",.51)),.12,1.1)

func _unhandled_input(ev):
 if ev is InputEventKey and ev.pressed and not ev.echo and not paused:
  if ev.keycode==KEY_C:
   change_size()
   return
  if ev.keycode==KEY_G:
   guide()
   return
  if ev.keycode==KEY_SPACE:
   interact()
   return
 if motion_kind!="" and not paused and not (ev is InputEventKey and ev.keycode==KEY_ESCAPE):return
 if ev is InputEventScreenDrag and ev.index==look_id and finger>=0 and not dual and stick.length()>.2:
  dual=true
  print("P02_DUAL")
 super._unhandled_input(ev)

func say(msg):
 toast=msg
 hint_time=2.75

func change_size():
 if paused or motion_kind!="":return
 if tiny and grove.under(hero.position):
  say("Vòm thấp. Hãy đi ra ngoài trước.")
  exit_needed=true
  print("P02_BLOCKED")
  return
 reset_input()
 save_game()
 motion_kind="size"
 clock=0.
 hint_time=0.

func goal():
 if exit_needed and grove.under(hero.position):return grove.world(Pond.OPEN)
 return grove.world([Pond.STEM,Pond.DROP,Pond.MAP,Pond.OPEN,mark,mark][stage])

func wrong_size():
 return tiny!=(stage in [1,2,4])

func close_enough():
 return grove.host(hero.position)=="leaf" and hero.position.distance_to(goal())<(.209 if stage==0 else (.102 if stage==3 else .068))

func guide():
 if not paused and motion_kind=="" and not walking and wrong_size() and stage!=3 and not exit_needed:
  change_size()
  return
 if paused or motion_kind!="":return
 walking=not walking
 hint_time=0.
 if walking:print("P02_GUIDE ",stage)

func interact():
 if walking:
  walking=false
  vel=Vector3.ZERO
  return
 if paused or motion_kind!="":return
 if exit_needed and grove.under(hero.position):
  guide()
  return
 if wrong_size() and (stage!=3 or not grove.under(hero.position)):
  change_size()
  return
 if not close_enough():
  guide()
  return
 if wrong_size():
  change_size()
  return
 reset_input()
 if stage==0:mark=grove.local(hero.position)
 if stage==3:
  save_game()
  anchor=grove.local(hero.position)
  heading=yaw
  facing=hero.rotation.y
  motion_kind="move"
  clock=0.
  print("P02_CROSS")
  return
 next()

func next():
 stage+=1
 hint_time=0.
 exit_needed=false
 save_game()
 print("P02_STEP ",stage)
 if stage==5:
  refresh(true)
  show_menu()

func transition(dt):
 clock+=dt
 if motion_kind=="size":
  var t=smoothstep(0.,1.36,clock)
  factor=pow(SMALL,1.-t if tiny else t)
  if t>=1.:
   tiny=not tiny
   motion_kind=""
   pitch=.28 if tiny else .55
   save_game()
   print("P02_SIZE ",tiny," ",grove.host(hero.position))
 else:
  var t=smoothstep(0.,4.65,clock)
  grove.move_leaf(t)
  hero.position=grove.world(anchor)
  hero.rotation.y=facing+Pond.TURN*t
  yaw=heading+Pond.TURN*t
  if t>=1.:
   motion_kind=""
   next()

func waypoint():
 var here=grove.local(hero.position)
 var there=grove.local(goal())
 # Pass the inner end of the tear, not the open water on its right.
 if here.x>.01 and here.z>-.27 and there.z<-.34:return grove.world(Pond.BEND)
 if here.x>.01 and here.z<-.32 and there.z>-.26:return grove.world(Vector3(-.09,0,-.49))
 return goal()

func advance(dt,motion):
 if paused:return
 elapsed+=dt
 hint_time=maxf(0.,hint_time-dt)
 if motion_kind!="":
  transition(dt)
  return
 if motion.length()>.12:walking=false
 var dir=Vector3(motion.x,0,motion.y).rotated(Vector3.UP,yaw)
 var speed=4.45 if tiny else 1.95
 if Input.is_key_pressed(KEY_SHIFT) or stick.length()>.78:speed*=1.48
 if walking:
  var d=waypoint()-hero.position
  d.y=0
  if d.length()<(.022 if not tiny else .009):
   walking=false
   vel=Vector3.ZERO
   print("P02_AT ",stage," ",grove.host(hero.position))
  else:
   dir=d.normalized()
   yaw=lerp_angle(yaw,atan2(-dir.x,-dir.z),1.-exp(-dt*4.3))
   speed=minf(d.length()*6.4/factor,5.85 if tiny else 2.35)
 vel=vel.lerp(dir*speed,1.-exp(-dt*15.))
 var p=hero.position+vel*factor*dt
 if not tiny and grove.under(p):
  if walking:
   var local=grove.local(hero.position)
   p=grove.world(local+Vector3(signf(local.x-Pond.MAP.x+.00001)*dt,0,0))
  else:p=hero.position
 if absf(p.x)>6.3 or p.z< -4.43 or p.z>5.8:
  if journey:
   journey.outside()
   return
  checkpoint()
  say("Đã về mốc bên trong vườn.")
  return
 p.y=grove.floor_at(p)
 hero.position=p
 hero.animate(dt,vel,true)
 if exit_needed and not grove.under(p):
  exit_needed=false
  if stage!=3:
   walking=false
   vel=Vector3.ZERO
   say("Đã ra khỏi vòm. Bạn có thể lớn lên.")
 if walking and stage==3 and close_enough() and not grove.under(p):
  walking=false
  vel=Vector3.ZERO
  print("P02_AT 3 leaf")
 if vel.length()>.1:saving+=dt
 if saving>2.:save_game()

func refresh(snap,dt=0.):
 var f=1. if snap else 1.-exp(-dt*10.)
 hero.scale=Vector3.ONE*factor
 orbit=lerp_angle(orbit,yaw,f)
 tilt=lerpf(tilt,pitch,f)
 var focus=hero.position+Vector3.UP*(.97*factor)
 view_range=lerpf(view_range,float([4.95 if not tiny else 5.75,7.42,6.55][mode]),f)
 var eye=Vector3(0,sin(tilt),cos(tilt)).rotated(Vector3.UP,orbit)
 camera.near=maxf(.001,factor*.039)
 camera.position=focus+eye*view_range*factor
 camera.look_at(focus,Vector3.UP)
 # Lift the petals visually if they intersect the camera boom.
 var obscures=false
 for i in range(1,9):
  var sample=focus.lerp(camera.position,i/8.)
  if grove.under(sample) and sample.y>.139 and sample.y<.245:obscures=true
 grove.roof.visible=not obscures
 grove.present(elapsed,hero,stage,mark,goal(),factor)
 var surface={"leaf":"LÁ","water":"NƯỚC","soil":"ĐẤT"}[grove.host(hero.position)]
 status.text="P02 r1   •   %s / %s   •   %d / 5"%[("TÍ HON" if tiny else "NGƯỜI"),surface,stage]
 title.text=NAMES[stage]
 hint.text=["Tìm vòng vàng gần cuống lá.","Thu nhỏ, tìm giọt sương vàng.","Vòng qua khe, tìm dưới cánh hoa.","Ra chỗ trống rồi lớn lên.","Thu nhỏ, tìm cờ ở cuống lá.","Đã ghép mảnh bản đồ đầu tiên."][stage]
 if stage==0 and has_strap:hint.text="Có dây của Mộc. Cắm cờ gần cuống."
 if stage==1 and tiny:hint.text="Đi dọc gân lá tới giọt sương."
 if stage==3 and not tiny:hint.text="Đẩy lá tới bờ hoa bên kia ao."
 if stage==4 and tiny:hint.text="Dấu đỏ vẫn nằm trên chiếc lá này."
 if surface=="NƯỚC":hint.text="Nước nông • Dẫn đường để lên lá."
 if walking:hint.text="Kéo cần để tự đi."
 if not has_strap and not walking and not close_enough() and not wrong_size() and stage==0:hint.text="Đi theo mũi tên hoặc chọn Dẫn đường."
 if exit_needed:hint.text="Cánh hoa quá thấp. Chọn Ra ngoài."
 if hint_time>0.:hint.text=toast
 if not valid:hint.text="Không lưu được trên thiết bị này."
 cam_btn.text=["Góc gần","Góc xa","Góc cao"][mode]
 resize_btn.text="Lớn lên" if tiny else "Thu nhỏ"
 compass.queue_redraw()
 action.text=VERBS[stage]
 if not close_enough():action.text="Dẫn đường"
 if wrong_size() and (stage!=3 or not grove.under(hero.position)):action.text=resize_btn.text
 if exit_needed or (stage==3 and grove.under(hero.position)):action.text="Ra ngoài"
 if walking:action.text="Dừng đi"
 if motion_kind!="":
  action.text="Qua ao…" if motion_kind=="move" else "Đổi cỡ…"
 for b in [resize_btn,action]:b.disabled=motion_kind!=""
 resize_btn.visible=not paused and motion_kind=="" and action.text!=resize_btn.text

func test_run():
 set_process(false)
 path="user://leaf-test-%d.cfg"%OS.get_process_id()
 dry=false
 for p in [START,Vector3(0,0,-1.4),grove.world(Pond.STEM)]:
  hero.position=p
  var id=grove.host(p)
  for j in 2:
   change_size()
   for i in 95:advance(1./60.,Vector2.ZERO)
   assert(grove.host(hero.position)==id and hero.position.distance_to(p)<.001)
 assert(grove.host(grove.world(Vector3(.7,0,-.32)))=="water")
 for early in [0,1,2,4]:
  stage=early
  tiny=true
  factor=SMALL
  hero.position=grove.world(Pond.MAP)
  change_size()
  interact()
  for j in 400:
   advance(1./60.,Vector2.ZERO)
   if not walking:break
  assert(not grove.under(hero.position) and not exit_needed)
 stage=0
 tiny=false
 factor=1.
 hero.position=START
 for step in 5:
  if step in [1,4]:change_size()
  for i in 90:advance(1./60.,Vector2.ZERO)
  if step==3:
   change_size()
   assert(tiny and exit_needed and motion_kind=="")
  guide()
  for i in 1500:
   advance(1./60.,Vector2.ZERO)
   if not walking:break
  assert(not walking and close_enough())
  if step==0:hero.position.x+=.094
  if step==3:
   change_size()
   for i in 95:advance(1./60.,Vector2.ZERO)
   assert(not tiny)
  var before=remember()
  var old=grove.world(mark)
  interact()
  for i in 305:advance(1./60.,Vector2.ZERO)
  assert(stage==step+1)
  if step==3:
   assert(old.distance_to(grove.world(mark))>3.)
   assert(absf(mark.x-.094)<.015)
   assert(before.point.distance_to(remember().point)<.001)
   assert(absf(before.look-remember().look)<.001)
  refresh(true)
  var after=remember()
  restore()
  assert(after.point.distance_to(remember().point)<.001)
  assert(absf(after.look-remember().look)<.001)
 assert(paused and stage==5)
 resume()
 restore()
 assert(stage==0 and not tiny and not paused)
 dry=true
 DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
 print("PASS P02 hosts, slit, clearance, transfer, yaw, restore and replay")
 get_tree().quit()
