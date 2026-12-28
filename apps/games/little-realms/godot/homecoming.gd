extends "res://dew.gd"
const Hall=preload("res://reunion.gd")
const Art=preload("res://ink.gd")
const NAMES7=["Nắng","Lá","Hoa"]
var lit=true
var flowers=2
var found=true
var oil=true
var order=[0,1,2]
var notes=0
var choice=0
var released=0.
var blink=-1
var pulse=0.
var saved=0.
var last_choice=0
var words=""
var card=Control.new()
var picks=[]
var buttons=[]
var completed=0

func _ready():
 grove.free()
 grove=Hall.new()
 hero.position=Hall.START
 var prior=ConfigFile.new()
 var data=journey.logbook.get_value("pages","6","")
 if data!="":prior.parse(data)
 if prior.get_value("rescue","route",0)==2:order=[1,2,0]
 for i in 7:
  if journey.earned(i):completed+=1
 super._ready()
 for c in get_children():
  if c is WorldEnvironment:
   c.environment.ambient_light_color=Color("b6cfff")
   c.environment.ambient_light_energy=.68
   c.environment.background_color=Color("41427a")
   c.environment.fog_light_color=Color("453776")
   c.environment.fog_density=.019
  if c is DirectionalLight3D:
   c.light_color=Color("ffdcc4")
   c.light_energy=.48
 camera.fov=51
 grove.guest.position=hero.position+Vector3(-1.38,0,.67)
 refresh(true)
 print("P07_READY ",stage," ",notes," ",choice," ",order)

func interface_ui():
 super.interface_ui()
 action.custom_minimum_size.x=257
 hud.add_child(card)
 card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 card.mouse_filter=Control.MOUSE_FILTER_IGNORE
 card.draw.connect(draw_card)
 for i in 3:
  var b=Button.new()
  button(hud,b,NAMES7[i],note.bind(i))
  b.custom_minimum_size=Vector2(192,82)
  Art.bind_btn(b,"plain",["sun","leaf","star"][i])
  picks.append(b)
 for i in 2:
  var b=Button.new()
  button(hud,b,["Kể sự thật","Giữ bí mật"][i],answer.bind(i+1))
  b.custom_minimum_size=Vector2(263,89)
  Art.bind_btn(b,"primary" if i==0 else "plain","heart" if i==0 else "moon")
  buttons.append(b)

func draw_card():
 if paused:return
 var cx=card.size.x*.5
 var y=card.size.y-154.
 if stage==2:
  Art.tile(card,Rect2(cx-315,y-56,630,66),"102d34ef",22,"ffdb84")
  Art.label(card,words if hint_time>0 else "Vân   ·   "+"   ›   ".join([NAMES7[order[0]],NAMES7[order[1]],NAMES7[order[2]]]),cx-303,y-24,606,27,"fff4cc",true,true)
  for i in 3:
   var p=cx-65+i*65
   Art.circ(card,p,64,26,"18413e")
   Art.ring(card,p,64,24,Hall.HUES7[order[i]],3)
   if i<notes:Art.glyph(card,"check",Vector2(p,64),31)
 elif stage>=3:
  var speaker=["MỘC    •    BÊN ĐÈN SEN","MỘC    •    LỜI HẸN",""][stage-3]
  var line="Cậu là người khổng lồ vẫn tưới cây cho làng mình, phải không?"
  if stage==4:line="Vậy mai, khi tưới cây, cậu vẫy tay nhé. Tớ sẽ vẫy lại!" if choice==1 else "Tớ sẽ chờ. Bao giờ muốn kể, cậu cứ tìm tớ ở đây nhé."
  Art.tile(card,Rect2(cx-443,y-91,886,98),"0c2e36f5",22,"eec371")
  Art.label(card,speaker,cx-416,y-63,832,20,"ffcf6d",true,true)
  Art.label(card,line,cx-424,y-23,848,25,"fffae5",false,true)

func finale():
 return released>0. and stage==4 and not paused

func focus_play():
 return stage in [2,3]

func goal():
 return Hall.WELCOME if stage==0 else Hall.CIRCLE

