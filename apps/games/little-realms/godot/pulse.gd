extends "res://dew.gd"
const Land=preload("res://cambium.gd")
const Fleet=preload("res://sap_fleet.gd")
const Art=preload("res://ink.gd")
const WAIT=12.
const SAVE=["noticed","size_id","trail","side","found","progress","lateral","cleared","points","angles","solving","sprout","yaw","pitch","far_view"]
var alt=Button.new()
var card=Control.new()
var board=preload("res://sluice.gd").new()
var env
var daylight
var noticed=false
var size_id=0
var trail=0.
var side=0.
var found=0
var progress=0.
var lateral=0.
var cleared=0
var points=0
var angles=[]
var solving=false
var sprout=0.
var factor=100.
var from_size=0
var next_size=0
var zoom_time=0.
var advice=""
var helm=0.
var friend_help=false
var turn_cam=0.
var touch_delay=0.
var cycling=0.
var popup=0.
var seen_full=false
var was_manual=false

func _ready():
 grove.free()
 grove=Land.new()
 pitch=.065
 super._ready()
 for n in get_children():
  if n is WorldEnvironment:
   env=n.environment
   env.ambient_light_energy=.41
  if n is DirectionalLight3D:
   daylight=n
   n.light_energy=.47
   n.rotation_degrees=Vector3(-51,38,0)
 camera.fov=55
 refresh(true)
 print("P09_READY ",stage," ",size_id," ",found," ",cleared," ",points)

func interface_ui():
 super.interface_ui()
 button(hud,alt,"Lá xanh",other)
 alt.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
 alt.grow_horizontal=Control.GROW_DIRECTION_BEGIN
 alt.grow_vertical=Control.GROW_DIRECTION_BEGIN
 alt.custom_minimum_size=Vector2(254,81)
 alt.position-=Vector2(51,146)
 Art.bind_btn(alt,"plain","leaf")
 action.custom_minimum_size.x=254
 hud.add_child(card)
 card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 card.mouse_filter=Control.MOUSE_FILTER_IGNORE
 card.draw.connect(draw_card)
 hud.add_child(board)
 board.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 board.hide()
 board.solved.connect(unlock)
 board.tuned.connect(tuned)
 board.closed.connect(close_board)

func focus_play():
 return solving and not paused

func save_game():
 var c=ConfigFile.new()
 for key in SAVE:c.set_value("pulse",key,get(key))
 c.set_value("pulse","step",stage)
 valid=journey.record(c)

func restore():
 var c=ConfigFile.new()
 var raw=journey.snapshot()
 if raw=="" or c.parse(raw)!=OK:return
 for key in SAVE:
  var value=c.get_value("pulse",key,get(key))
  if typeof(value)==typeof(get(key)):set(key,value)
 stage=clampi(int(c.get_value("pulse","step",0)),0,5)
 found=3 if stage>1 else (clampi(found,0,2) if stage==1 else 0)
 cleared=3 if stage>3 else (clampi(cleared,0,3) if stage==3 else 0)
 size_id=0 if stage in [0,5] or (stage==4 and size_id==0) else (2 if stage==3 else 1)
 factor=units(size_id)
 trail=0. if size_id==0 else (64. if stage==3 else clampf(trail,0.,64.))
 side=0. if size_id!=1 else clampf(side,-2.74,2.74)
 progress=clampf(progress,0.,target()) if stage==3 and cleared<3 else clampf(progress,0.,96.)
 lateral=clampf(lateral,-3.3,3.3)
 points&=63
 sprout=WAIT if stage==5 else (clampf(sprout,0.,WAIT) if stage==4 else 0.)
 seen_full=sprout>=WAIT
 pitch=clampf(pitch,.025,.49)
 cam_btn.text="Nhìn gần" if far_view else "Nhìn xa"
 if angles.size()!=9 or angles.any(func(a):return typeof(a)!=TYPE_INT or a<0 or a>3):angles=[]
 solving=solving and stage==3 and cleared<3 and near()
 if solving:board.start(cleared,angles)
 hero.rotation.y=PI if stage==4 and size_id==1 else 0.

