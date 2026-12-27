extends "res://dew.gd"
const Gap=preload("res://garden_land.gd")
const Map=preload("res://basin.gd")
var atlas=preload("res://atlas_panel.gd").new()
var size_button=Button.new()
var map_button=Button.new()
var pin=-1
var route=[]
var gem=false
var opened=false
const Haven=preload("res://havens.gd")
var tasks=[0,0,0]
var seeds=0
var lit=false
var branch=""
var work=0
var frame_dt=0.
var last_zone=""
var after_move=false
var built=false
var big=false
var taken=false
var braid=false
var worn=false
var learned=false
var stored=false
var factor=1.
var anim=""
var timer=0.
var backwards=false
var arrived=false
var mode=0
var backpack=Button.new()
var depot=Button.new()
var remove=Button.new()
var pouch=false
var note=""
var save_time=0.

func _ready():
 grove.free()
 grove=Gap.new()
 hero.position=Gap.START
 pitch=.32
 var village=ConfigFile.new()
 var prior=journey.logbook.get_value("pages","5","")
 if prior!="" and village.parse(prior)==OK:lit=village.get_value("village","lit",false)
 super._ready()
 camera.far=630.
 for child in get_children():
  if child is WorldEnvironment:
   child.environment.fog_light_color=Color("aedcd1")
   child.environment.background_color=Color("ffe59a")
  if child is DirectionalLight3D:
   child.light_energy=.61
   child.rotation_degrees=Vector3(-51,41,0)
   child.directional_shadow_max_distance=85.
 refresh(true)

func interface_ui():
 super.interface_ui()
 cam_btn.custom_minimum_size.x=156
 rest.custom_minimum_size.x=116
 action.custom_minimum_size=Vector2(253,86)
 button(hud,backpack,"Ba lô",bag)
 backpack.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
 backpack.grow_horizontal=Control.GROW_DIRECTION_BEGIN
 backpack.grow_vertical=Control.GROW_DIRECTION_BEGIN
 backpack.position-=Vector2(51,147)
 button(hud,size_button,"Lớn lên",resize_here)
 button(hud,map_button,"Bản đồ",toggle_map)
 for b in [size_button,map_button]:
  b.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
  b.grow_horizontal=Control.GROW_DIRECTION_BEGIN
  b.grow_vertical=Control.GROW_DIRECTION_BEGIN
  b.custom_minimum_size=Vector2(185,81)
 size_button.position-=Vector2(320,46)
 map_button.position-=Vector2(320,147)
 hud.add_child(atlas)
 atlas.build(self)
 backpack.custom_minimum_size=Vector2(196,77)
 button(menu.get_parent(),depot,"Gửi cánh hoa",store_petal)
 button(menu.get_parent(),remove,"Tháo chỉ",unmake)
 depot.hide()
 remove.hide()

func say(s):
 note=s
 hint_time=2.1

func where():
 return Map.flat(hero.position)

func nearby(id):
 return where().distance_to(Map.PINS[id])<=(6.7 if big else 2.35)

func local_target():
 for id in [8,9,0,1,2,3,5,6,7,13]:
  if nearby(id):return id
 return -1

func active_district():
 var i=Map.district(where())
 return i if i>=0 and (seeds & (1<<i))==0 and pin<0 else -1

func help_resident(i):
 if big:
  resize_here()
  return
 if not close_to_mark():
  walk_to_goal()
  return
 if tasks[i]>=3:
  collect(i)
  return
 if i==2 and tasks[i]==2 and Haven.wind(elapsed)<.38:
  say("Chờ gió thổi ngang lá cờ đỏ.")
  print("GARDEN_WAIT_WIND")
  return
 tasks[i]+=1
 print("GARDEN_TASK ",i," ",tasks[i])
 if tasks[i]==3:say("Về vòng sáng nhận hạt gió!")
 save_game()

func collect(i):
 if (seeds & (1<<i))!=0:return
 seeds|=1<<i
 say("Đủ hạt gió! Chạy nhanh hơn." if seeds==7 else Haven.FINISH[i])
 print("GARDEN_GIFT ",i," ",seeds)
 save_game()

