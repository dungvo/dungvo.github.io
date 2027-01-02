extends "res://grove_light.gd"
# A controlled prologue in Journey. All quest changes require deliberate input.
signal progress(n)
signal depart(choice)
const Ink=preload("res://ink.gd")
const Passage=preload("res://root_walk.gd")
var trail=[]
var guided=false
var in_hollow=false

func lamp_hook():return Vector3(.73,1.19,-1.80)

func can_walk(q):
 if stage==LIT and q.y<=Passage.MOUTH:return Passage.allows(q)
 if stage==LIT and q.y< -1.1 and abs(q.x)<=Passage.GATE:return true
 return super.can_walk(q)

const LAMP_REACH=.61
const START=Vector2(0,236)
const DROP=Vector2(0,3.48)
const STUDY=0
const LENS=1
const BANK=2
const CARRY=3
const LIT=4
var room=preload("res://study.gd").new()
var resume_page=-1
var can_import=false
var resume_step=0
var storage_error=false
var resizing=false
var zoom_time=0.
var ratio=1.
var opening=true
var moving_out=false
var task
var help
var use
var replay_btn
var alt
var more
var hud_layer=CanvasLayer.new()
var panel=PanelContainer.new()
var pad=Control.new()
var previous=""
var note=""
var timer=0.
var near_now=false
var last_move=false
var near_meshes=[]
var slow=0
var initial_scale=1.
var beacon
var prism
var returned=false

func _ready():
 super._ready()
 # The lamp at the rim must never be clipped by the carved tree shader.
 lamp.material_override=lamp.material_override.duplicate()
 trail=Passage.build(art,self)
 initial_scale=get_viewport().scaling_3d_scale
 for item in get_children():
  if item is MeshInstance3D and item not in [light,lamp,tracks]:near_meshes.append(item)
 add_child(room)
 room.scale=Vector3.ONE*100.
 art.oval(Vector3.ZERO,Vector3(.083,.128,.083),0xffb52e)
 prism=art.flush(hero,2)
 prism.position=Vector3(.194,.47,-.134)
 prism.scale=Vector3.ONE*.51
 art.oval(Vector3.ZERO,Vector3(.068,.092,.068),0xfff6a3)
 beacon=art.flush(self,2)
 glow(beacon,Vector3.ZERO,.62)
 # Droplets and a curled leaf frame the far end of the bridge.
 for side in [-1,1]:
  var at=Vector3(side*.95,.14,-.46)
  art.leaf(at,Vector3(.42*side,.38,.19),.20,0x94c247)
  for i in 3:
   art.oval(at+Vector3(side*(.14+i*.08),.25+i*.053,.095),Vector3.ONE*(.055-.01*i),0xc0f2e5)
 art.flush(self)
 restore_point(0)
 controls()
 draw_state()

func ui():
 pass # The trial's free pickup and overlay are replaced by the quest controls.

func chip(label,fn,w,gold=false):
 var b=Button.new()
 b.text=label
 b.custom_minimum_size=Vector2(w,76)
 b.size=b.custom_minimum_size
 b.focus_mode=Control.FOCUS_NONE
 b.add_theme_font_override("font",Ink.font(true))
 b.add_theme_font_size_override("font_size",25)
 for state in ["normal","pressed","hover","disabled"]:
  var bg="ffca60" if gold else "103831ed"
  if state=="pressed":bg="fff0a9" if gold else "356853"
  b.add_theme_stylebox_override(state,Ink.panel(bg,"fee29d" if gold else "589075",24,9))
  b.add_theme_color_override("font_color" if state=="normal" else "font_"+state+"_color",Color("153932" if gold else "fff3cc"))
 b.pressed.connect(fn)
 hud_layer.add_child(b)
 return b