func show_menu():
 reset_input()
 paused=true
 var done=stage==5
 letter.text="MẠCH CÂY    •    P09\n\nLần theo rễ vú sữa cùng Nhiên.\nKéo bên trái để đi, bên phải để nhìn quanh.\nNút vàng dẫn đường hoặc tương tác tại mốc.\nTrên tàu, lái ngang để nhặt sao.\nPhím cách để chọn  ·  E để hỗ trợ  ·  J mở sổ."
 if done:
  letter.text="CÀNH VÚ SỮA ĐÃ HỒI SINH\n\nNhiên gửi bạn Kính mạch.\nBa van đã mở. Nước lại về làng.\nBạn tìm được %d/6 sao mạch.\nVề vườn, bật Kính mạch để thấy dòng nước."%points_count()
 menu.text="Tiếp tục"
 menu.get_parent().get_node("Rescue").visible=not done
 journey.prepare_menu(done)
 modal.show()
 refresh(false)

func resume():
 if stage==5:
  stage=0
  size_id=0
  factor=100.
  trail=0.
  side=0.
  progress=0.
  lateral=0.
  points=0
  cleared=0
  found=0
  angles=[]
  sprout=0.
  noticed=false
  seen_full=false
  yaw=0.
  pitch=.065
  hero.rotation.y=0.
  turn_cam=0.
  hint_time=0.
  save_game()
 paused=false
 modal.hide()
 refresh(true)

func checkpoint():
 if solving:close_board()
 zoom_time=0.
 factor=units(size_id)
 yaw=0.
 pitch=.065
 turn_cam=0.
 side=0.
 lateral=0.
 if size_id==1:trail=Land.TRAIL[found-1] if found else 0.
 if size_id==2:progress=Fleet.STOPS[cleared-1] if cleared else 0.
 save_game()
 resume()

func reset_input():
 super.reset_input()
 friend_help=false
 was_manual=false
 helm=0.

func _unhandled_input(e):
 if not paused:
  if e is InputEventKey and e.pressed and not e.echo:
   if e.keycode==KEY_E:
    other()
    return
   if solving:
    if e.keycode==KEY_ESCAPE:close_board()
    elif e.keycode>=KEY_1 and e.keycode<=KEY_9:board.turn(e.keycode-KEY_1)
    return
  if solving or (zoom_time>0. and not (e is InputEventKey and e.keycode==KEY_ESCAPE)):return
 super._unhandled_input(e)

func look(delta):
 if zoom_time>0. or solving:return
 if size_id==2:
  yaw=clampf(yaw-delta.x*.0035,-.61,.61)
  pitch=clampf(pitch+delta.y*.0018,.025,.41)
  return
 super.look(delta)
 pitch=clampf(pitch,.025,.49)

func units(id):
 return [100.,1.,Fleet.U][id]

func change_size(to):
 reset_input()
 from_size=size_id
 next_size=to
 zoom_time=2.
 hint_time=0.
 turn_cam=0.
 print("P09_ZOOM ",from_size," ",to)

func target():
 if stage==3:return Fleet.STOPS[cleared] if cleared<3 else 0.
 return Land.TRAIL[found] if stage in [1,2] else 0.

func near():
 return absf(progress-target())<.51 if stage==3 else (absf(trail-target())<.57 and absf(side)<1.21)

func note(message,seconds=4.):
 advice=message
 hint_time=seconds

func other():
 if paused or zoom_time>0.:return
 if solving:board.clue()
 elif stage==0 and not noticed:
  note("Gân lá xanh còn đẫm sương. Thử cành màu hổ phách nhé.")
  print("P09_FRESH")
 elif stage==3 and cleared<3 and not near():
  friend_help=not friend_help
  walking=friend_help
  note("Hai đom đóm sẽ dẫn tới những hạt sao." if friend_help else "Bạn đang cầm lái.")
  print("P09_STARS ",friend_help)