func target_valid():
 return pin!=-1 or not Map.inside(where())

func goal():
 if pin!=-1:return Map.grounded(Map.PINS[pin],big,opened)
 var i=active_district()
 if i>=0:return Map.xyz(Haven.spot(i,tasks[i]) if tasks[i]<3 else Map.LOOT[i])
 if big and stage==0 and not arrived:return Gap.MEET
 if arrived:return Gap.B if backwards else Gap.MEET
 return Gap.PORCH if stage==2 else Gap.A

func close_to_mark():
 return where().distance_to(Map.flat(goal()))<(6.5 if big else 1.32)

func waypoint():
 if route.is_empty():return goal()
 return Map.grounded(route[0],big,opened)

func toggle_map():
 if atlas.visible:
  atlas.hide()
  paused=false
  reset_input()
  return
 if anim!="" or paused:return
 reset_input()
 paused=true
 save_game()
 atlas.display()
 print("GARDEN_MAP ",Map.zone(where()))

func set_pin(id):
 pin=id
 reset_input()
 if big and id in [8,9]:
  say("Hốc thấp. Thu nhỏ để vào cống.")
  pin=7 if where().y> -23 else 13
 if id==10 and not opened:say("Tìm ngọc và bật guồng để gọi sen.")
 print("GARDEN_SELECT ",pin)
 walk_to_goal()

func walk_to_goal():
 route=Map.route(where(),Map.flat(goal()),big,opened)
 walking=not route.is_empty()
 if not walking:say("Chọn lối ra cống hoặc đổi cỡ.")
 elif pin<0:print("P04_WALK ",stage)

func resize_here():
 if paused or anim!="":return
 var p=where()
 if not Map.allows(p,not big,opened):
  say("Nước sâu với tí hon. Lên bờ trước." if big else "Mái thấp. Ra khỏi hốc để lớn lên.")
  print("GARDEN_DENIED ",Map.zone(p))
  return
 start("shrink" if big else "grow")

func at_site(i,grow=false):
 reset_input()
 work=work if stage==5 else stage
 stage=work
 backwards=false
 pin=-1
 var q=Map.SITES[i]
 hero.position=Map.grounded(q,grow)
 big=grow
 factor=36. if big else 1.
 arrived=q.y<=-43.
 yaw=0.
 hero.rotation.y=yaw
 resume()
 refresh(true)
 save_game()
 print("GARDEN_RETURN ",i," ",big)

func continue_here():
 stage=work
 backwards=false
 resume()
 save_game()

func take_gem():
 if not gem:
  gem=true
  save_game()
  say("Đã lấy ngọc! Đến guồng nước.")
  print("GARDEN_GEM")
 pin=9 if not opened else 13

func power():
 if not gem:
  pin=8
  say("Ổ trục thiếu viên ngọc trong xóm.")
  return
 pin=13
 if opened:return
 opened=true
 save_game()
 say("Sen đã nối hai bờ phía tây!")
 print("GARDEN_WHEEL")

func local_action(k):
 if k in [0,1,2,3,5,6]:
  journey.visit(k)
 elif k in [8,9]:
  if opened:set_pin(13)
  elif k==8 and gem:set_pin(9)
  elif k==8:take_gem()
  else:power()
 elif k in [7,13]:
  if big:resize_here()
  else:set_pin(8 if not gem else (9 if not opened else (13 if k==7 else 7)))


func save_game():
 if dry or anim!="":return
 var cfg=ConfigFile.new()
 var values={"step":stage,"arrived":arrived,"back":backwards,"p":hero.position,"yaw":yaw,"pitch":pitch,"view":mode,"large":big,"taken":taken,"span":built,"knot":braid,"worn":worn,"skill":learned,"depot":stored,"pearl":gem,"wheel":opened,"dew":seeds,"way":branch,"work":work,"pin":pin}
 for k in values:cfg.set_value("thread",k,values[k])
 cfg.set_value("thread","mushrooms",tasks[0])
 cfg.set_value("thread","honey",tasks[1])
 cfg.set_value("thread","kite",tasks[2])
 valid=journey.record(cfg)
 save_time=elapsed

