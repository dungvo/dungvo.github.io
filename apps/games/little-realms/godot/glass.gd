extends "res://dew.gd"
const Yard=preload("res://veranda.gd")
const Art=preload("res://ink.gd")
const SAVE=["distance","offset","aim","seen","notes","wheels","locked","opening","turn_back","yaw","pitch","far_view","elapsed"]
var distance=0.
var offset=0.
var aim=0
var seen=0
var notes=0
var wheels=[3,2,1]
var locked=false
var opening=0.
var turn_back=false
var factor=100.
var zoom_time=0.
var zoom_to=2
var manual=false
var asleep=false
var saving=0.
var bearing=0.
var framing=0.
var alt=Button.new()
var card=Control.new()
var lock_board=preload("res://glass_lock.gd").new()
var env
var sun
var sea_line="Ba nhịp đèn vừa đáp lại từ phía ao."

func _ready():
 grove.free()
 grove=Yard.new()
 pitch=.16
 var sea=ConfigFile.new()
 var raw=journey.logbook.get_value("pages","10","")
 if raw!="" and sea.parse(raw)==OK and sea.get_value("tide","step",0)==5:
  sea_line="Miên đã cất hải đồ. Chỉ còn ba chấm sáng." if sea.get_value("tide","broadcast",false) else "Miên giữ kín lời hẹn. Ba nhịp đèn đưa bạn về hiên."
 super._ready()
 for n in get_children():
  if n is WorldEnvironment:env=n.environment
  if n is DirectionalLight3D:sun=n
 refresh(true)
 print("GLASS_READY ",stage," ",aim," ",seen," ",notes)

func interface_ui():
 super.interface_ui()
 action.custom_minimum_size.x=254
 button(hud,alt,"Xoay gương",other)
 alt.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
 alt.grow_horizontal=Control.GROW_DIRECTION_BEGIN
 alt.grow_vertical=Control.GROW_DIRECTION_BEGIN
 alt.custom_minimum_size=Vector2(254,81)
 alt.position-=Vector2(51,146)
 Art.bind_btn(alt,"plain","sun")
 hud.add_child(card)
 card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 card.mouse_filter=Control.MOUSE_FILTER_IGNORE
 card.draw.connect(draw_card)
 hud.add_child(lock_board)
 lock_board.attach(self)

func big():
 return stage<2 or stage==5

func target():
 if stage==0:return Yard.BOOK
 if stage==1 or stage>=4 or turn_back:return Yard.STUD
 return Yard.STUD+Yard.STOPS[seen]

func near():
 var r=13. if big() else .92
 return absf(distance-target())<=r and absf(offset)<=r*1.65

func focus_play():
 return not paused and (locked or zoom_time>0.)

func code():
 var result=Yard.ORDER.duplicate()
 result.reverse()
 return result

func save_game():
 var cfg=ConfigFile.new()
 for k in SAVE:cfg.set_value("glass",k,get(k))
 cfg.set_value("glass","step",stage)
 cfg.set_value("glass","letter",stage==5 or journey.earned(11))
 valid=journey.record(cfg)

func restore():
 var cfg=ConfigFile.new()
 var raw=journey.snapshot()
 if raw=="" or cfg.parse(raw)!=OK:return
 for k in SAVE:
  var v=cfg.get_value("glass",k,get(k))
  if typeof(v)==typeof(get(k)) and (not v is float or is_finite(v)):set(k,v)
 stage=clampi(int(cfg.get_value("glass","step",0)),0,5)
 aim=1 if stage>=3 else clampi(aim,0,2)
 notes&=7
 seen=3 if stage>=3 else (clampi(seen,0,2) if aim==1 and stage==2 else 0)
 turn_back=turn_back and stage==2
 if wheels.size()!=3 or wheels.any(func(a):return a not in [1,2,3]):wheels=[3,2,1]
 factor=100. if big() else 1.
 distance=clampf(distance,0. if big() else Yard.STUD,Yard.STUD if big() else Yard.STUD+Yard.STOPS[3])
 offset=clampf(offset,-.39*factor if big() else -3.3,.39*factor if big() else 3.3)
 opening=clampf(opening,0.,1.) if stage>=4 else 0.
 pitch=clampf(pitch,.04,.61)
 locked=stage==3 and locked and near()
 if locked:lock_board.open()
 if going_back():bearing=PI
 cam_btn.text="Nhìn gần" if far_view else "Nhìn xa"

