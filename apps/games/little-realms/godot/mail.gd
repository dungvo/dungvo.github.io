extends "res://dew.gd"
const Hollow=preload("res://root_hollow.gd")
const GOALS=[Vector3(0,0,-4.55),Vector3(0,1.05,-8.17),Vector3(0,3.25,-11.77),Hollow.BAG,Hollow.PIER,Hollow.FRIEND]
const RESTS=[Vector3(0,0,3),Vector3(0,1.05,-6.7),Vector3(0,3.25,-10.25),Vector3(0,5.45,-13.65)]
const TASK=["Nhảy lên rễ thấp","Bám rễ thứ hai","Leo lên cửa sổ","Lấy túi thư đỏ","Xuống bến lá","Dây đeo của Mộc"]
const VERB=["Nhảy","Bám rễ","Leo lên","Lấy túi","Đi lá","Trả thư"]
const WAIT=Vector3(4.35,5.4,-14.2)
var mode=0
var dual_seen=false
var guide_btn=Button.new()
var rise=0.
var grounded=true
var move_kind=""
var from=Vector3.ZERO
var dest=Vector3.ZERO
var progress=0.
var landed=false
var boat=WAIT
var camera_arm=6.
var history=false
var bonus=false
var glow=Node3D.new()

func _ready():
 grove.free()
 grove=Hollow.new()
 path="user://lr-p01-r1.cfg"
 hero.position=RESTS[0]
 pitch=.14
 hero.add_child(glow)
 grove.rod(Vector3(-.31,1.49,.28),Vector3(.33,.91,.28),.083,"ffcd4f",glow)
 super._ready()
 for child in get_children():
  if child is WorldEnvironment:
   child.environment.fog_density=.009
   child.environment.fog_light_color=Color("79a894")
   child.environment.background_color=Color("ffe1a0")
  if child is DirectionalLight3D:
   child.light_energy=.64
   child.rotation_degrees=Vector3(-52,58,0)
 if OS.has_feature("web") and not dry:
  await RenderingServer.frame_post_draw
  if hero.body and grove.parcel.is_inside_tree():print("P01_RENDERED ",stage," ",landed)

func interface_ui():
 super.interface_ui()
 action.pressed.disconnect(guide)
 action.pressed.connect(interact)
 action.custom_minimum_size=Vector2(194,84)
 button(hud,guide_btn,"Dẫn đường",guide)
 guide_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
 guide_btn.grow_horizontal=Control.GROW_DIRECTION_BEGIN
 guide_btn.grow_vertical=Control.GROW_DIRECTION_BEGIN
 guide_btn.position-=Vector2(51,148)
 guide_btn.custom_minimum_size=Vector2(194,72)
 cam_btn.text="Góc gần"
 cam_btn.custom_minimum_size.x=161
 rest.custom_minimum_size.x=116

func show_menu():
 super.show_menu()
 guide_btn.hide()
 letter.text="NGƯỜI ĐƯA THƯ MẮC KẸT   /   P01\n\nKéo trái để đi, đẩy hết để chạy. Vuốt phải để nhìn.\nWASD + Shift chạy  •  V đổi góc  •  Space hành động\nDẫn đường (G) đi tới vòng sáng. Tự nhảy và leo.\nNếu trượt chân, chọn Về mốc gần nhất." if stage<5 else "MỘC  •  NGƯỜI ĐƯA THƯ\n\n“Lá thư này gửi về làng bên kia suối.\nCảm ơn bạn đã trèo lên lấy giúp mình!\nCầm dây đeo này nhé, đi xa sẽ cần đấy.”\n\nĐã nhận  •  Dây đeo của Mộc"

func resume():
 if stage==5:
  stage=0
  landed=false
  bonus=false
  mode=0
  place()
  save_game()
 paused=false
 modal.hide()
 for b in [guide_btn,action,cam_btn,rest]:b.show()
 refresh(true)

func place():
 reset_input()
 hero.position=Hollow.LAND if landed else RESTS[mini(stage,3)]
 boat=Hollow.LAND if landed else WAIT
 rise=0.
 grounded=true
 move_kind=""
 yaw=2.72 if landed else (-1.35 if stage==4 else 0.)
 pitch=.31 if landed or stage>=3 else .14
 hero.rotation.y=yaw
 hint_time=0.