func line(parent,size,colour,bold):
 var l=Label.new()
 l.add_theme_font_override("font",Ink.font(bold))
 l.add_theme_font_size_override("font_size",size)
 l.add_theme_color_override("font_color",Color(colour))
 l.mouse_filter=Control.MOUSE_FILTER_IGNORE
 parent.add_child(l)
 return l

func controls():
 hud_layer.name="CanvasLayer"
 pad.name="Pad"
 add_child(hud_layer)
 hud_layer.add_child(panel)
 panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
 panel.add_theme_stylebox_override("panel",Ink.panel("0c3232ee","518a70",24,18))
 var box=VBoxContainer.new()
 box.mouse_filter=Control.MOUSE_FILTER_IGNORE
 panel.add_child(box)
 hud.free()
 hud=line(box,21,"ffcf73",true)
 task=line(box,31,"fff3cd",true)
 help=line(box,24,"dcf7df",false)
 use=chip("",act,317,true)
 replay_btn=chip("Chơi lại",reset,177)
 alt=chip("",secondary,246)
 more=chip("Xem gần",look_closer,177)
 mode_button.free()
 mode_button=chip("Đổi mẫu",switch_model,177)
 hud_layer.add_child(pad)
 pad.mouse_filter=Control.MOUSE_FILTER_IGNORE
 pad.draw.connect(func():
  pad.draw_circle(Vector2.ZERO,77,Color("1036359c"))
  pad.draw_arc(Vector2.ZERO,74,0,TAU,48,Color("fff2c0be"),3,true)
  pad.draw_circle(stick*44,29,Color("fff0c9"))
  pad.draw_string(Ink.font(true),Vector2(-68,108),"DI CHUYỂN",HORIZONTAL_ALIGNMENT_CENTER,136,19,Color("fff4ce")))
 get_viewport().size_changed.connect(layout)
 layout()

func layout():
 var v=get_viewport().get_visible_rect().size
 var side=maxf(38.,v.x*.046)
 panel.position=Vector2(side,28)
 pad.position=Vector2(side+91,v.y-150)
 use.position=v-Vector2(side+317,125)
 alt.position=v-Vector2(side+246,219)
 replay_btn.position=Vector2(v.x-side-177,28)
 more.position=Vector2(v.x-side-177,118)
 mode_button.position=Vector2(v.x-side-177,208)

func look_closer():
 close_up=not close_up
 more.text="Toàn cảnh" if close_up else "Xem gần"

func switch_model():
 super.switch_model()
 mode_button.text="Đổi mẫu"

func restore_point(n):
 guided=false
 in_hollow=false
 stage=n
 ratio=1. if stage< BANK else 0.
 pos=[START,DROP,DROP,Vector2(0,2.53),LAMP][stage]
 hero.rotation.y=PI
 clock=0.
 stride=0.
 gait=0.
 resizing=false
 returned=false
 release_pad()
 timer=0.
 previous=""
 render_player(0.,Vector2.ZERO)
 print("S01_STEP ",stage," at ",pos)

func reset():
 if moving_out:return
 opening=false
 if close_up:look_closer()
 restore_point(0)
 progress.emit(0)
 draw_state()
 print("S01_REPLAY")

func release_pad():
 guided=false
 drag=-1
 stick=Vector2.ZERO

func _notification(what):
 if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]:release_pad()

func _input(event):
 if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and not event.pressed and drag==-2:release_pad()
 if event is InputEventScreenTouch and not event.pressed and event.index==drag:release_pad()

func _unhandled_input(event):
 if moving_out:return
 if event is InputEventKey and event.pressed and not event.echo:
  match event.keycode:
   KEY_E,KEY_SPACE,KEY_ENTER:act()
   KEY_R:reset()
   KEY_C:switch_model()
   KEY_V:look_closer()
   KEY_G:secondary()
 elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed and drag==-1 and not opening and event.position.distance_to(pad.position)<92.:
  drag=-2
  origin=event.position
 elif event is InputEventMouseMotion and drag==-2:
  stick=((event.position-origin)/65.).limit_length()
 elif event is InputEventScreenTouch and event.pressed and drag==-1 and event.position.x<get_viewport().get_visible_rect().size.x*.62:
  drag=event.index
  origin=event.position
 elif event is InputEventScreenDrag and event.index==drag:
  stick=((event.position-origin)/65.).limit_length()

