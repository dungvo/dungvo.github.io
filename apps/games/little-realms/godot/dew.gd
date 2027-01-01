extends Node3D
const FieldUI=preload("res://field_ui.gd")
const Grove=preload("res://grove.gd")
const BANK=preload("res://scout.res")
const LABELS=["Dấu chân đầu tiên","Dấu chân thứ hai","Dấu chân cuối","Đèn của Mộc","Trở về hiên","Đã trao đèn"]
const CLUES=["Tìm vòng sáng trên đường đất.","Mũi chân hướng về luống hoa.","Lần theo vệt bùn dưới tán nấm.","Có ánh đèn sau bụi cỏ.","Mang đèn về hiên gỗ.","Mộc đã tìm được đường về."]
var hero=preload("res://explorer.gd").new()
var grove=Grove.new()
var camera=Camera3D.new()
var journey=null
var stage=0
var yaw=0.
var wrong=false
var orbit=0.
var tilt=.30
var pitch=.30
var dist=7.4
var far_view=false
var vel=Vector3.ZERO
var walking=false
var paused=false
var elapsed=0.
var hint_time=0.
var valid=true
var stick=Vector2.ZERO
var origin=Vector2.ZERO
var finger=-1
var look_id=-1
var drag=false
var hud=CanvasLayer.new()
var title=Label.new()
var hint=Label.new()
var status=Label.new()
var action=Button.new()
var cam_btn=Button.new()
var rest=Button.new()
var pad=Control.new()
var modal=PanelContainer.new()
var letter=Label.new()
var menu=Button.new()
var path="user://lr-p00-r1.cfg"
var dry=false
var slow_frames=0

func _ready():
 var bank={}
 for id in BANK.get_item_list():bank[BANK.get_item_name(id)]=BANK.get_item_mesh(id)
 var env=WorldEnvironment.new()
 var e=Environment.new()
 env.environment=e
 e.background_mode=Environment.BG_COLOR
 e.background_color=Color("ffe9b6")
 e.fog_enabled=true
 e.fog_density=.016
 e.fog_light_color=Color("9bc4b1")
 e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 e.ambient_light_color=Color("e4f2fc")
 e.ambient_light_energy=.40
 add_child(env)
 var sun=DirectionalLight3D.new()
 sun.rotation_degrees=Vector3(-42,44,0)
 sun.light_color=Color("fff0c4")
 sun.light_energy=.76
 sun.shadow_enabled=true
 sun.directional_shadow_max_distance=28.
 sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
 add_child(sun)
 add_child(grove)
 grove.setup(bank)
 add_child(hero)
 hero.assemble(bank)
 camera.fov=55
 camera.near=.08
 camera.far=105
 add_child(camera)
 camera.current=true
 interface_ui()
 FieldUI.new().attach(self)
 dry=journey==null and "--test" in OS.get_cmdline_user_args()
 if not dry:restore()
 refresh(true)
 if stage==5:show_menu()
 if dry:call_deferred("test_run")
 elif OS.has_feature("web"):
  await RenderingServer.frame_post_draw
  if is_instance_valid(hero.body) and grove.pads.size()==3:print("P00_RENDERED ",stage)

func box(c,margin=16):
 var style=StyleBoxFlat.new()
 style.bg_color=Color(c)
 style.set_corner_radius_all(20)
 style.set_content_margin_all(margin)
 return style

func button(parent,b,txt,fn,gold=false):
 b.text=txt
 b.focus_mode=Control.FOCUS_NONE
 b.custom_minimum_size=Vector2(104,68)
 b.add_theme_font_size_override("font_size",23)
 for state in ["normal","hover","pressed"]:
  b.add_theme_stylebox_override(state,box(("ffce74" if gold else "102d2cec") if state=="normal" else ("ffe5a1" if gold else "28554c")))
  b.add_theme_color_override("font_color" if state=="normal" else "font_"+state+"_color",Color("15332e" if gold else "fff7da"))
 b.pressed.connect(fn)
 parent.add_child(b)

func text_line(parent,l,size,color):
 l.add_theme_font_size_override("font_size",size)
 l.add_theme_color_override("font_color",Color(color))
 parent.add_child(l)