func checkpoint():
 if stage>=5:return
 place()
 resume()
 save_game()
 print("P01_RESCUE ",stage)

func zoom():
 mode=(mode+1)%3
 pitch=[.14,.24,.71][mode]
 print("P01_VIEW ",mode)

func save_game():
 if dry:return
 var cfg=ConfigFile.new()
 cfg.set_value("mail","step",stage)
 cfg.set_value("mail","landed",landed)
 cfg.set_value("mail","strap",bonus)
 cfg.set_value("mail","view",mode)
 if journey:
  valid=journey.record(cfg)
  return
 valid=cfg.save(path)==OK
 if OS.has_feature("web"):valid=JavaScriptBridge.get_interface("window").saveMail(cfg.encode_to_text())

func restore():
 var cfg=ConfigFile.new()
 var prior=ConfigFile.new()
 var stored=""
 if journey:
  stored=journey.snapshot()
  history=journey.earned(0)
  if stored=="":return
 elif OS.has_feature("web"):
  var host=JavaScriptBridge.get_interface("window")
  stored=host.readMail()
  history=prior.parse(host.readDew())==OK and prior.get_value("trip","step",0)==5
 else:
  history=prior.load("user://lr-p00-r1.cfg")==OK and prior.get_value("trip","step",0)==5
 if stored!="":
  if cfg.parse(stored)!=OK:return
 elif cfg.load(path)!=OK:return
 stage=clampi(int(cfg.get_value("mail","step",0)),0,5)
 landed=stage==5 or (stage==4 and cfg.get_value("mail","landed",false)==true)
 bonus=stage==5
 mode=clampi(int(cfg.get_value("mail","view",0)),0,2)
 place()
 if stage==5:hero.position=Hollow.FRIEND+Vector3.RIGHT
 if mode==2:pitch=.71

func _unhandled_input(ev):
 if ev is InputEventKey and ev.pressed and not ev.echo and not paused:
  if ev.keycode==KEY_SPACE:
   interact()
   return
  if ev.keycode==KEY_G:
   guide()
   return
 if ev is InputEventScreenDrag and ev.index==look_id and finger>=0 and not dual_seen:
  if not stick.is_zero_approx():
   dual_seen=true
   print("P01_DUAL")
 super._unhandled_input(ev)

func goal():
 return Hollow.FRIEND if landed else GOALS[stage]

func near_goal():
 return grounded and hero.position.distance_to(goal())<(1.48 if landed else 1.04)

func guide():
 if paused or move_kind!="" or not grounded:return
 walking=not walking
 hint_time=0.
 if walking:print("P01_GUIDE ",stage)

func route(kind,end):
 move_kind=kind
 progress=0.
 from=hero.position
 dest=end
 vel=Vector3.ZERO
 grounded=false
 walking=false
 print("P01_ACTION ",kind)

func interact():
 if paused or move_kind!="" or not grounded:return
 walking=false
 if near_goal():
  if stage<3:
   route("jump" if stage==0 else "climb",RESTS[stage+1])
  elif stage==3:
   earn(4)
   yaw=-1.35
   pitch=.36
  elif landed:
   earn(5)
  else:route("ride",Hollow.LAND)
 else:
  rise=6.95
  grounded=false

func earn(n):
 stage=n
 bonus=stage==5
 vel=Vector3.ZERO
 walking=false
 save_game()
 print("P01_STEP ",stage)
 if bonus:
  refresh(true)
  show_menu()