func guide():
 if paused or solving or zoom_time>0. or touch_delay>0.:return
 if stage==0:
  if not noticed:
   noticed=true
   note("Lá quăn và khô giòn. Dưới rễ cây có tiếng ai gọi!")
   save_game()
   print("P09_DRY")
  else:change_size(1)
  return
 if stage==4 and size_id==0:
  if sprout<WAIT:
   note("Chờ chồi bung nở trên chính cành cây này.")
   return
  stage=5
  save_game()
  show_menu()
  print("P09_DONE ",points_count())
  return
 if walking:
  reset_input()
  return
 if not near():
  walking=true
  hint_time=0.
  friend_help=false
  print("P09_GUIDE ",stage," ",target())
  return
 if stage==3:
  progress=target()
  if cleared==3:
   if absf(lateral)>.01 or turn_cam>.018:
    walking=true
    return
   change_size(1)
   return
  reset_input()
  solving=true
  board.start(cleared,angles)
  tuned()
  refresh(false)
  return
 if absf(trail-target())>.001 or absf(side)>.001:
  walking=true
  return
 if stage==1:
  note(["Chưa có giọt nào về làng từ sáng. Mình cùng tìm nhé!","Sương vẫn đọng ở đây. Rễ chưa hề cạn nước.","Một lớp nhựa khô bịt kín lối đi. Lên tàu với mình!"][found],7.)
  found+=1
  if found==3:stage=2
  save_game()
  print("P09_CLUE ",found)
 elif stage==2:change_size(2)
 elif stage==4:
  if turn_cam>.018:walking=true
  else:change_size(0)

func tuned():
 angles=board.turns.duplicate()
 save_game()

func close_board():
 solving=false
 board.hide()
 save_game()
 refresh(false)
 print("P09_CLOSE")

func unlock():
 solving=false
 angles=[]
 cleared+=1
 touch_delay=.24
 note(["Giọt nước đầu tiên! Mở tiếp van ở Vòm Lục Bảo.","Chỉ còn một nút nhựa khô ở Tim Mạch.","Nước đã thông! Về bến để tưới chồi trong 12 giây."][cleared-1])
 save_game()
 refresh(false)
 print("P09_CLEAR ",cleared)

func points_count():
 var count=0
 for i in 6:count+=(points>>i)&1
 return count

func advance(dt,motion):
 elapsed+=dt
 touch_delay=maxf(0.,touch_delay-dt)
 hint_time=maxf(0.,hint_time-dt)
 popup=maxf(0.,popup-dt)
 if solving:return
 if stage==4:
  sprout=minf(sprout+dt,WAIT)
  if not seen_full and sprout>=WAIT:
   seen_full=true
   save_game()
   print("P09_BUD")
   if size_id==0:print("P09_CANOPY")
 if zoom_time>0.:
  var before=zoom_time
  zoom_time=maxf(0.,zoom_time-dt)
  factor=units(from_size)*pow(units(next_size)/units(from_size),smoothstep(0.,2.,2.-zoom_time))
  if before>1. and zoom_time<=1.:print("P09_HALF ",from_size," ",next_size)
  if zoom_time==0.:
   size_id=next_size
   factor=units(size_id)
   if size_id==2:stage=3
   elif size_id==1:
    if stage==0:
     stage=1
     note("Đi theo những đốm sáng tới chỗ Nhiên nhé.")
    else:
     stage=4
     note("Làng đã sáng đèn! Sau 12 giây, cành vú sữa sẽ ra chồi.",7.)
   else:hero.rotation.y=0.
   save_game()
   print("P09_SIZE ",size_id," ",stage)
   if size_id==0 and seen_full:print("P09_CANOPY")
  return
 if size_id==0:
  hero.animate(dt,Vector3.ZERO,true)
  return
 var manual=motion.length_squared()>.012
 if manual:
  walking=false
  friend_help=false
 if not manual and was_manual:save_game()
 was_manual=manual
 var returning=(stage==3 and cleared==3) or stage==4
 var here=progress if stage==3 else trail
 var turning=walking and returning and here>9.
 turn_cam=move_toward(turn_cam,1. if turning else 0.,dt*1.27)
 var travel=walking and (not returning or turn_cam>.98 or here<=9.)
 var at_goal=false
 if stage==3:
  var limit=Fleet.STOPS[cleared] if cleared<3 else 96.
  var last=lateral
  var velocity=12.5 if cleared<3 else 16.
  if travel:
   progress=move_toward(progress,target(),dt*velocity)
   var aim=0.
   if friend_help:
    for i in 6:
     var p=Fleet.speck(i)
     if (points&(1<<i))==0 and absf(p.z+progress)<6.1:
      aim=p.x-Fleet.axis(-p.z).x
      break
   lateral=move_toward(lateral,aim,dt*9.)
  elif manual:
   progress=clampf(progress-motion.y*dt*velocity,0.,limit)
   lateral=clampf(lateral+motion.x*dt*8.4,-3.32,3.32)
  helm=lerpf(helm,clampf((last-lateral)/maxf(.001,dt*7.),-1.,1.),1.-exp(-dt*9.))
  if cleared<3:
   for i in 6:
    if (points&(1<<i))!=0:continue
    if (Fleet.axis(progress)+Vector3.RIGHT*lateral).distance_to(Fleet.speck(i))<1.11:
     points|=(1<<i)
     popup=1.
     save_game()
     print("P09_PICK ",i)
  at_goal=is_equal_approx(progress,target()) and is_zero_approx(lateral)
 else:
  var old=Land.track(trail)+Vector3.RIGHT*side
  if travel:
   trail=move_toward(trail,target(),dt*(10. if returning else 5.44))
   side=move_toward(side,0.,dt*5.6)
  elif manual:
   var change=motion.rotated(-yaw)*dt*5.44
   trail=clampf(trail-change.y,0.,64.)
   side=clampf(side+change.x,-2.74,2.74)
  var delta=Land.track(trail)+Vector3.RIGHT*side-old
  vel=delta/maxf(.0001,dt)
  hero.animate(dt,vel,true)
  at_goal=is_equal_approx(trail,target()) and is_zero_approx(side)
 if walking and at_goal and turn_cam==0.:
  reset_input()
  save_game()
  print("P09_AT ",stage," ",int(target()))
 cycling+=dt
 if cycling>2.4 and (walking or manual or (stage==4 and not seen_full)):
  cycling=0.
  save_game()