func restore():
 var cfg=ConfigFile.new()
 var raw=journey.snapshot()
 if raw=="" or cfg.parse(raw)!=OK:return
 stage=clampi(int(cfg.get_value("thread","step",0)),0,5)
 arrived=cfg.get_value("thread","arrived",false)
 backwards=cfg.get_value("thread","back",false)
 big=cfg.get_value("thread","large",false)
 factor=36. if big else 1.
 taken=cfg.get_value("thread","taken",false)
 built=cfg.get_value("thread","span",false)
 learned=cfg.get_value("thread","skill",false)
 braid=cfg.get_value("thread","knot",false)
 worn=cfg.get_value("thread","worn",false) and braid
 stored=cfg.get_value("thread","depot",false)
 mode=clampi(int(cfg.get_value("thread","view",0)),0,2)
 pitch=clampf(cfg.get_value("thread","pitch",.28),.12,.88)
 yaw=float(cfg.get_value("thread","yaw",0.))
 gem=cfg.get_value("thread","pearl",false)==true
 opened=gem and cfg.get_value("thread","wheel",false)==true
 seeds=int(cfg.get_value("thread","dew",0))&7
 for i in 3:
  tasks[i]=clampi(int(cfg.get_value("thread",["mushrooms","honey","kite"][i],0)),0,3)
  if seeds & (1<<i):tasks[i]=3
 branch=cfg.get_value("thread","way","")
 work=clampi(int(cfg.get_value("thread","work",4 if built else 0)),0,4)
 pin=clampi(int(cfg.get_value("thread","pin",-1)),-1,Map.PINS.size()-1)
 var at=cfg.get_value("thread","p",Gap.START)
 if at is Vector3 and at.is_finite() and Map.allows(Map.flat(at),big,opened):
  hero.position=Map.grounded(Map.flat(at),big,opened)
 else:hero.position=Gap.MEET if arrived else Gap.START
 hero.rotation.y=yaw
 print("P04_RESTORE ",stage," ",worn," ",learned," ",built," ",stored)

func zoom():
 mode=(mode+1)%3
 pitch=[.28,.44,.82][mode]

func show_menu():
 super.show_menu()
 backpack.hide()
 size_button.hide()
 map_button.hide()
 menu.get_parent().get_node("Rescue").visible=not pouch and stage<5 and anim==""
 depot.visible=pouch and hero.position.distance_to(Gap.PORCH)<10.
 remove.visible=pouch and not arrived and built and stage==4 and where().length()<2. and anim==""
 if pouch:
  inventory()
 elif stage==5:
  var story={"stream":"Lội qua bãi cạn","pipe":"Theo dòng nước qua cống","lotus":"Băng qua cầu sen","line":"Trượt theo dây"}
  letter.text="HẠ  •  BẾN THANH DIỆP\n\n“Bạn qua được rồi! Đèn sen ở phía sau\nnhững mái nhà. Tối nay gặp ở đó nhé!”\n\n"+story.get(branch,"Đã đến bến")+("  •  Cầu chỉ còn nguyên" if built else "")
 else:
  letter.text="VƯỜN SAU MƯA    /    P04 r2\n\nKéo cần để đi, vuốt phải để nhìn.\nC đổi cỡ ở bãi trống. M mở bản đồ.\nLớn lên để lội hoặc rẽ phải xuống cống.\nTự chọn xây cầu ở hai cuống lá.\nĐi theo chấm vàng hoặc dùng Space."