func animate_route(dt):
 progress=minf(1.,progress+dt/float({"jump":.69,"climb":1.18,"ride":4.6}[move_kind]))
 var u=progress
 var t=smoothstep(0.,1.,u)
 var p=from.lerp(dest,t)
 if move_kind=="ride":
  var start=WAIT+Vector3.UP*.1
  if u<.18:
   p=from.lerp(start,smoothstep(0.,.18,u))
   p.y+=.64*sin(PI*u/.18)
  else:
   var a=smoothstep(.18,1.,u)
   p=start.lerp(dest,a)+Vector3(2.2*sin(PI*a),.52*sin(PI*a),0)
   boat=p-Vector3.UP*.1
  yaw=lerp_angle(yaw,2.72,1.-exp(-dt*2.8))
  hero.animate(dt,Vector3(0,0,.21),u>.18)
 else:
  hero.rotation.y=lerp_angle(hero.rotation.y,0.,1.-exp(-dt*11.))
  if move_kind=="jump":p.y+=1.54*sin(PI*u)
  else:
   p=from.lerp(dest,smoothstep(.62,1.,u))
   p.y=lerpf(from.y,dest.y,smoothstep(0.,.74,u))+.15*sin(PI*u)
   p.z-=.32*sin(PI*u)
  hero.animate(dt,Vector3.ZERO,false)
  if move_kind=="climb":
   for s in hero.parts:
    var limb=hero.parts[s]
    limb[3].rotation=Vector3(2.36+s*.4*sin(u*TAU*1.6),0,.23*s)
    limb[0].rotation.x=.74+s*.46*sin(u*TAU*1.6)
    limb[1].rotation.x=-1.1
 hero.position=p
 if u>=1.:
  hero.position=dest
  grounded=true
  rise=0.
  move_kind=""
  if stage<3:
   earn(stage+1)
   pitch=.37 if stage==3 else .16
  else:
   landed=true
   save_game()
   print("P01_LANDED")

func surface(p):
 for i in range(3,-1,-1):
  var b=Hollow.BLOCKS[i]
  if p.x>=b.position.x and p.x<=b.end.x and p.z>=b.position.z and p.z<=b.end.z:return b.end.y
 return 0.

func advance(dt,motion):
 if paused:return
 elapsed+=dt
 hint_time=maxf(0.,hint_time-dt)
 if move_kind!="":
  animate_route(dt)
  return
 if motion.length()>.11:walking=false
 var dir=Vector3(motion.x,0,motion.y).rotated(Vector3.UP,yaw)
 var speed=5.94 if Input.is_key_pressed(KEY_SHIFT) or stick.length()>.78 else 3.14
 if walking:
  var waypoint=goal()
  if stage==0 and hero.position.z< -5. and absf(hero.position.x)>2.55:
   waypoint=Vector3(signf(hero.position.x)*3.2,0,-4.6)
  var to=waypoint-hero.position
  to.y=0
  if to.length()<.19:
   walking=false
   vel=Vector3.ZERO
   print("P01_AT ",stage)
  else:
   dir=to.normalized()
   speed=minf(5.1,to.length()*6.)
   yaw=lerp_angle(yaw,atan2(-dir.x,-dir.z),1.-exp(-dt*5.))
 vel=vel.lerp(dir*speed,1.-exp(-dt*14.))
 var p=hero.position
 for axis in [0,2]:
  var q=p
  q[axis]+=vel[axis]*dt
  var check=q
  check[axis]+=signf(vel[axis])*.22
  if maxf(surface(check),surface(q))<=p.y+.001:p=q
 var floor_y=surface(p)
 rise-=18.*dt
 p.y+=rise*dt
 grounded=p.y<=floor_y and rise<=0.
 if grounded:
  p.y=floor_y
  rise=0.
 if journey and (absf(p.x)>11.65 or p.z>9.55 or p.z< -17.55):
  journey.outside()
  return
 hero.position=p
 hero.animate(dt,vel,grounded)
 if grounded and stage==0 and floor_y>1.:earn(1)
 if absf(p.x)>11.65 or p.z>9.55 or p.z< -17.55 or (not landed and stage>0 and p.y<RESTS[mini(stage,3)].y-.68):
  checkpoint()
  hint_time=2.1

func clearance(focus,back,limit):
 for b in Hollow.BLOCKS:
  var hit=b.grow(.17).intersects_segment(focus,focus+back*limit)
  if hit!=null:limit=minf(limit,focus.distance_to(hit))
 return limit