func waypoint():
 return goal()

func save_game():
 var c=ConfigFile.new()
 for key in ["notes","choice","last_choice","order"]:c.set_value("homecoming",key,get(key))
 c.set_value("homecoming","step",stage)
 c.set_value("homecoming","position",hero.position)
 c.set_value("homecoming","wide",far_view)
 valid=journey.record(c)

func restore():
 var c=ConfigFile.new()
 var raw=journey.snapshot()
 if raw=="" or c.parse(raw)!=OK:return
 stage=clampi(int(c.get_value("homecoming","step",0)),0,5)
 var p=c.get_value("homecoming","position",Hall.START)
 if p is Vector3 and p.is_finite() and p.length()<20.1:hero.position=p
 if stage>=2:hero.position=Hall.CIRCLE
 notes=clampi(int(c.get_value("homecoming","notes",0)),0,3)
 choice=clampi(int(c.get_value("homecoming","choice",0)),0,2)
 last_choice=clampi(int(c.get_value("homecoming","last_choice",choice)),0,2)
 var pattern=c.get_value("homecoming","order",order)
 if pattern in [[0,1,2],[1,2,0]]:order=pattern
 if stage==4 and choice==0:stage=3
 if stage==5:released=3.
 if c.get_value("homecoming","wide",false):zoom()

func step(n):
 reset_input()
 stage=n
 hint_time=0.
 yaw=0.
 if stage>=2:hero.position=Hall.CIRCLE
 save_game()
 print("P07_STEP ",stage," ",notes," ",choice)
 if n==5:show_menu()
 refresh(false)

func note(id):
 if paused or stage!=2:return
 pulse=.36
 blink=id
 if id!=order[notes]:
  words="Chạm đèn "+NAMES7[order[notes]]+" trước nhé!"
  hint_time=1.6
  print("P07_RETRY ",notes)
 else:
  notes+=1
  hint_time=0.
  print("P07_LIGHT ",notes)
  if notes==3:step(3)
  else:save_game()
 card.queue_redraw()

func answer(id):
 if paused or stage!=3:return
 choice=id
 last_choice=id
 step(4)

func guide():
 if paused or stage==5:return
 if stage<2:
  if walking:
   reset_input()
  elif hero.position.distance_to(goal())<1.04:step(stage+1)
  else:walking=true
 elif stage==4 and released<=0.:
  released=.001
  print("P07_FLY ",choice)
 refresh(false)

func _unhandled_input(ev):
 if ev is InputEventKey and ev.pressed and not ev.echo and not paused:
  if ev.keycode in [KEY_1,KEY_2,KEY_3]:
   var i=ev.keycode-KEY_1
   if stage==2:note(i)
   elif stage==3 and i<2:answer(i+1)
   return
 super._unhandled_input(ev)

func show_menu():
 reset_input()
 paused=true
 var done=stage==5
 if done:
  var line="Mộc biết bạn là người tưới vườn.\nSáng mai, hai người sẽ vẫy tay chào nhau." if choice==1 else "Mộc hứa giữ bí mật đến ngày bạn sẵn sàng.\nHai người hẹn gặp lại ở đèn sen."
  letter.text="HẾT CHƯƠNG MỘT   •   P07 r1\n\n"+line+"\n\nVân đã về. Có tiếng còi từ bến sen…\nChặng đã qua   %d/8    •    Kỷ vật   Lời hẹn"%(completed+1)
 else:letter.text="NGỌN ĐÈN TRỞ VỀ   •   P07 r1\n\nĐi cùng Vân tới quảng trường và thắp đèn.\nChạm theo lời Vân hoặc dùng 1, 2, 3.\nBên đèn sen, quyết định nói gì với Mộc.\n\nSpace để đi hoặc tương tác. J mở hành trình."
 menu.text="Tiếp tục"
 menu.get_parent().get_node("Rescue").visible=not done
 journey.prepare_menu(done)
 modal.show()
 refresh(false)

func checkpoint():
 if stage<=1:hero.position=Hall.START if stage==0 else Hall.WELCOME
 yaw=0.
 resume()
 save_game()