func inventory():
 var carrying=taken and not built
 var items="Kim móc"+("  •  Cánh hoa" if not stored else "")+("  •  Cuộn chỉ" if carrying else "")
 var how="Dây đeo của Mộc" if journey.earned(1) else "Sợi dự phòng"
 var gear="Đang đeo đai" if worn else ("Đai đã bện" if braid else how)
 var skill="Đã học" if learned else "Chưa học"
 letter.text="BA LÔ    •    %d / 2     |     Hạt nắng  %d/3\n\n%s\nKho hiên   •   %s\nTrang bị   •   %s\nBện đai   •   %s"%[1+int(not stored)+int(carrying),journey.sun(),items,"Cánh hoa" if stored else "Trống",gear,skill]
 letter.text+="\n"+("Guồng đã chạy • Lối sen mở" if opened else "Ngọc nước • Chưa lắp" if gem else "Ngọc nước • Dưới cống")
 if remove.visible:letter.text+="\nTháo cầu trả chỉ về túi và giữ kỹ năng."
 depot.text="Lấy lại cánh hoa" if stored else "Gửi cánh hoa vào kho"
 depot.disabled=stored and carrying
 if depot.disabled:depot.text="Túi đầy • Chờ dùng chỉ"

func bag():
 if anim!="" or stage==5:return
 if paused:
  if pouch:resume()
  return
 pouch=true
 show_menu()
 print("P04_BAG ",stored," ",learned)

func store_petal():
 if not depot.visible or depot.disabled:return
 stored=not stored
 save_game()
 inventory()
 print("P04_STORAGE ",stored)

func unmake():
 if not remove.visible or not built:return
 stored=true
 built=false
 worn=false
 big=true
 factor=36.
 stage=3
 hero.position=Gap.A
 resume()
 say("Đã thu chỉ. Vẫn biết bện đai.")
 save_game()
 print("P04_UNDO ",learned," ",built)

func resume():
 pouch=false
 depot.hide()
 remove.hide()
 paused=false
 modal.hide()
 for b in [action,cam_btn,rest,backpack,map_button,size_button]:b.show()
 if stage==5:
  backwards=built and worn
  pin=-1
  yaw=PI
  step(work)
 refresh(true)

func checkpoint():
 if anim!="" or stage==5:return
 reset_input()
 pin=-1
 hero.position=Gap.START if stage==0 else (Gap.PORCH if stage==3 else Gap.A)
 if arrived:hero.position=Gap.MEET if backwards else Gap.B
 yaw=PI if stage==2 or backwards else 0.
 save_game()
 resume()

func _unhandled_input(ev):
 if ev is InputEventKey and ev.pressed and not ev.echo:
  if ev.keycode==KEY_M or (atlas.visible and ev.keycode in [KEY_ESCAPE,KEY_ENTER]):
   toggle_map()
   return
  if ev.keycode==KEY_C:
   resize_here()
   return
 if atlas.visible:return
 if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode==KEY_B:
  bag()
  return
 if anim!="" and not paused and not (ev is InputEventKey and ev.keycode==KEY_ESCAPE):return
 super._unhandled_input(ev)

func step(n):
 if n==5:work=stage
 stage=n
 hint_time=0.
 reset_input()
 save_game()
 print("P04_STEP ",n)
 if stage==5:
  refresh(true)
  show_menu()

func start(kind):
 reset_input()
 save_game()
 anim=kind
 timer=0.
 hint_time=0.
 print("P04_ACTION ",kind," ",backwards)

func guide():
 if paused or anim!="":return
 if walking:
  reset_input()
  pin=-1
  return
 hint_time=0.
 var region=active_district()
 if region>=0:
  help_resident(region)
  return
 var k=local_target()
 if k!=-1 and (pin==-1 or pin==k):
  local_action(k)
  return
 if Map.inside(where()) and pin==-1:
  set_pin(8 if not gem else (9 if not opened else 13))
  return
 if pin!=-1 and close_to_mark():
  pin=-1
 if pin!=-1:
  walk_to_goal()
  return
 if arrived and not backwards:
  if close_to_mark():
   if big:resize_here()
   else:step(5)
  else:walk_to_goal()
  return
 if not close_to_mark():
  walk_to_goal()
  return
 if backwards:
  if big:resize_here()
  else:start("slide")
  return
 if stage==0:
  if big:
   set_pin(11)
   return
  step(1)
 elif stage==1:
  if big:step(2)
  else:resize_here()
 elif stage==2:
  if not big:
   resize_here()
   return
  if not stored:
   bag()
   return
  taken=true
  yaw=0.
  step(3)
 elif stage==3:
  if not big:
   resize_here()
   return
  hero.position=Gap.A
  built=true
  step(4)
 elif stage==4:
  if big:resize_here()
  elif not braid:start("weave")
  elif not worn:
   worn=true
   save_game()
   print("P04_WORN")
  elif built:
   backwards=false
   start("slide")