func refresh(snap,dt=0.):
 var speed=1. if snap else 1.-exp(-dt*9.)
 var big=clampf(log(factor)/log(100.),0.,1.)
 var small=clampf(log(factor)/log(Fleet.U),0.,1.)
 var avatar=Land.track(trail)+Vector3.RIGHT*side
 var f=grove.cells
 grove.home.visible=small<.69
 grove.bark.visible=small<.69 and factor<32.
 f.visible=small>.01 or trail>56.
 hero.scale=Vector3.ONE*factor
 hero.position=avatar
 hero.visible=size_id!=2 or (zoom_time>0. and small<.95)
 if f.visible:
  f.sail(elapsed,0. if snap else dt,progress,lateral,helm,points,cleared,walking or was_manual)
  f.ship.visible=small>.87
  f.ship.rotation.y+=smoothstep(0.,1.,turn_cam)*PI
 if env:
  env.fog_light_color=Color("addbd1").lerp(Color("0a3342"),small)
  env.background_color=Color("fff3bd").lerp(Color("0b4856"),small)
  env.fog_density=lerpf(.018,.034,small)/factor
  daylight.shadow_enabled=small<.5
  daylight.directional_shadow_max_distance=18.*factor
 var growth=.84*smoothstep(0.,6.,sprout)+.16*smoothstep(WAIT-1.5,WAIT,sprout)
 grove.life(elapsed,dt,growth,target(),size_id==0)
 grove.spark.visible=not near()
 if size_id==1:
  var nia=grove.nih
  if found>0:
   var goal=avatar+Vector3(-1.56,0,-.61)
   if absf(trail-Land.TRAIL[2])<6. or stage==4:goal.x=avatar.x+1.56
   goal.x=clampf(goal.x,Land.track(trail).x-2.86,Land.track(trail).x+2.86)
   nia.position=nia.position.lerp(goal,speed*.7 if not snap else 1.)
  if dt>0.:nia.animate(dt,vel,true)
  if vel.length()<.1:
   nia.rotation.y=lerp_angle(nia.rotation.y,PI,speed)
   nia.parts[-1][3].rotation.z=-2.26-.42*sin(elapsed*5.)
 orbit=lerp_angle(orbit,yaw,speed)
 tilt=lerpf(tilt,pitch,speed)
 var follow=lerpf(.215,0.,big)+.055*small
 var angle=tilt+follow
 var bearing=orbit+smoothstep(0.,1.,turn_cam)*PI
 var arm=Vector3(0,sin(angle),cos(angle)).rotated(Vector3.UP,bearing)
 dist=lerpf(dist,8.4 if far_view else 5.1,speed)
 var focus=avatar+Vector3(.54*big,1.29+.052*big,0.)*factor
 var subject=Land.DOCK+(Fleet.axis(progress)+Vector3(lateral,.44,0.))*Fleet.U
 focus=focus.lerp(subject,smoothstep(.74,1.,small))
 var radius=lerpf(dist,dist*.639,big)+2.83*small
 camera.near=.025*factor
 camera.far=clampf(factor*94.,2.35,5800.)
 camera.position=focus+arm*radius*factor
 camera.look_at(focus,Vector3.UP)
 alt.visible=not paused and zoom_time==0. and not solving and ((stage==0 and not noticed) or (stage==3 and cleared<3 and not near()))
 action.visible=not paused and zoom_time==0. and not solving
 pad.visible=not paused and size_id!=0 and zoom_time==0. and not solving
 cam_btn.visible=not paused and not solving and zoom_time==0.
 rest.visible=not paused and not solving
 status.text="P09    /    "+["CỠ NGƯỜI","TÍ HON   ·   1/100","VI MÔ   ·   1/4.000"][size_id]
 title.text="Vì sao cổ thụ héo?"
 hint.text="Chọn cành cần kiểm tra."
 alt.text="Lá xanh"
 action.text="Lá vàng"
 if stage==0 and noticed:
  title.text="Cành vú sữa"
  hint.text="Xuống gặp Nhiên dưới gốc."
  action.text="Thu nhỏ"
 if stage in [1,2,3] or (stage==4 and size_id==1):
  var meters=ceili(absf((progress if stage==3 else trail)-target()))
  var ready=near()
  if stage in [1,2]:
   title.text=["Gặp Nhiên","Giọt sương","Vết nhựa khô","Bến dưới rễ"][found]
   hint.text="Dấu vết   •   %d / 2"%maxi(0,found-1) if found<3 else "Đủ hai dấu. Tàu đang đợi!"
   action.text=["Trò chuyện","Soi giọt nước","Xem vết nứt","Vào vi mô"][found] if ready else "Đi tới  ·  %d"%meters
  elif stage==3:
   title.text=Fleet.NAMES[cleared] if cleared<3 else "Về lại bến"
   hint.text="Mở van   •   %d / 3"%cleared if cleared<3 else "Lối về đã thông."
   alt.text="Tự lái" if friend_help else "Bám sao"
   action.text=("Mở van" if cleared<3 else "Rời tàu") if ready else (("Bay tới" if cleared<3 else "Về bến")+"  ·  %d"%meters)
   if solving:hint.text="Khớp hai đầu ống màu ngọc."
  else:
   title.text="Nước về làng"
   hint.text="Chồi nở sau %d giây"%ceili(WAIT-sprout) if sprout<WAIT else "Về xem cành đã hồi sinh!"
   action.text="Lớn lên" if ready else "Về gốc  ·  %d"%meters
  if walking:action.text="Dừng lại"
 if stage==4 and size_id==0:
  title.text="Một mầm xanh"
  hint.text="Chồi nở sau %d giây"%ceili(WAIT-sprout) if sprout<WAIT else "Xem chồi để nhận Kính mạch."
  action.text="Chờ chồi nở" if sprout<WAIT else "Xem chồi"
 if zoom_time>0.:
  title.text="Đang thu nhỏ…" if next_size>from_size else "Đang lớn lên…"
  hint.text="Mắt kính   •   1/%s"%str(roundi(100./factor))
 if not valid:hint.text="Máy chưa cho phép lưu."
 card.queue_redraw()