func interface_ui():
 add_child(hud)
 hud.add_child(pad)
 pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 pad.mouse_filter=Control.MOUSE_FILTER_IGNORE
 pad.draw.connect(draw_pad)
 # Persistent keyboard help; mouse drag rotates the view, not the touch stick.
 var controls=Label.new()
 hud.add_child(controls)
 controls.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
 controls.position+=Vector2(44,-43)
 controls.text="WASD / ↑ ↓ ← → : Đi   |   Kéo chuột: Nhìn"
 controls.add_theme_font_size_override("font_size",20)
 controls.add_theme_color_override("font_color",Color("fff8d8"))
 controls.add_theme_color_override("font_outline_color",Color("102b29"))
 controls.add_theme_constant_override("outline_size",8)
 controls.mouse_filter=Control.MOUSE_FILTER_IGNORE
 modal.visibility_changed.connect(func():controls.visible=not modal.visible)
 var pane=PanelContainer.new()
 hud.add_child(pane)
 pane.add_theme_stylebox_override("panel",box("102b29df",19))
 pane.position=Vector2(45,24)
 var col=VBoxContainer.new()
 pane.add_child(col)
 text_line(col,status,18,"ffd488")
 text_line(col,title,28,"fffce8")
 text_line(col,hint,20,"cfeada")
 var bar=HBoxContainer.new()
 hud.add_child(bar)
 bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
 bar.grow_horizontal=Control.GROW_DIRECTION_BEGIN
 bar.position+=Vector2(-45,24)
 bar.add_theme_constant_override("separation",12)
 button(bar,cam_btn,"Nhìn xa",zoom)
 button(bar,rest,"Dừng",show_menu)
 hud.add_child(action)
 action.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
 action.grow_horizontal=Control.GROW_DIRECTION_BEGIN
 action.grow_vertical=Control.GROW_DIRECTION_BEGIN
 action.position-=Vector2(51,46)
 action.custom_minimum_size=Vector2(228,78)
 button_style()
 hud.add_child(modal)
 modal.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
 modal.grow_horizontal=Control.GROW_DIRECTION_BOTH
 modal.grow_vertical=Control.GROW_DIRECTION_BOTH
 modal.add_theme_stylebox_override("panel",box("102d2cfc",32))
 var list=VBoxContainer.new()
 modal.add_child(list)
 list.add_theme_constant_override("separation",16)
 text_line(list,letter,25,"fff3d0")
 button(list,menu,"Tiếp tục",resume,true)
 var rescue=Button.new()
 button(list,rescue,"Về mốc gần nhất",checkpoint)
 rescue.name="Rescue"
 modal.hide()

func button_style():
 action.focus_mode=Control.FOCUS_NONE
 action.add_theme_font_size_override("font_size",25)
 for s in ["normal","hover","pressed"]:
  action.add_theme_stylebox_override(s,box("ffcf71" if s=="normal" else "ffe6a4"))
  action.add_theme_color_override("font_color" if s=="normal" else "font_"+s+"_color",Color("233c2c"))
 action.pressed.connect(guide)

func draw_pad():
 if paused:return
 var center=origin if finger>=0 else Vector2(151,pad.size.y-145)
 FieldUI.compass(pad,center,stick)

func reset_input():
 finger=-1
 look_id=-1
 drag=false
 stick=Vector2.ZERO
 walking=false
 vel=Vector3.ZERO
 pad.queue_redraw()

func show_menu():
 reset_input()
 paused=true
 modal.show()
 var done=stage==5
 letter.text="THƯ CỦA MỘC\n\n“Nhờ ánh đèn của bạn, mình đã tìm thấy\nlối về qua rừng cỏ. Hẹn gặp ở gốc cây!”\n\nĐã hoàn thành  •  Ba dấu chân sau mưa" if done else "BA DẤU CHÂN SAU MƯA   /   P00\n\nKéo bên trái để đi, vuốt bên phải để nhìn.\nWASD hoặc phím mũi tên để di chuyển.\nChọn Dẫn đường để tự đi từng chặng.\nDấu đã tìm thấy được lưu tự động."
 menu.text="Chơi lại" if done else "Tiếp tục"
 if journey:journey.prepare_menu(done)
 menu.get_parent().get_node("Rescue").visible=not done
 action.hide()
 rest.hide()
 cam_btn.hide()