func refresh(snap,dt=0.):
 var f=1. if snap else 1.-exp(-dt*10.)
 orbit=lerp_angle(orbit,yaw,f)
 tilt=lerpf(tilt,pitch,f)
 var focus=hero.position+Vector3.UP*1.44
 var back=Vector3(0,sin(tilt),cos(tilt)).rotated(Vector3.UP,orbit)
 var limit=float([6.25,10.6,8.4][mode])
 var available=clearance(focus,back,limit)
 # Bend the boom sideways near bark. Keep the player in frame at all times.
 if available<2.95:
  for i in range(1,13):
   for sign_dir in [-1,1]:
    var alternative=Vector3(0,.54,.842).rotated(Vector3.UP,orbit+sign_dir*i*PI/12.)
    var room=clearance(focus,alternative,limit)
    if room>available:
     back=alternative
     available=room
    if available>=3.35:break
   if available>=3.35:break
 camera_arm=minf(available,lerpf(camera_arm,available,f))
 camera.position=focus+back*maxf(.1,camera_arm)
 camera.look_at(focus,Vector3.UP)
 var mark=goal()
 grove.present(elapsed,hero,stage,mark,surface(hero.position),boat)
 glow.visible=bonus
 cam_btn.text=["Góc gần","Góc xa","Góc cao"][mode]
 status.text="P01  r1   /   GỐC CÂY     •     %d / 5"%stage
 title.text="Trả thư cho Mộc" if landed and not bonus else TASK[stage]
 hint.text="Đi tới vòng vàng hoặc chọn Dẫn đường."
 if stage==0:hint.text="Đẩy hết cần để chạy tới vòng vàng."
 if stage==0 and history:hint.text="Đèn đã sáng! Giúp Mộc lấy lại túi thư."
 if near_goal():hint.text="Chạm "+VERB[5 if landed else stage]+" hoặc nhấn Space."
 if walking:hint.text="Kéo cần để tự đi."
 if move_kind=="ride":hint.text="Theo gió xuống bến cờ đỏ."
 if hint_time>0.:hint.text="Đã về mốc an toàn. Thử lại nhé!"
 if bonus:hint.text="Đã trả thư • Hẹn gặp bên kia suối!"
 if not valid:hint.text="Máy chưa cho phép lưu tiến độ."
 action.text=VERB[5 if landed else stage] if near_goal() else "Nhảy"
 guide_btn.text="Dừng đi" if walking else "Dẫn đường"
 action.disabled=move_kind!="" or not grounded
 guide_btn.disabled=action.disabled or (near_goal() and not walking)
 if move_kind!="":action.text="Đang đi lá" if move_kind=="ride" else "Đang lên"

func test_run():
 set_process(false)
 path="user://p01-test-%d.cfg"%OS.get_process_id()
 dry=false
 await get_tree().process_frame
 var test_dt=1./60.
 interact()
 for j in 60:advance(test_dt,Vector2.ZERO)
 assert(grounded and stage==0)
 for step in 6:
  guide()
  for j in 360:
   advance(test_dt,Vector2.ZERO)
   if not walking:break
  assert(near_goal())
  interact()
  for j in 380:
   advance(test_dt,Vector2.ZERO)
   if move_kind=="":break
  refresh(true)
  if step==1:
   for j in 90:
    advance(test_dt,Vector2.RIGHT)
    if hint_time>0.:break
   assert(hint_time>0. and hero.position==RESTS[2])
  if step==3 or step==4:
   stage=0
   restore()
   assert(stage==4 and landed==(step==4))
   for i in 32:
    yaw=i*PI/16.
    refresh(true)
    assert(camera.position.y>surface(camera.position))
 assert(paused and bonus and stage==5 and "5 / 5" in status.text)
 for block in Hollow.BLOCKS:
  hero.position=Vector3(0,0,block.end.z+.23)
  hero.position.y=surface(hero.position)
  yaw=PI
  refresh(true)
  assert(camera_arm>=2.95)
 restore()
 assert(bonus)
 resume()
 restore()
 assert(stage==0 and not landed and not bonus)
 dry=true
 DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
 print("PASS P01 free jump, roots, fall, reload, camera, leaf, strap and replay")
 get_tree().quit()