func draw_card():
 if paused or solving or zoom_time>0.:return
 var x=card.size.x*.5
 var y=card.size.y-192.
 if stage==3 and card.size.x>1160.:
  Art.tile(card,Rect2(x-128,30,256,60),"113339f7",27,"d7a961")
  for i in 6:
   var p=Vector2(x-94+i*38,60.)
   Art.glyph(card,"star",p,29,"fffacc" if points&(1<<i) else "658c86","ffca57" if points&(1<<i) else "4b736e")
  if popup>0.:
   Art.label(card,"+ 1 sao mạch",x-113,116,226,24,"ffdc73",true,true)
 if hint_time>0.:
  var speaker="NHIÊN   •   LÀNG DƯỚI RỄ" if stage!=3 else "ĐOM ĐÓM   •   ĐỘI DẪN ĐƯỜNG"
  if stage==0:speaker="NHẬT KÝ   •   VÚ SỮA"
  var w=clampf(card.size.x-668.,456.,738.)
  Art.tile(card,Rect2(x-w*.5,y-62,w,96),"0e3436f5",23,"ffcc75")
  Art.label(card,speaker,x-w*.5+16,y-33,w-32,19,"ffd579",true,true)
  Art.label(card,advice,x-w*.5+16,y+5,w-32,23,"fdf5d6",false,true)