func warn_player(s):
 note=s
 timer=2.
 draw_state()
 print("S01_HINT ",s)

func exit_to(choice):
 moving_out=true
 release_pad()
 depart.emit(choice)

func import_failed():
 moving_out=false
 can_import=false
 warn_player("Không đọc được bản cũ. Hãy bắt đầu ở đây.")

func secondary():
 if resizing or moving_out:return
 if opening:
  if resume_page>=0 or resume_step>0:reset()
  elif can_import:exit_to("old")
 elif stage==BANK:
  if pos.distance_to(DROP)>.74:
   warn_player("Quay lại vòng sáng ở đầu đường để lớn lên.")
   return
  change_size(true)

func change_size(growing):
 resizing=true
 returned=growing
 zoom_time=0.
 timer=0.
 release_pad()
 print("S01_ZOOM ",growing," ",pos)

func ready_to_use():
 match stage:
  STUDY,LENS:return pos.distance_to(DROP)<43.
  BANK:return pos.distance_to(SPARK)<.87
  CARRY:return pos.distance_to(LAMP)<LAMP_REACH
  LIT:return pos.distance_to(LAMP)<LAMP_REACH or (pos.y<-.55 and abs(pos.x)<.74)
 return false

func act():
 if moving_out or resizing:return
 if opening:
  opening=false
  if resume_page>=0:
   exit_to("continue")
   return
  restore_point(resume_step)
  progress.emit(stage)
  draw_state()
  print("S01_BEGIN")
  return
 if not ready_to_use():
  warn_player(direction())
  return
 timer=0.
 match stage:
  STUDY:
   stage=LENS
   print("S01_LENS")
  LENS:
   change_size(false)
   return
  BANK:
   stage=CARRY
   print("S01_PICKUP")
  CARRY:
   stage=LIT
   print("S01_LAMP")
  LIT:
   guided=not guided
   draw_state()
   return
 progress.emit(stage)
 draw_state()
 print("S01_STEP ",stage," at ",pos)

func direction():
 if stage< BANK:
  if abs(pos.x)>29.:return "Đi sang trái về phía sổ." if pos.x>0 else "Đi sang phải về phía sổ."
  return "Đi thẳng tới vòng sáng bên cuốn sổ."
 if stage==BANK:
  if pos.y<2.:return "Quay lại đầu cầu, tìm đốm vàng bên trái."
  if pos.x>.15:return "Sang trái một chút, tới đốm vàng."
  if pos.x< -1.:return "Sang phải về phía đốm vàng."
  return "Đi tới đốm vàng bên trái đầu cầu."
 if abs(pos.x)>.42:return "Đi sang trái, về giữa cầu." if pos.x>0 else "Đi sang phải, về giữa cầu."
 return "Đi thẳng qua cầu tới đèn dưới mái rễ."