func transition(dt):
 timer+=dt
 var seconds={"grow":2.,"shrink":2.,"weave":1.65,"slide":7.6}[anim]
 var x=minf(1.,timer/seconds)
 var t=smoothstep(0.,1.,x)
 if anim=="slide":
  var u=(1.-t) if backwards else t
  var lift=smoothstep(0.,.09,x)*(1.-smoothstep(.91,1.,x))
  var at=Gap.point(u)
  at.y=(at.y-2.62)*lift
  hero.position=at
  hero.animate(dt,Vector3.ZERO,false)
  hero.rotation.y=PI if backwards else 0.
  for side in [-1,1]:hero.parts[side][3].rotation=Vector3(2.65,0,side*.13)
  yaw=lerp_angle(yaw,PI if backwards else 0.,1.-exp(-dt*3.))
 elif anim=="weave":
  hero.animate(dt,Vector3.ZERO,true)
  for side in [-1,1]:hero.parts[side][3].rotation.x=1.24+.37*sin(17.*timer+side)
 else:
  factor=pow(36.,t if anim=="grow" else 1.-t)
  # Keep the traveller facing the way they were walking, even after strafing.
 if x<1.:return
 var kind=anim
 anim=""
 if kind=="slide":
  hero.animate(.01,Vector3.ZERO,true)
  hero.position=Gap.A if backwards else Gap.B
  if backwards:yaw=0.
  arrived=not backwards
  if arrived:branch="line"
  backwards=false
  step(4)
  print("P04_SHORE ",arrived)
 elif kind=="weave":
  learned=true
  braid=true
  save_game()
  print("P04_SKILL ",journey.earned(1))
 else:
  big=kind=="grow"
  factor=36. if big else 1.
  if stage==1 and big and not arrived:step(2)
  save_game()
  print("P04_BIG ",big)

func move_to(q):
 var old=where()
 if not Map.allows(q,big,opened):return false
 hero.position=Map.grounded(q,big,opened)
 if q.y<=-43. and not Map.inside(q):
  if not arrived:
   arrived=true
   backwards=false
   branch="stream" if big else ("lotus" if Map.lily(old) else "pipe")
   print("GARDEN_CROSS ",branch)
   save_game()
 elif q.y>=-3. and not Map.inside(q):
  if arrived:
   arrived=false
   backwards=false
   save_game()
 return true

func advance(dt,motion):
 if paused:return
 elapsed+=dt
 if anim!="":
  transition(dt)
  return
 hint_time=maxf(0.,hint_time-dt)
 if motion.length()>.1:
  pin=-1
  walking=false
 var direction=motion.rotated(-yaw)
 var speed=10.4 if Input.is_key_pressed(KEY_SHIFT) or stick.length()>.76 else 6.9
 if seeds==7:speed*=1.35
 if big:speed=32.
 if walking:
  var delta=route[0]-where()
  direction=delta.normalized()
  speed=31. if big else 10.7
  var facing=atan2(-direction.x,-direction.y)
  var landmark=pin in [7,8,9,5,13,14,15,16] or (pin==-1 and active_district()>=0)
  # Turn on approach, before the player can start a size change at the landmark.
  if route.size()==1 and landmark:
   var near=1.-smoothstep(.34,1.23,delta.length()/speed)
   facing=lerp_angle(facing,PI if pin==13 else 0.,near)
  yaw=lerp_angle(yaw,facing,1.-exp(-dt*6.))
  var dest=where().move_toward(route[0],speed*dt)
  vel=Map.xyz(direction*speed)
  if not move_to(dest):
   reset_input()
   say("Lối hẹp. Mở bản đồ để đi tiếp.")
  elif dest.distance_to(route[0])<.01:
   route.pop_front()
   if route.is_empty():
    reset_input()
    var at=pin
    pin=-1
    if landmark:
     yaw=PI if at==13 else 0.
     hero.rotation.y=yaw
    if at==9:pitch=.26
    save_game()
    print("P04_AT ",stage)
    print("GARDEN_AT ",at)
 else:
  vel=vel.lerp(Map.xyz(direction*speed),1.-exp(-dt*14.))
  if vel.length()>.04:
   for axis in [0,2]:
    var p=hero.position
    p[axis]+=vel[axis]*dt
    if not move_to(Map.flat(p)):
     vel[axis]=0.
     if Map.WALL.grow(5.).has_point(Map.flat(p)):say("Chỉ tí hon lọt qua hốc có hai đèn.")
     elif Map.stream(Map.flat(p)):say("Lớn lên để lội, hoặc đi theo cống.")
     else:say("Hàng rào vườn • Đi dọc theo bờ.")
 var here=where()
 var label=Map.zone(here)
 if label!=last_zone:
  last_zone=label
  print("GARDEN_ZONE ",label," ",big)
  save_game()
 if not big:
  for i in Map.LOOT.size():
   if tasks[i]==3 and here.distance_to(Map.LOOT[i])<1.97:collect(i)
 if vel.length()>.07:
  after_move=true
  if elapsed-save_time>.85:save_game()
 elif after_move:
  after_move=false
  save_game()
 hero.animate(dt,vel/sqrt(factor),true)