func resume():
 if stage==5:
  stage=0
  hero.position=Vector3.ZERO
  yaw=0.
  pitch=.30
  hint_time=0.
  elapsed=0.
  save_game()
 paused=false
 modal.hide()
 action.show()
 rest.show()
 cam_btn.show()
 refresh(true)

func checkpoint():
 if stage==5:return
 reset_input()
 hero.position=Grove.point(Grove.PRINTS[stage-1] if stage else 0.)
 yaw=PI if stage==4 else 0.
 resume()
 save_game()

func zoom():
 far_view=not far_view
 print("P00_WIDE ",far_view)
 cam_btn.text="Nhìn gần" if far_view else "Nhìn xa"

func save_game():
 if dry:return
 var cfg=ConfigFile.new()
 cfg.set_value("trip","step",stage)
 cfg.set_value("trip","pos",hero.position)
 cfg.set_value("trip","yaw",yaw)
 cfg.set_value("trip","wide",far_view)
 if journey:
  valid=journey.record(cfg)
  return
 valid=cfg.save(path)==OK
 if OS.has_feature("web"):
  var host=JavaScriptBridge.get_interface("window")
  valid=host.saveDew(cfg.encode_to_text())

func restore():
 var cfg=ConfigFile.new()
 var stored=""
 if journey:
  stored=journey.snapshot()
  if stored=="":return
 elif OS.has_feature("web"):
  stored=JavaScriptBridge.get_interface("window").readDew()
 if stored!="":
  if cfg.parse(stored)!=OK:return
 elif cfg.load(path)!=OK:return
 stage=clampi(int(cfg.get_value("trip","step",0)),0,5)
 var at=cfg.get_value("trip","pos",Vector3.ZERO)
 if at is Vector3 and at.is_finite() and at.length()<180:hero.position=Vector3(at.x,0,at.z)
 yaw=float(cfg.get_value("trip","yaw",0.))
 if cfg.get_value("trip","wide",false):zoom()

func _notification(what):
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT or what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_WM_CLOSE_REQUEST:
  if is_node_ready():
   reset_input()
   save_game()

func guide():
 if paused:return
 walking=not walking
 hint_time=0.
 if walking:print("P00_GUIDE ",stage)

func look(delta):
 if delta.length_squared()<.1:return
 walking=false
 yaw-=delta.x*.004
 pitch=clampf(pitch+delta.y*.002,.12,.68)

func _unhandled_input(ev):
 if ev is InputEventKey and ev.pressed and not ev.echo:
  if paused and ev.keycode==KEY_ENTER:
   if journey and stage==5:journey.forward()
   else:resume()
   return
  if ev.keycode==KEY_ESCAPE:
   if not paused:show_menu()
   elif stage<5:resume()
   return
  if paused:return
  if ev.keycode==KEY_V:zoom()
  if ev.keycode==KEY_SPACE:guide()
 if paused:return
 if ev is InputEventScreenTouch:
  if ev.pressed:
   if ev.position.x<pad.size.x*.44 and finger<0:
    finger=ev.index
    origin=ev.position
    walking=false
   elif look_id<0:look_id=ev.index
  else:
   if ev.index==finger:
    finger=-1
    stick=Vector2.ZERO
   if ev.index==look_id:look_id=-1
  pad.queue_redraw()
 if ev is InputEventScreenDrag:
  if ev.index==finger:
   stick=((ev.position-origin)/72.).limit_length()
   pad.queue_redraw()
  elif ev.index==look_id:look(ev.relative)
 if ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_LEFT:
  drag=ev.pressed
 if ev is InputEventMouseMotion and drag and finger<0 and look_id<0:look(ev.relative)

func _input(ev):
 if ev is InputEventScreenTouch and not ev.pressed:
  if ev.index==finger:
   finger=-1
   stick=Vector2.ZERO
   pad.queue_redraw()
  if ev.index==look_id:look_id=-1
 if ev is InputEventMouseButton and not ev.pressed:drag=false

func _process(dt):
 if paused:return
 if OS.has_feature("web") and slow_frames<20:
  slow_frames=maxi(0,slow_frames+(1 if dt>.048 else -1))
  if slow_frames==20:
   get_viewport().scaling_3d_scale=.76
   print("P00_ADAPT")
 var delta=minf(dt,.55 if walking else .13)
 var motion=stick+Input.get_vector("ui_left","ui_right","ui_up","ui_down")
 motion+=Vector2(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W)))
 var steps=ceili(delta*35.)
 for i in steps:
  advance(delta/steps,motion.limit_length())
 refresh(false,delta)