func draw_state():
 var ok=ready_to_use()
 if near_now!=ok:
  near_now=ok
  print("S01_RANGE ",stage," ",ok)
 var info=direction() if not ok else ["Nhặt Lăng Kính cạnh nhật ký của ông.","Soi giọt sương để nghe lời nhắn của Mộc.","Mộc gọi từ bờ bên kia. Đem ánh sáng tới đó!","Đặt đốm sáng vào đèn để Mộc thấy đường.","Mộc đã thấy lối. Ai bỏ quên đèn tay ngoài kia?"][stage]
 if stage==CARRY and not ok and pos.y>1.9:info="Đã có đốm sáng. Mang qua cầu thắp đèn."
 var state=str([guided,in_hollow,ok,info,stage,opening,resizing,timer>0.,note,storage_error,can_import])
 if state==previous:return
 previous=state
 hud.text="SAU MƯA    /    "+("PHÒNG CỦA ÔNG" if stage<BANK else "HIÊN NHÀ   •   1/100")+"      "+str(stage)+" / 4"
 task.text=["Chiếc lá đang héo","Có tiếng gọi trong lá","“Đèn tắt rồi, giúp mình với!”","Thắp đèn cho Mộc","Đèn cửa hang đã sáng"][stage]
 help.text=info
 use.text="E   "+["Lấy Lăng Kính","Thu nhỏ","Đón đốm sáng","Châm đèn","Theo dấu chân"][stage] if ok else "E   Chỉ đường"
 if stage==STUDY and not ok and not opening and abs(pos.x)<29.:help.text="WASD hoặc kéo bên trái • Đi tới sổ"
 if stage==LIT:
  task.text="Trong lòng rễ khế" if in_hollow else "Đèn cửa hang đã sáng"
  help.text="Đi tiếp tới hiên • Lùi để về cầu" if in_hollow else "Đi vào hốc cây theo dấu chân vàng."
  if not ok:help.text=direction()
  use.text="E   Dừng lại" if guided else ("E   Theo dấu chân" if ok else "E   Chỉ đường")
 if opening:
  hud.text="LITTLE REALMS    /    MỞ ĐẦU"
  task.text="Tiếng gọi sau mưa"
  help.text="Lá héo rơi trên sàn. Có ánh sáng bên sổ ông."
  use.text="E   Vào phòng" if resume_page<0 and resume_step==0 else "E   Tiếp tục"
  if resume_page>=0:use.text+=" P%02d"%resume_page
 if resizing:
  use.text="Đang đổi cỡ…"
  help.text="Lăng Kính đang bắt tín hiệu từ chiếc lá."
 if timer>0. and not ok:help.text=note
 if storage_error:hud.text+="  •  Chưa lưu được"
 use.disabled=resizing
 alt.visible=(opening and (can_import or resume_page>=0 or resume_step>0)) or (not opening and stage==BANK and not resizing)
 alt.text=("Chơi lại mở đầu" if resume_page>=0 or resume_step>0 else "Dùng bản lưu cũ") if opening else "G   Lớn lên"
 replay_btn.visible=not opening
 more.visible=stage>=BANK and not resizing
 mode_button.visible=more.visible
 pad.visible=not opening
 panel.reset_size()
 room.lens.visible=stage==STUDY
 lamp.visible=stage==LIT
 tracks.visible=stage==LIT
 light.visible=stage in [BANK,CARRY]
 prism.visible=stage>=LENS