func resume():
 if stage==5:
  stage=0
  notes=0
  choice=0
  released=0.
  hero.position=Hall.START
  grove.guest.position=hero.position+Vector3(-1.38,0,.7)
  save_game()
 paused=false
 modal.hide()
 refresh(true)

func advance(dt,motion):
 if paused:return
 elapsed+=dt
 var prev=hint_time
 hint_time=maxf(0.,hint_time-dt)
 if prev>0. and hint_time<=0.:card.queue_redraw()
 pulse-=dt
 if pulse<=0.:blink=-1
 if released>0.:
  released+=dt
  if released>=4.8:
   step(5)
   return
 vel=Vector3.ZERO
 if stage<2:
  var pos=hero.position
  if motion.length()>.1:walking=false
  if walking:
   hero.position=pos.move_toward(goal(),dt*4.6)
   if hero.position.is_equal_approx(goal()):
    walking=false
    print("P07_AT ",stage)
  else:
   var to=pos+Vector3(motion.x,0,motion.y).rotated(Vector3.UP,yaw)*dt*5.4
   hero.position=Vector3(clampf(to.x,-2.46,2.46),0,clampf(to.z,4.4 if stage==1 else 10.,19.6))
  vel=(hero.position-pos)/dt
  saved+=dt
  if saved>1.4:
   save_game()
   saved=0.
 else:hero.rotation.y=lerp_angle(hero.rotation.y,-1.34 if stage>=3 else 0.,dt*6.)
 hero.animate(dt,vel,true)

func refresh(snap,dt=0.):
 var view=get_viewport().get_visible_rect().size
 var cy=view.y-132.
 var right=stage>=2
 for i in 3:
  picks[i].visible=not paused and stage==2
  picks[i].position=Vector2(view.x*.5-304+i*208,cy)
 for i in 2:
  buttons[i].visible=not paused and stage==3
  buttons[i].position=Vector2(view.x*.5-272+i*281,cy)
 pad.visible=not paused and not right
 action.visible=not paused and not focus_play() and released==0.
 rest.visible=not paused
 cam_btn.visible=not paused
 if not paused:
  status.text="THANH DIỆP    /    P07 r1" if valid else "MÁY CHƯA LƯU ĐƯỢC"
  title.text=["Vân về làng","Đoàn rước đèn","Ba đèn ký ức","Điều chưa nói","Lời hẹn dưới đèn","Đèn bay lên"][stage]
  hint.text=["Đón Vân ở cổng làng.","Đi theo ánh vàng tới Mộc.","Thắp đèn theo lời Vân.","Bạn sẽ trả lời thế nào?","Thả đèn cùng cả làng.","Tiếng còi từ xa…"][stage]
  var near=hero.position.distance_to(goal())<1.04
  if stage==4 and released>0.:title.text="Đêm hội Thanh Diệp"
  action.text="Dừng lại" if walking else (["Đón Vân","Gọi Mộc","Đèn","Mộc","Thả đèn","Xong"][stage] if near or right else ("Đến cổng" if stage==0 else "Đến đèn"))
 card.visible=not paused and stage in [2,3,4] and released<=0.
 hud.visible=not finale()
 card.queue_redraw()
 grove.festival(self,dt)
 var focus=hero.position+Vector3.UP*1.35
 var offset=Vector3(0,2.15,6.6)
 if stage==2:
  focus=Hall.CIRCLE+Vector3(0,.91,-2.6)
  offset=Vector3(0,3.31,8.65)
 elif stage>=3:
  focus=Hall.CIRCLE+Vector3(.36,1.1,-.05)
  offset=Vector3(1.03,1.27,5.85)
  if released>0.:
   var u=smoothstep(0.,4.5,released)
   offset=offset.lerp(Vector3(-5.,5.5,13.),u)
   focus+=Vector3(0,3.15,-3.)*u
 if far_view:offset*=1.4
 offset=offset.rotated(Vector3.RIGHT,.3-pitch).rotated(Vector3.UP,yaw)
 camera.position=focus+offset if snap else camera.position.lerp(focus+offset,1.-exp(-dt*5.))
 camera.look_at(focus)