func show_menu():
 reset_input()
 paused=true
 var done=stage==5
 var clues="Dấu đã đọc   %d/3     •     Góc nắng   %d/3"%[seen,angles()]
 letter.text="HIÊN TRƯỚC    /    P11\n\nGương đang hướng về "+Yard.LANDMARKS[aim]+".\n"+clues+"\nKéo trái để đi, vuốt phải để nhìn.\nNút vàng đi đến mốc hoặc xem vật trước mặt.\nE xoay gương hoặc về đinh đồng. J mở sổ."
 if done:
  letter.text="THƯ CỦA ÔNG    /    BÍ MẬT SAU CỔNG RỪNG\n\n“Cháu à, ông đã đánh dấu đúng chỗ.\nÔng quên mất bến của họ trôi theo từng giọt mưa.\nNếu thấy ba chấm sau cổng, đừng gọi tên bến.\nHãy để một đốm sáng ở hiên cho ông tìm đường về.”\n\nGóc nắng   %d/3    •    Đã cất thư vào sổ"%angles()
 menu.text="Tiếp tục"
 menu.get_parent().get_node("Rescue").visible=not done
 journey.prepare_menu(done)
 if done:menu.text="Thắp đèn ở hiên"
 modal.show()
 refresh(false)

func angles():
 return (notes&1)+((notes>>1)&1)+((notes>>2)&1)

func resume():
 if stage==5:
  stage=0
  seen=0
  aim=0
  opening=0.
  wheels=[3,2,1]
  distance=0.
  offset=0.
  factor=100.
  bearing=0.
  yaw=0.
  pitch=.16
  hint_time=0.
  elapsed=0.
  save_game()
 paused=false
 modal.hide()
 refresh(true)

func checkpoint():
 reset_input()
 zoom_time=0.
 locked=false
 lock_board.hide()
 factor=100. if big() else 1.
 distance=target()
 offset=0.
 yaw=0.
 pitch=.16
 bearing=0.
 resume()
 save_game()

func _notification(what):
 if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]:asleep=true
 if what in [NOTIFICATION_APPLICATION_FOCUS_IN,NOTIFICATION_APPLICATION_RESUMED]:asleep=false

func _unhandled_input(e):
 if not paused:
  if e is InputEventKey and e.pressed and not e.echo:
   if locked:
    if e.keycode==KEY_ESCAPE:lock_board.close()
    elif e.keycode==KEY_E:lock_board.show_hint()
    elif e.keycode>=KEY_1 and e.keycode<=KEY_3:rotate_dial(e.keycode-KEY_1)
    return
   if e.keycode==KEY_E:
    other()
    return
  if focus_play() and not (e is InputEventKey and e.keycode==KEY_ESCAPE):return
 super._unhandled_input(e)

func look(delta):
 if focus_play():return
 yaw-=delta.x*.0037
 pitch=clampf(pitch+delta.y*.0019,.04,.61)

func reset_input():
 super.reset_input()
 manual=false

func start_zoom(next):
 reset_input()
 distance=Yard.STUD
 offset=0.
 bearing=0.
 zoom_to=next
 zoom_time=2.2
 save_game()
 print("GLASS_ZOOM ",stage," ",next)

func other():
 if paused or focus_play() or walking:return
 if stage==1 and near():
  aim=(aim+1)%3
  print("GLASS_AIM ",aim)
 elif stage==2 and not turn_back:
  turn_back=true
  walking=not near()
  print("GLASS_BACK ",aim)
 else:return
 sync_state()

func sync_state():
 save_game()
 refresh(false)

func guide():
 if paused or focus_play() or stage==5:return
 if walking:
  reset_input()
  return
 if not near() or ((stage==1 or turn_back or stage==4) and (absf(distance-target())>.001 or absf(offset)>.001 or bearing>.01)):
  walking=true
  print("GLASS_WALK ",stage," ",seen)
  return
 reset_input()
 if stage==0:
  stage=1
  print("GLASS_DIARY")
 elif stage==1:
  start_zoom(2)
  return
 elif stage==2:
  if turn_back:
   start_zoom(1)
   return
  notes|=1<<aim
  if aim!=1:
   turn_back=true
   print("GLASS_SHADE ",aim)
  else:
   seen+=1
   if seen==3:stage=3
   print("GLASS_SIGN ",seen)
  hint_time=6.
 elif stage==3:
  locked=true
  lock_board.open()
 elif stage==4:
  start_zoom(5)
  return
 sync_state()

func rotate_dial(i):
 if not locked or paused or i not in [0,1,2]:return
 wheels[i]=wheels[i]%3+1
 print("GLASS_DIAL ",i," ",wheels[i])
 if wheels==code():
  locked=false
  lock_board.hide()
  stage=4
  opening=0.
  print("GLASS_LETTER")
 else:lock_board.queue_redraw()
 sync_state()