func is_pool(p):
 return absf(p.x)>23. or p.z>14. or p.z< -129.

func advance(dt,motion):
 if stage>=5 or paused:return
 elapsed+=dt
 hint_time=maxf(0.,hint_time-dt)
 if motion.length()>.1:walking=false
 var target=Grove.point(Grove.PRINTS[stage])
 var dir=Vector3(motion.x,0,motion.y).rotated(Vector3.UP,yaw)
 if walking:
  var ahead=Grove.point(move_toward(hero.position.z,target.z,3.))
  dir=hero.position.direction_to(ahead)
  yaw=lerp_angle(yaw,atan2(-dir.x,-dir.z),1.-exp(-dt*4.2))
 var pace=2.05
 if journey:
  pace=8.3 if stage==4 else 6.2
  if hero.position.distance_to(target)<3.5:pace=3.4
 vel=vel.lerp(dir*(pace if walking else 3.9),1.-exp(-dt*11.))
 hero.position+=vel*dt
 if is_pool(hero.position):
  if journey:
   hero.position-=vel*dt
   journey.outside()
   return
  checkpoint()
  hint_time=0.
  return
 hero.animate(dt,vel,true)
 if hero.position.distance_to(target)<1.28:
  stage+=1
  walking=false
  vel=Vector3.ZERO
  wrong=false
  hint_time=2.1
  save_game()
  print("P00_STEP ",stage)
  if stage==5:show_menu()
 elif not walking and hint_time<=0.:
  for i in range(stage+1,4):
   if hero.position.distance_to(Grove.point(Grove.PRINTS[i]))<1.35:
    wrong=true
    hint_time=1.8

func refresh(snap,dt=0.):
 var f=1. if snap else 1.-exp(-dt*7.)
 dist=lerpf(dist,11.5 if far_view else 5.8,f)
 var focus=hero.position+Vector3.UP*1.57
 var follow=1. if snap else 1.-exp(-dt*13.)
 orbit=lerp_angle(orbit,yaw,follow)
 tilt=lerpf(tilt,pitch,follow)
 camera.position=focus+Vector3(0,sin(tilt),cos(tilt)).rotated(Vector3.UP,orbit)*dist
 camera.look_at(focus,Vector3.UP)
 grove.animate(elapsed,hero,stage)
 if journey:
  grove.light.visible=grove.lamp.position.distance_squared_to(hero.position)<484.
 status.text="P00 r1.1   /   SAU MƯA      •      %d / 3 DẤU"%mini(3,stage)
 title.text=LABELS[stage]
 hint.text=CLUES[stage]
 if hint_time>0.:
  hint.text="Hãy tìm dấu theo thứ tự." if wrong else ("Đã lấy đèn! Giờ về hiên." if stage==4 else "Đã ghi dấu · "+CLUES[stage])
 if not valid:hint.text="Máy chưa cho phép lưu tiến độ."
 if absf(hero.position.x)>19. or hero.position.z>10. or hero.position.z< -125.:hint.text="Đi tiếp để ra vườn ở hiên gỗ." if journey else "Nước sâu sẽ đưa bạn về mốc gần nhất."
 if stage<5:
  var target=Grove.point(Grove.PRINTS[stage])
  action.text=("Dừng đi" if walking else "Dẫn đường")+"  ·  "+str(ceili(hero.position.distance_to(target)))+" bước"

func test_run():
 set_process(false)
 path="user://p00-test-%d.cfg"%OS.get_process_id()
 dry=false
 guide()
 advance(.03,Vector2.RIGHT)
 assert(not walking)
 checkpoint()
 for i in 5:
  guide()
  for j in 6000:
   advance(1./60.,Vector2.ZERO)
   if stage!=i:break
  assert(stage==i+1)
  if i==1:
   var at=hero.position
   hero.position=Vector3.ZERO
   stage=0
   restore()
   assert(stage==2 and hero.position.distance_to(at)<.001)
  refresh(true)
 assert(paused and stage==5)
 restore()
 assert(stage==5)
 resume()
 assert(stage==0 and not paused and hero.position==Vector3.ZERO)
 dry=true
 DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
 print("PASS P00 movement, five legs, save, finish and replay")
 get_tree().quit()
