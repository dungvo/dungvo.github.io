extends "res://dew.gd"
const Gap=preload("res://ravine.gd")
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
 pitch=.28
 super._ready()
 camera.far=630.
 for child in get_children():
  if child is WorldEnvironment:
   child.environment.fog_light_color=Color("aedcd1")
   child.environment.background_color=Color("ffe59a")
  if child is DirectionalLight3D:
   child.light_energy=.74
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
 backpack.custom_minimum_size=Vector2(196,77)
 button(menu.get_parent(),depot,"Gửi cánh hoa",store_petal)
 button(menu.get_parent(),remove,"Tháo chỉ",unmake)
 depot.hide()
 remove.hide()

func say(s):
 note=s
 hint_time=2.1

func goal():
 if arrived:return Gap.B if backwards else Gap.MEET
 return Gap.PORCH if stage==2 else Gap.A

func close_to_mark():
 return hero.position.distance_to(goal())<(7. if big else 1.37)

func save_game():
 if dry or anim!="":return
 var cfg=ConfigFile.new()
 var values={"step":stage,"arrived":arrived,"back":backwards,"p":hero.position,"yaw":yaw,"pitch":pitch,"view":mode,"large":big,"taken":taken,"span":built,"knot":braid,"worn":worn,"skill":learned,"depot":stored}
 for k in values:cfg.set_value("thread",k,values[k])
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
 var at=cfg.get_value("thread","p",Gap.START)
 hero.position=at if at is Vector3 and at.is_finite() and Gap.on_bank(at) else goal()
 hero.rotation.y=yaw
 print("P04_RESTORE ",stage," ",worn," ",learned," ",built," ",stored)

func zoom():
 mode=(mode+1)%3
 pitch=[.28,.44,.82][mode]

func show_menu():
 super.show_menu()
 backpack.hide()
 menu.get_parent().get_node("Rescue").visible=not pouch and stage<5 and anim==""
 depot.visible=pouch and hero.position.distance_to(Gap.PORCH)<10.
 remove.visible=pouch and not arrived and built and stage==4 and close_to_mark() and anim==""
 if pouch:
  inventory()
 elif stage==5:
  letter.text="HẠ  •  BẾN THANH DIỆP\n\n“Bạn qua được rồi! Tối nay cả làng sẽ đi\ntìm dầu thắp đèn. Giúp chúng mình nhé!”\n\nĐã học bện đai   •   Cầu chỉ còn nguyên"
 else:
  letter.text="SỢI CHỈ BẮC QUA VỰC    /    P04\n\nĐẩy cần trái để đi, vuốt phải để nhìn.\nChọn nút vàng hoặc Space để hành động.\nMở ba lô ở hiên để gửi hoặc lấy đồ.\nBên cuống đầu, có thể tháo chỉ trong ba lô.\nB mở ba lô   •   V góc nhìn   •   J hành trình"

func inventory():
 var carrying=taken and not built
 var items="Kim móc"+("  •  Cánh hoa" if not stored else "")+("  •  Cuộn chỉ" if carrying else "")
 var how="Dây đeo của Mộc" if journey.earned(1) else "Sợi dự phòng"
 var gear="Đang đeo đai" if worn else ("Đai đã bện" if braid else how)
 var skill="Đã học" if learned else "Chưa học"
 letter.text="BA LÔ    •    %d / 2     |     Hạt nắng  %d/3\n\n%s\nKho hiên   •   %s\nTrang bị   •   %s\nBện đai   •   %s"%[1+int(not stored)+int(carrying),journey.sun(),items,"Cánh hoa" if stored else "Trống",gear,skill]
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
 for b in [action,cam_btn,rest,backpack]:b.show()
 if stage==5:
  backwards=true
  yaw=PI
  step(4)
 refresh(true)

func checkpoint():
 if anim!="" or stage==5:return
 reset_input()
 hero.position=Gap.START if stage==0 else (Gap.PORCH if stage==3 else Gap.A)
 if arrived:hero.position=Gap.MEET if backwards else Gap.B
 yaw=PI if stage==2 or backwards else 0.
 save_game()
 resume()

func _unhandled_input(ev):
 if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode==KEY_B:
  bag()
  return
 if anim!="" and not paused and not (ev is InputEventKey and ev.keycode==KEY_ESCAPE):return
 super._unhandled_input(ev)

func step(n):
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
  return
 if not close_to_mark():
  walking=true
  hint_time=0.
  print("P04_WALK ",stage)
  return
 if stage==0:step(1)
 elif stage==1:start("grow")
 elif stage==2:
  if not stored:
   bag()
   return
  taken=true
  yaw=0.
  step(3)
 elif stage==3:
  hero.position=Gap.A
  built=true
  step(4)
 elif stage==4:
  if arrived:
   if backwards:start("slide")
   else:step(5)
  elif big:start("shrink")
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
  yaw=lerp_angle(yaw,PI if anim=="grow" else 0.,1.-exp(-dt*3.5))
  hero.rotation.y=yaw
 if x<1.:return
 var kind=anim
 anim=""
 if kind=="slide":
  hero.animate(.01,Vector3.ZERO,true)
  hero.position=Gap.A if backwards else Gap.B
  if backwards:yaw=0.
  arrived=not backwards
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
  step(2 if big else 4)
  print("P04_BIG ",big)