func going_back():
 return (turn_back or stage==4) and distance>Yard.STUD+1.65 and distance<Yard.STUD+Yard.STOPS[3]-4.5

func walk(dt,motion):
 var steering=motion.length_squared()>.011
 if steering:walking=false
 if not steering and manual:save_game()
 manual=steering
 var previous=Yard.trail(distance)+Vector3.RIGHT*offset
 var speed=(130. if big() else (10.2 if stage==4 else 5.7))
 bearing=move_toward(bearing,PI if going_back() else 0.,dt*2.97)
 if walking:
  distance=move_toward(distance,target(),dt*speed)
  offset=move_toward(offset,0.,dt*speed)
  yaw=lerp_angle(yaw,0.,1.-exp(-dt*3.5))
 elif steering:
  var v=motion.rotated(-yaw)*(-1. if turn_back or stage==4 else 1.)
  var side=39. if big() else 3.3
  var edge=Yard.STUD if big() else Yard.STUD+Yard.STOPS[-1]
  distance=clampf(distance-dt*speed*v.y,0. if big() else Yard.STUD,edge)
  offset=clampf(offset+dt*speed*v.x,-side,side)
 vel=(Yard.trail(distance)+Vector3.RIGHT*offset-previous)/maxf(.001,dt)
 if walking and is_equal_approx(distance,target()) and is_zero_approx(offset) and (bearing<.01 or (stage==2 and not turn_back)):
  reset_input()
  save_game()
  print("GLASS_AT ",stage," ",seen," ",turn_back)

func advance(dt,motion):
 if paused or asleep or stage==5 or journey.cover.visible or locked:return
 elapsed+=dt
 hint_time=maxf(0.,hint_time-dt)
 if zoom_time>0.:
  var before=zoom_time
  zoom_time=maxf(0.,zoom_time-dt)
  var u=smoothstep(0.,2.2,2.2-zoom_time)
  factor=pow(100.,1.-u if zoom_to==2 else u)
  if before>1.1 and zoom_time<=1.1:print("GLASS_HALF ",stage)
  if zoom_time==0.:
   stage=zoom_to
   turn_back=false
   if stage==1:seen=0
   save_game()
   print("GLASS_SIZE ",stage," ",aim)
   if stage==5:
    print("GLASS_DONE ",angles())
    show_menu()
  return
 if stage==4:opening=minf(1.,opening+dt)
 walk(dt,motion)
 saving+=dt
 if saving>=2.:
  saving=0.
  if manual or walking:save_game()

func refresh(snap,dt=0.):
 var f=1. if snap else 1.-exp(-dt*9.)
 var adult=smoothstep(0.,1.,log(factor)/log(100.))
 grove.update_light(self,snap,dt)
 if env:
  env.fog_density=lerpf(.016,.00031,adult)
  env.fog_light_color=Color("4d8773").lerp(Color("ffe8b9"),adult)
  env.background_color=Color("ffe5b7")
  env.ambient_light_energy=.42 if aim==1 or big() else .32
  sun.light_energy=.74 if aim==1 or big() else .45
  sun.rotation_degrees=Vector3(-48,grove.turn*57.-12.,0.)
  sun.light_color=Color(["ffdfaa","fff2cb","ffc4cb"][aim])
  sun.directional_shadow_max_distance=27.*factor
  sun.shadow_enabled=factor<14.
 hero.position=Yard.trail(distance)+Vector3.RIGHT*offset
 hero.scale=Vector3.ONE*factor
 if dt>0. and not asleep and not paused:hero.animate(dt,vel/factor,true)
 orbit=lerp_angle(orbit,yaw,f)
 tilt=lerpf(tilt,pitch,f)
 dist=lerpf(dist,10.6 if far_view else 7.63,f)
 # Frame the full pool of reflected light beside the scout at human scale.
 framing=lerpf(framing,smoothstep(Yard.STUD-182.,Yard.STUD,distance) if big() or zoom_time>0. else 0.,f)
 var show_light=framing*adult
 var focus=hero.position+Vector3(.12+show_light*.98,1.26-.66*adult-.47*show_light,-1.3+.77*adult-.06*show_light)*factor
 var radius=dist*(1.-.44*adult-.045*show_light)*factor
 var arm=tilt+.089+.114*adult+.235*show_light
 camera.near=clampf(.035*factor,.028,3.)
 camera.far=maxf(152.,factor*32.)
 camera.position=focus+Vector3(0,sin(arm),cos(arm)).rotated(Vector3.UP,orbit+bearing)*radius
 camera.look_at(focus,Vector3.UP)
 refresh_hud()
 card.queue_redraw()