func refresh(snap,dt=0.):
 frame_dt=dt
 var smooth=1. if snap else 1.-exp(-dt*7.)
 var large=log(factor)/log(36.)
 var slide=anim=="slide"
 var side=(sin(PI*clampf(timer/7.6,0.,1.)) if slide else 0.)
 if anim not in ["grow","shrink"]:
  orbit=lerp_angle(orbit,yaw,smooth)
 tilt=lerpf(tilt,lerpf(pitch,.72,large),smooth)
 dist=lerpf(dist,float([6.5,10.,13.][mode]),smooth)
 hero.scale=Vector3.ONE*factor
 var focus=hero.position+Vector3.UP*1.23*factor
 var arm=dist*lerpf(factor,3.8*factor/6.5,large)+side*6.
 var angle=tilt+side*.19
 var offset=side*.99

 var axis=Vector3(0,sin(angle),cos(angle)).rotated(Vector3.UP,orbit+offset)
 var under=Map.inside(where())
 if under:arm=minf(arm,8.)
 if large<.5 and not slide:
  for i in range(1,29):
   var distance=arm*i/28.
   var sample=focus+axis*distance
   var q=Map.flat(sample)
   if sample.y<21. and (absf(q.x)>156. or q.y>140. or q.y< -178.):
    arm=maxf(1.2,distance-.45)
    break
   var roof=6.2 if Map.PORT.has_point(q) else (-.24 if Map.CROSS.has_point(q) and not Map.PIPE.has_point(q) else 6.)
   if Map.WALL.grow(.45).has_point(q) and (not Map.conduit(q) or sample.y>roof or sample.y<Map.level(q,false)+.25):
    arm=maxf(.75,distance-.61)
    break
 camera.position=focus+axis*arm
 camera.look_at(focus,Vector3.UP)
 for c in get_children():
  if c is WorldEnvironment:
   c.environment.fog_density=lerpf(.009,.0014,large)
   c.environment.fog_light_color=Color("1c5667") if under else Color("b6dfd3")
   c.environment.ambient_light_energy=.65 if under else .42
 grove.update_gap(self)
 grove.update_world(self)
 status.text="P04 r2    •    "+("NGƯỜI" if big else "TÍ HON")+"   /   "+Map.zone(where())
 var k=local_target()
 title.text=["Hai bờ, nhiều lối","Lấy chỉ ở hiên","Cuộn chỉ của Hạ","Căng chỉ qua khe","Đai trượt","Bến Thanh Diệp"][stage]
 hint.text=["Lớn để lội • Tí hon đi cống bên phải.","Lớn lên để mang cuộn chỉ.","Gửi cánh hoa để lấy chỗ cho chỉ.","Căng chỉ ở cuống lá đầu tiên.","Bện, đeo đai rồi trượt qua khe.","Đã tới ngôi làng."][stage]
 if stage==2 and stored:hint.text="Còn một chỗ trống cho cuộn chỉ."
 cam_btn.text=["Góc gần","Góc xa","Góc cao"][mode]
 backpack.text="Ba lô  %d/2"%(1+int(not stored)+int(taken and not built))
 size_button.text="Thu nhỏ" if big else "Lớn lên"
 action.text=["Xem khe","Lớn lên","Lấy chỉ" if stored else "Gửi đồ","Căng chỉ","Thu nhỏ" if big else ("Bện đai" if not braid else ("Đeo đai" if not worn else "Trượt qua")),"Đã tới"][stage]
 if stage in [2,3] and not big:action.text="Lớn lên"
 if arrived:
  title.text="Trở về cuống lá" if backwards else "Gặp Hạ ở bến"
  hint.text="Trượt ngược để về hiên." if backwards else "Theo hàng đèn đến gặp Hạ."
  action.text="Thu nhỏ" if big else ("Trượt về" if backwards else "Nói với Hạ")
 if not close_to_mark():action.text="Dẫn đường" if stage>0 or arrived else "Đến cuống lá"
 if big and not arrived and stage==0:
  title.text="Bãi cạn"
  hint.text="Lội qua nước để gặp Hạ."
  action.text="Lội qua nước"
 if under:
  title.text="Theo đèn xanh"
  hint.text="Ngã ba giữa cống dẫn vào xóm."
  if Map.PORT.has_point(where()):hint.text="Nhặt ngọc để chạy guồng nước." if not gem else ("Sen đã nối hai bờ phía tây." if opened else "Gắn ngọc vào guồng nước.")
 if k!=-1:
  title.text=Map.NAMES[k]
  if k in [7,13]:
   action.text="Thu nhỏ" if big else ("Vào xóm" if not gem else ("Tới guồng" if not opened else "Xuyên cống"))
   hint.text="Đi thẳng qua cống hoặc rẽ vào xóm."
  elif k in [8,9]:
   action.text=("Tới guồng" if gem else "Nhặt ngọc") if k==8 else ("Bật guồng" if gem else "Tìm ngọc")
   if opened:action.text="Ra bờ bắc"
  else:
   hint.text="Làm nhiệm vụ hoặc đi tiếp tùy bạn."
   action.text="Vào "+Map.NAMES[k]
 var i=active_district()
 if i>=0:
  var task=tasks[i]
  title.text=Map.NAMES[14+i]+"   "+str(task)+"/3"
  hint.text=Haven.TIPS[i][task] if task<3 else "Đến vòng sáng nhận hạt gió."
  action.text="Nhận hạt" if task==3 else Haven.ACTIONS[i][task]
  if not close_to_mark():action.text="Đi theo dấu"
  if big:
   hint.text="Thu nhỏ ở đây để gặp cư dân."
   action.text="Thu nhỏ"
  elif i==2 and task==2 and close_to_mark():
   action.text="Thả diều!" if Haven.wind(elapsed)>=.38 else "Chờ gió"
 elif Map.district(where())>=0:
  var district=Map.district(where())
  title.text=Map.NAMES[14+district]+"  •  Đã giúp"
  hint.text=Haven.FINISH[district]
  if stage==0 and not arrived and big:action.text="Tới bến Hạ"
 if pin>=0:
  title.text=Map.NAMES[pin]
  action.text="Đi tiếp"
  hint.text="Đi bộ đến dấu trên bản đồ."
 if walking:action.text="Dừng đi"
 if anim!="":
  action.text={"slide":"Đang trượt","grow":"Lớn lên…","shrink":"Thu nhỏ…","weave":"Đang bện"}[anim]
  hint.text="Giữ chắc đai!" if slide else "Đợi một chút nhé…"
 for b in [size_button,action,map_button,backpack]:
  b.disabled=anim!=""
  b.visible=not paused
 if hint_time>0.:hint.text=note
 if not valid:hint.text="Máy không lưu được tiến độ."