func advance(dt,motion):
 if paused:return
 elapsed+=dt
 if anim!="":
  transition(dt)
  return
 hint_time=maxf(0.,hint_time-dt)
 if motion.length()>.1:walking=false
 var dir=Vector3(motion.x,0,motion.y).rotated(Vector3.UP,yaw)
 var speed=6.2 if Input.is_key_pressed(KEY_SHIFT) or stick.length()>.76 else 3.35
 if walking:
  dir=hero.position.direction_to(goal())
  yaw=lerp_angle(yaw,atan2(-dir.x,-dir.z),1.-exp(-dt*4.))
  speed=5.5
 if big:speed*=3.45
 vel=vel.lerp(dir*speed,1.-exp(-dt*12.))
 var p=hero.position+vel*dt
 if Gap.on_bank(p) and (p.z< -20.)==arrived:
  hero.position=p
 else:
  vel=Vector3.ZERO
  say("Mép lá • Cần đai để vượt khe.")
 hero.animate(dt,vel/sqrt(factor),true)
 if walking and close_to_mark():
  reset_input()
  save_game()
  print("P04_AT ",stage)
 elif elapsed-save_time>1.6 and vel.length()>.1:save_game()

func refresh(snap,dt=0.):
 var smooth=1. if snap else 1.-exp(-dt*7.)
 var large=log(factor)/log(36.)
 var slide=anim=="slide"
 var side=(sin(PI*clampf(timer/7.6,0.,1.)) if slide else 0.)
 orbit=lerp_angle(orbit,yaw,smooth)
 tilt=lerpf(tilt,lerpf(pitch,.72,large),smooth)
 dist=lerpf(dist,float([6.5,10.,13.][mode]),smooth)
 hero.scale=Vector3.ONE*factor
 var focus=hero.position+Vector3.UP*1.23*factor
 var arm=dist*lerpf(factor,3.8*factor/6.5,large)+side*6.
 var angle=tilt+side*.19
 var offset=side*.99-.54*large
 if stage>=4 and not arrived:offset+=.31*(1.-large)*(1.-side)
 camera.position=focus+Vector3(0,sin(angle),cos(angle)).rotated(Vector3.UP,orbit+offset)*arm
 camera.look_at(focus,Vector3.UP)
 for c in get_children():
  if c is WorldEnvironment:c.environment.fog_density=lerpf(.0105,.0021,large)
 grove.update_gap(self)
 status.text="P04 r1     •     %s     •     %d / 5"%["NGƯỜI" if big else "TÍ HON",stage]
 title.text=["Khe lá đứt đôi","Về hiên lấy chỉ","Cuộn chỉ của Hạ","Bắc cầu giữa hai cuống","Đai trượt","Bến Thanh Diệp"][stage]
 hint.text=["Đến cuống lá để nhìn qua khe.","Lớn lên để mang cuộn chỉ.","Gửi cánh hoa để lấy chỗ cho chỉ.","Căng chỉ ở cuống lá đầu tiên.","Dùng kim móc bện một chiếc đai.","Đã bắc cầu tới làng."][stage]
 if stage==2 and stored:hint.text="Còn một chỗ trống cho cuộn chỉ."
 if stage==4:
  if big:hint.text="Thu nhỏ để móc vào sợi chỉ."
  elif worn:hint.text="Trượt theo sợi chỉ đến chỗ Hạ."
  elif braid:hint.text="Đeo đai trước khi trượt."
  elif journey.earned(1):hint.text="Bện đai từ dây đeo Mộc tặng."
 cam_btn.text=["Góc gần","Góc xa","Góc cao"][mode]
 backpack.text="Ba lô  %d/2"%(1+int(not stored)+int(taken and not built))
 action.text=["Xem khe","Lớn lên","Lấy chỉ" if stored else "Gửi đồ","Căng chỉ","Thu nhỏ" if big else ("Bện đai" if not braid else ("Đeo đai" if not worn else "Trượt qua")),"Đã tới"][stage]
 if arrived and stage==4:
  title.text="Trở về cuống lá" if backwards else "Gặp Hạ ở cổng làng"
  hint.text="Trượt ngược để về hiên." if backwards else "Theo hàng đèn đến gặp Hạ."
  action.text="Trượt về" if backwards else "Nói với Hạ"
 if not close_to_mark():action.text="Dẫn đường"
 if walking:action.text="Dừng dẫn"
 if anim!="":
  action.text={"slide":"Đang trượt","grow":"Lớn lên…","shrink":"Thu nhỏ…","weave":"Đang bện"}[anim]
  hint.text="Giữ chắc đai!" if slide else "Đợi một chút nhé…"
 action.disabled=anim!=""
 backpack.disabled=anim!=""
 if hint_time>0.:hint.text=note
 if not valid:hint.text="Máy không lưu được tiến độ."