func refresh_hud():
 var idle=not paused and not focus_play()
 action.visible=idle
 alt.visible=idle and not walking and ((stage==1 and near()) or (stage==2 and not turn_back))
 pad.visible=idle
 rest.visible=not paused and not locked
 cam_btn.visible=idle
 status.text="P11   /   "+("CỠ NGƯỜI" if big() else "TÍ HON   •   1/100")
 title.text="Hiên trước"
 hint.text="Cuốn sổ ở bên trái."
 action.text="Đọc nhật ký" if near() else "Đến cuốn sổ"
 alt.text="Xoay gương"
 if stage==1:
  title.text=Yard.LANDMARKS[aim] if near() else "Gương đồng"
  hint.text="Soi bóng lá khuyết." if near() else "Theo hàng đèn."
  action.text="Thu nhỏ" if near() else "Đến gương"
 elif stage==2:
  title.text="Dấu đường   %d/3"%seen
  hint.text="Tìm dấu trong bóng lá."
  action.text="Đọc dấu" if near() else "Theo vân gỗ"
  alt.text="Về đinh đồng"
  if turn_back:
   title.text="Trở về gương"
   hint.text="Đổi hướng ở cỡ người."
   action.text="Lớn lên" if near() else "Về đinh đồng"
 elif stage==3:
  title.text="Hòm thư"
  hint.text="Đủ ba dấu trên đường."
  action.text="Mở khóa" if near() else "Đến hòm thư"
 elif stage==4:
  title.text="Thư của ông"
  hint.text="Về hiên để đọc thư."
  action.text="Lớn lên" if near() else "Mang thư về"
 if walking:action.text="Dừng lại"

func draw_card():
 if paused or focus_play() or walking:return
 var top=""
 var line=""
 var more=""
 if stage==0:
  top="BÍ MẬT SAU CỔNG RỪNG"
  line=sea_line
  more="Cuốn nhật ký của ông còn mở trên bàn."
 elif stage==1:
  top="NHẬT KÝ CỦA ÔNG   /   TRANG CUỐI"
  line="“Đã đánh dấu đúng chỗ. Vẫn không tìm thấy họ.”"
  more="Bên lề có hình một lá khuyết và ba chấm."
  if near():
   top="GƯƠNG ĐỒNG    /    "+Yard.LANDMARKS[aim].to_upper()
   line=["Bóng đá trùm lên mặt đường.","Hai nửa bóng lá khép thành một đường chỉ.","Hoa giấy hắt một quầng hồng xuống ván."][aim]
   more="Xoay gương rồi thu nhỏ ở chiếc đinh đồng."
 elif turn_back:
  top="TẦM   /   NGƯỜI DỆT QUANG"
  line=["Dưới bóng đá chỉ có rêu. Xoay gương thêm một nấc.","Muốn xem hướng khác, ta phải trở về hiên.","Cánh hoa che mặt chữ. Lùi về hướng lá khuyết."][aim]
  more="Có thể quay lại bất kỳ lúc nào."
 elif stage==2 and seen==0:
  top="TẦM   /   NGƯỜI DỆT QUANG"
  line="Đọc dấu tròn treo trên cổng gỗ." if near() else "Dưới hiên có ba con dấu. Tìm chiếc đèn đầu tiên."
 elif (stage==2 or stage==3) and hint_time>0.:
  top="DẤU THỨ %d    /    "%seen+Yard.SYMBOLS[Yard.ORDER[seen-1]-1].to_upper()
  line=["“Cháu nhớ chiếc lá bị rách ở bến không?”","“Đêm ấy, ông để gương ngoài hiên đón trăng.”","“Tới sáng, cả bến đã đi rồi. Hãy soi ngược ba dấu.”"][seen-1]
 elif stage==4:
  top="NÉT CHỮ QUEN THUỘC"
  line="“Gửi cháu, người đã tìm được Bến Trôi…”"
  more="Con dấu sáp vẫn còn nguyên. Hãy mang thư về."
 else:return
 var w=clampf(card.size.x-656.,552.,774.)
 var x=(card.size.x-w)*.5
 var y=card.size.y-133.
 var h=80. if more=="" else 110.
 Art.tile(card,Rect2(x,y-h,w,h),"11363df5",23,"ffd078",2,5)
 Art.label(card,top,x+21,y-h+23,w-42,19,"ffcd73",true,true)
 Art.label(card,line,x+17,y-h+55,w-34,24,"fff4dc",true,true)
 if more!="":Art.label(card,more,x+18,y-h+88,w-36,22,"bcecd8",false,true)