func render_player(dt,motion):
 var factor=pow(100.,ratio)
 var scale_y=art.floor_at(pos.x,pos.y) if ratio<1. else 0.
 var base=Vector3(pos.x,scale_y,pos.y)
 if ratio==0.:
  update_pose(dt,motion)
 else:
  # Sample gait on a flat floor in character units before applying the zoom.
  var world=pos
  pos=DROP
  update_pose(dt,motion)
  pos=world
  hero.position=base+Vector3.UP*(hero.position.y-.115)*factor
  shadow.position=base+Vector3.UP*.023*factor
  cam.position=base+Vector3(0,2.29+.14*ratio,3.51-.93*ratio)*factor
  cam.look_at(base+Vector3(0,.74-.22*ratio,-1.21+.45*ratio)*factor)
 cam.near=.032*factor
 cam.far=maxf(26.,factor*12.)
 room.visible=ratio>.06
 for mesh in near_meshes:mesh.visible=ratio<.83
 hero.scale=Vector3.ONE*factor
 shadow.scale=Vector3(1,.65,1)*factor
 beacon.visible=stage<BANK and ratio>.5
 beacon.position=Vector3(-34,25+4*sin(clock*2.6),8)
 beacon.scale=Vector3.ONE*80.
 room.shine.position.y=.006*sin(clock*2.)
 if stage==BANK:light.position=Vector3(SPARK.x,.59+.075*sin(clock*3.),SPARK.y)
 for part in trail:part.visible=stage==LIT
 dim_lamp.visible=stage!=LIT and ratio<.83
 if stage==LIT:
  lamp.get_child(0).modulate.a=.91+.075*sin(clock*3.)
  trail[1].position.y=.08*sin(clock*1.6)
  trail[1].position.x=.054*sin(clock*1.2)
  var depth=smoothstep(.88,3.78,-pos.y)
  var anchor=Vector3(pos.x*.72,.115,pos.y)
  var eye=anchor+Vector3(-anchor.x*.68,1.22-.13*zoom_factor,2.33-.30*zoom_factor)
  var focus=anchor+Vector3(0,.58,-1.12)
  cam.position=cam.position.lerp(eye,depth)
  cam.quaternion=cam.quaternion.slerp(Basis.looking_at(focus-eye).get_rotation_quaternion(),depth)
  cam.fov=lerpf(cam.fov,54.-3.*zoom_factor,depth)

func advance(move,dt):
 var before=pos
 if resizing:
  zoom_time=minf(2.,zoom_time+dt)
  if zoom_time<.32:
   pos=pos.move_toward(DROP,dt*148.)
  else:
   pos=DROP
   var u=smoothstep(.32,2.,zoom_time)
   ratio=u if returned else 1.-u
  if zoom_time>=2.:
   resizing=false
   stage=LENS if returned else BANK
   progress.emit(stage)
   print("S01_STEP ",stage," at ",pos)
 elif not opening and not moving_out:
  if stage<BANK:
   pos=(pos+move*dt*122.).clamp(Vector2(-78,3.48),Vector2(78,270))
   var max_x=clampf(pos.y*.61+24.,26.,78.)
   pos.x=clampf(pos.x,-max_x,max_x)
  else:
   if guided:
    if move.length()>.1:guided=false
    else:move=Vector2(-sign(pos.x),0) if abs(pos.x)>.045 else Vector2.UP
   var q=move*dt*1.27
   var x=pos+Vector2(q.x,0)
   if can_walk(x):pos=x
   var y=pos+Vector2(0,q.y)
   if stage==LIT and pos.y<=Passage.MOUTH and q.y>0.:
    # Slide along the narrowing wall rather than catching a shoulder on the rim.
    var width=Passage.width_at(y.y)
    y.x=clampf(y.x,-width,width)
   if can_walk(y) and (stage!=BANK or y.y>=2.28):pos=y
   if stage==LIT:
    if (pos.y< -2.2)!=in_hollow:
     in_hollow=not in_hollow
     print("S01_INSIDE " if in_hollow else "S01_OUTSIDE ",pos)
    if pos.y<=Passage.EXIT and q.y<0.:exit_to("p00")
   if stage==BANK and pos.y<=2.32 and move.y<0. and timer<=0. and ready_to_use():warn_player("Đón đốm sáng trước khi qua cầu.")
 var motion=pos-before
 stride+=motion.length()*TAU/(.62*pow(100.,ratio))
 travelled+=motion.length()
 if motion.length()>.00001 and not last_move:print("S01_MOVE ",stage)
 last_move=motion.length()>.00001
 render_player(dt,motion)

func _exit_tree():
 if is_inside_tree():get_viewport().scaling_3d_scale=initial_scale

func _process(dt):
 if OS.has_feature("web") and slow<12:
  slow=clampi(slow+(1 if dt>.060 else -1),0,12)
  if slow==12:
   get_viewport().scaling_3d_scale=minf(initial_scale,.68)
   print("S01_ADAPT")
 timer=maxf(0.,timer-dt)
 super._process(dt)
 draw_state()
