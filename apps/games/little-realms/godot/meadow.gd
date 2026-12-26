extends Node3D
const Field = preload("res://terrain.gd")
const Explorer = preload("res://explorer.gd")
const BANK = preload("res://scout.res")
const SAVE = "user://meadow.cfg"
const MODES = ["Gần","Vừa","Xa","Toàn cảnh"]
const DISTANCES = [4.65,7.35,11.6,17.0]
const ANGLES = [.185,.245,.31,.38]
const Trails=preload("res://trails.gd")
var trails=Trails.new()
var atlas=preload("res://atlas.gd").new()
var discovered=0
var destination=-1
var path=PackedVector2Array()
var feedback=""
var expires=0.
var field=Field.new()
var hero=Explorer.new()
var camera=Camera3D.new()
var sun=DirectionalLight3D.new()
var environment=Environment.new()
var meshes={}
var hud=CanvasLayer.new()
var info=Label.new()
var optics=HBoxContainer.new()
var height_button
var auto_button
var joy=Control.new()
var marker=MeshInstance3D.new()
var creatures=[]
var mode=1
var raised=true
var yaw=0.
var pitch_adjust=0.
var zoom=7.35
var elevation_angle=.385
var velocity=Vector3.ZERO
var airborne=0.
var elapsed=.72
var t=0.
var auto_walk=false
var next_station=0
var jump_requested=false
var stick=Vector2.ZERO
var stick_id=-1
var look_id=-1
var origin=Vector2.ZERO
var mouse_look=false
var saved_at=0.
var no_save=false
var store_path=SAVE
var camp=Vector3.ZERO
var camp_node=MeshInstance3D.new()

func _ready():
 no_save="--test" in OS.get_cmdline_user_args()
 for id in BANK.get_item_list():
  meshes[BANK.get_item_name(id)]=BANK.get_item_mesh(id)
 setup_sky()
 add_child(field)
 field.configure(meshes)
 field.clearance=Trails.clear_of_site
 add_child(trails)
 trails.setup(meshes)
 add_child(hero)
 hero.assemble(meshes)
 hero.position=Vector3(0,Field.elevation(0.,210.),210)
 camp=hero.position
 load_state()
 field.refresh(hero.position)
 camera.near=.065
 camera.far=495.
 camera.fov=67.
 add_child(camera)
 camera.current=true
 marker.mesh=meshes.gem
 add_child(marker)
 camp_node.mesh=meshes.trailCamp
 add_child(camp_node)
 for i in 8:
  var bug=MeshInstance3D.new()
  bug.mesh=meshes.insect
  add_child(bug)
  creatures.append(bug)
 make_ui()
 hud.add_child(atlas)
 atlas.setup(self)
 set_view(mode)
 zoom=DISTANCES[mode]
 update_camera(1.)
 update_scene(0.)
 if no_save:call_deferred("exercise")

func setup_sky():
 var world=WorldEnvironment.new()
 var sky=Sky.new()
 var sky_mat=ProceduralSkyMaterial.new()
 sky_mat.sky_top_color=Color("388dd3")
 sky_mat.sky_horizon_color=Color("ffebbc")
 sky_mat.ground_horizon_color=Color("d5dca1")
 sky_mat.ground_bottom_color=Color("738746")
 sky.sky_material=sky_mat
 environment.sky=sky
 environment.background_mode=Environment.BG_SKY
 environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 environment.ambient_light_color=Color("cadaee")
 environment.tonemap_mode=Environment.TONE_MAPPER_FILMIC
 environment.fog_enabled=true
 environment.fog_density=.006
 environment.fog_light_color=Color("c7dfda")
 environment.fog_sky_affect=.28
 world.environment=environment
 add_child(world)
 sun.shadow_enabled=true
 sun.directional_shadow_max_distance=48.
 sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
 sun.light_color=Color("fff1ce")
 add_child(sun)
 var hills=MeshInstance3D.new()
 hills.mesh=meshes.skyline
 hills.name="Horizon"
 hills.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(hills)

func button(parent,label,action):
 var b=Button.new()
 b.text=label
 b.custom_minimum_size=Vector2(88,60)
 b.add_theme_font_size_override("font_size",21)
 b.add_theme_color_override("font_color",Color("fff1c4"))
 for state in ["normal","pressed","hover","focus"]:
  var style=StyleBoxFlat.new()
  style.bg_color=Color("123534dd") if state=="normal" else Color("416753ed")
  style.set_corner_radius_all(14)
  style.set_content_margin_all(14)
  b.add_theme_stylebox_override(state,style)
 b.pressed.connect(action)
 b.focus_mode=Control.FOCUS_NONE
 parent.add_child(b)
 return b

func make_ui():
 add_child(hud)
 info.add_theme_font_size_override("font_size",23)
 info.add_theme_color_override("font_outline_color",Color("152e32"))
 info.add_theme_constant_override("outline_size",7)
 info.position=Vector2(36,26)
 hud.add_child(info)
 var top=HBoxContainer.new()
 hud.add_child(top)
 top.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
 top.grow_horizontal=Control.GROW_DIRECTION_BEGIN
 top.position+=Vector2(-36,25)
 top.add_theme_constant_override("separation",9)
 top.add_child(optics)
 for i in MODES.size():button(optics,MODES[i],set_view.bind(i))
 height_button=button(top,"",toggle_height)
 var tools=HBoxContainer.new()
 hud.add_child(tools)
 tools.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
 tools.grow_horizontal=Control.GROW_DIRECTION_BEGIN
 tools.grow_vertical=Control.GROW_DIRECTION_BEGIN
 tools.position-=Vector2(36,34)
 tools.add_theme_constant_override("separation",9)
 button(tools,"Bản đồ",toggle_map)
 button(tools,"Cắm trại",make_camp)
 button(tools,"Về trại",recall)
 auto_button=button(tools,"Tự đi",toggle_auto)
 button(tools,"Nhảy",jump)
 hud.add_child(joy)
 joy.mouse_filter=Control.MOUSE_FILTER_IGNORE
 joy.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 joy.draw.connect(draw_stick)

func draw_stick():
 var c=origin if stick_id>=0 else Vector2(147,joy.size.y-140)
 joy.draw_circle(c,89,Color(.03,.13,.16,.27))
 joy.draw_arc(c,89,0,TAU,60,Color(1,1,.86,.57),3,true)
 joy.draw_circle(c+stick*58.,29,Color(1,.89,.62,.84))

func set_view(i):
 mode=i
 pitch_adjust=0.
 for j in MODES.size():optics.get_child(j).text=("✓ " if j==i else "")+MODES[j]
 height_button.text="Cao ✓" if raised else "Nâng cao"

func toggle_height():
 raised=not raised
 set_view(mode)

func found(i):
 return (discovered&(1<<i))!=0

func count_found():
 var n=0
 for i in 10:
  if found(i):n+=1
 return n

func toggle_map():
 if atlas.visible:
  atlas.hide()
  return
 stick_id=-1
 look_id=-1
 stick=Vector2.ZERO
 mouse_look=false
 joy.queue_redraw()
 atlas.show()
 var pick=destination
 if pick<0:
  pick=0
  for i in 10:
   if not found(i):
    pick=i
    break
 atlas.choose(pick)

func stop_travel():
 destination=-1
 path.clear()
 auto_walk=false
 auto_button.text="Tự đi"

func navigate(i):
 atlas.hide()
 stop_travel()
 destination=i
 path=trails.route(Trails.flat(hero.position),Trails.PLACES[i])
 auto_button.text="Dừng"
 feedback=""
 expires=0.

func teleport(point):
 atlas.hide()
 stop_travel()
 velocity=Vector3.ZERO
 airborne=0.
 jump_requested=false
 hero.position=Trails.world(point)
 yaw=0.
 hero.rotation.y=0.
 field.refresh(hero.position)
 update_camera(1.)
 expires=0.
 save_state()

func return_hill():
 teleport(Trails.HILL)

func rest(hour):
 var now=fposmod(6.+elapsed*4.8,24.)
 var hours=fposmod(hour-now,24.)
 elapsed+=(hours if hours>.0001 else 24.)/4.8
 atlas.hide()
 update_scene(0.)
 save_state()

func inspect_site():
 var pos=Trails.flat(hero.position)
 for i in 10:
  if pos.distance_squared_to(Trails.PLACES[i])>5.29:continue
  if destination==i:
   stop_travel()
   velocity=Vector3.ZERO
   yaw=0.
  if not found(i):
   discovered|=1<<i
   feedback="Đã đến "+Trails.NAMES[i]+" · "+str(count_found())+"/10"
   if discovered==1023:feedback="Đủ 10 điểm · Nhà thám hiểm đồng cỏ"
   expires=t+4.
   save_state()
  break

func toggle_auto():
 if destination>=0:
  stop_travel()
  return
 auto_walk=not auto_walk
 auto_button.text="Dừng" if auto_walk else "Tự đi"

func jump():
 jump_requested=true

func make_camp():
 camp=hero.position
 camp.y=Field.elevation(camp.x,camp.z)
 save_state()

func recall():
 stop_travel()
 hero.position=camp
 velocity=Vector3.ZERO
 airborne=0.
 field.refresh(camp)

func look(delta):
 yaw-=delta.x*.004
 pitch_adjust=clampf(pitch_adjust+delta.y*.003,-.16,.48)

func _unhandled_input(e):
 if e is InputEventKey and e.pressed and not e.echo and (e.keycode==KEY_M or (e.keycode==KEY_ESCAPE and atlas.visible)):
  toggle_map()
  return
 if atlas.visible:return
 if e is InputEventKey and e.pressed and not e.echo:
  match e.keycode:
   KEY_V:set_view((mode+1)%4)
   KEY_SPACE:jump()
   KEY_T:toggle_auto()
   KEY_C:toggle_height()
 if e is InputEventScreenTouch and e.pressed:
  if e.position.x<joy.size.x*.42 and stick_id<0:
   stick_id=e.index
   origin=e.position
   joy.queue_redraw()
  elif look_id<0:look_id=e.index
 if e is InputEventMouseButton and e.pressed and e.device!=-1:
  if e.button_index==MOUSE_BUTTON_LEFT:mouse_look=true
  if e.button_index==MOUSE_BUTTON_WHEEL_UP:set_view(maxi(0,mode-1))
  if e.button_index==MOUSE_BUTTON_WHEEL_DOWN:set_view(mini(3,mode+1))

func _input(e):
 if atlas.visible:return
 if e is InputEventMouseButton and not e.pressed:mouse_look=false
 if e is InputEventMouseMotion and mouse_look:look(e.relative)
 if e is InputEventScreenDrag:
  if e.index==stick_id:
   stick=((e.position-origin)/65.).limit_length()
   joy.queue_redraw()
  if e.index==look_id:look(e.relative)
 if e is InputEventScreenTouch and not e.pressed:
  if e.index==stick_id:
   stick_id=-1
   stick=Vector2.ZERO
   joy.queue_redraw()
  if e.index==look_id:look_id=-1

func target():
 var z=150.-next_station*84.
 return Vector3(Field.lane(z),Field.elevation(Field.lane(z),z),z)

func _physics_process(delta):
 if atlas.visible:return
 var walk=stick+Input.get_vector("ui_left","ui_right","ui_up","ui_down")
 walk+=Vector2(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W)))
 if walk.length()>.08 and (auto_walk or destination>=0):stop_travel()
 var dir=Vector3(walk.x,0,walk.y).limit_length().rotated(Vector3.UP,yaw)
 var dest=target()
 var flat=Vector3(dest.x-hero.position.x,0,dest.z-hero.position.z)
 if flat.length()<2.3:
  next_station+=1
  save_state()
 if destination>=0:
  var here=Trails.flat(hero.position)
  while path.size()>1 and here.distance_to(path[0])<.55:path.remove_at(0)
  if not path.is_empty():
   var move=here.direction_to(path[0])
   dir=Vector3(move.x,0,move.y)
   yaw=lerp_angle(yaw,atan2(-dir.x,-dir.z),1-exp(-delta*4.))
 elif auto_walk:
  var z=maxf(dest.z,hero.position.z-5.)
  var waypoint=Vector2(Field.lane(z),z)
  if absf(z-114.)<10. or absf(z+9.)<6.:waypoint.x=0.
  dir=Vector3(waypoint.x-hero.position.x,0,z-hero.position.z).normalized()
  yaw=lerp_angle(yaw,atan2(-dir.x,-dir.z),1-exp(-delta*3.2))
 velocity=velocity.lerp(dir*6.,1-exp(-delta*13.))
 var pos=hero.position
 var grounded=pos.y<=Field.elevation(pos.x,pos.z)+.02 and airborne<=0.
 if jump_requested and grounded:airborne=7.
 jump_requested=false
 pos+=velocity*delta
 if destination>=0 and trails.blocked(Trails.flat(pos)) and not trails.blocked(Trails.flat(hero.position)):
  path=trails.route(Trails.flat(hero.position),Trails.PLACES[destination])
  pos=hero.position
  velocity=Vector3.ZERO
 airborne-=17.*delta
 pos.y+=airborne*delta
 var h=Field.elevation(pos.x,pos.z)
 if pos.y<=h or (grounded and airborne<=0.):
  pos.y=h
  airborne=0.
 hero.position=pos
 if airborne==0.:inspect_site()
 hero.animate(delta,velocity,airborne==0.)
 field.refresh(pos)

func update_camera(delta):
 var a=1-exp(-delta*9.)
 zoom=lerpf(zoom,DISTANCES[mode],a)
 elevation_angle=lerpf(elevation_angle,ANGLES[mode]+(.14 if raised else 0.)+pitch_adjust,a)
 var focus=hero.position+Vector3.UP*(1.29+zoom*.109)
 var offset=Vector3(0,sin(elevation_angle),cos(elevation_angle)).rotated(Vector3.UP,yaw)
 var pos=focus+offset*zoom
 pos.y=maxf(pos.y,Field.elevation(pos.x,pos.z)+.55)
 camera.position=pos
 camera.look_at(focus,Vector3.UP)

func update_scene(delta):
 elapsed+=delta/48.
 t+=delta
 var hour=fposmod(6.+elapsed*4.8,24.)
 var light=smoothstep(-.18,.34,sin((hour-6.)*PI/12.))
 sun.rotation_degrees=Vector3(-18.-48.*light,-42.+hour*4.,0)
 sun.light_energy=.04+light*1.9
 environment.ambient_light_energy=.22+light*.47
 environment.background_energy_multiplier=.08+.89*light
 environment.fog_light_energy=.14+.88*light
 get_node("Horizon").position=Vector3(hero.position.x,0,hero.position.z)
 camp_node.position=camp
 trails.animate(t,light,discovered,hero.position,path[0] if not path.is_empty() else null)
 marker.position=(Trails.world(Trails.PLACES[destination]) if destination>=0 else target())+Vector3.UP*(1.65+.23*sin(2*t))
 marker.rotation.y=t
 marker.scale=Vector3.ONE*2.4
 for i in creatures.size():
  var x=hero.position.x+cos(.27*t+i*2.38)*(12.+i)
  var z=hero.position.z+sin(.32*t+i*2.)*16.
  creatures[i].position=Vector3(x,Field.elevation(x,z)+4.+sin(2*t+i),z)
  creatures[i].rotation.y=.27*t+i
  creatures[i].visible=light>.3
 info.text="ĐẠI ĐỒNG CỎ   /   Trạm %d\nNgày %d · %02d:%02d    Sân %02d:%02d:%02d" % [next_station,1+floori(.25+elapsed/5.),int(hour),int(hour*60)%60,(6+int(elapsed/3600))%24,int(elapsed/60)%60,int(elapsed)%60]
 if t<expires:info.text+="\n"+feedback
 elif destination>=0:
  var cm=roundi(Trails.flat(hero.position).distance_to(Trails.PLACES[destination])*1.7)
  info.text+="\n→ "+Trails.NAMES[destination]+" · "+str(cm)+" cm"
 else:info.text+="\nBản đồ · "+str(count_found())+"/10"
 if t-saved_at>4.:save_state()

func _process(delta):
 if atlas.visible:return
 update_camera(delta)
 update_scene(delta)

func save_state():
 if no_save:return
 saved_at=t
 var cfg=ConfigFile.new()
 for key in ["mode","raised","yaw","elapsed","camp","next_station","discovered"]:
  cfg.set_value("game",key,get(key))
 cfg.set_value("game","position",hero.position)
 cfg.save(store_path)

func load_state():
 if no_save:return
 var cfg=ConfigFile.new()
 if cfg.load(store_path)!=OK:return
 for key in ["mode","raised","yaw","elapsed","camp","next_station","discovered"]:
  set(key,cfg.get_value("game",key,get(key)))
 hero.position=cfg.get_value("game","position",hero.position)

func _notification(what):
 if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_WM_CLOSE_REQUEST:
  if is_instance_valid(hero) and hero.is_inside_tree():save_state()
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
  stick_id=-1
  look_id=-1
  mouse_look=false
  stick=Vector2.ZERO

func exercise():
 set_process(false)
 set_physics_process(false)
 assert(meshes.size()==17)
 var press=InputEventScreenTouch.new()
 press.pressed=true
 press.index=1
 press.position=Vector2(125,460)
 _unhandled_input(press)
 var motion=InputEventScreenDrag.new()
 motion.index=1
 motion.position=Vector2(125,380)
 _input(motion)
 assert(stick.y<-.9)
 press.pressed=false
 _input(press)
 assert(stick==Vector2.ZERO and stick_id==-1)
 var previous_yaw=yaw
 press.pressed=true
 press.position=Vector2(900,390)
 _unhandled_input(press)
 motion.relative=Vector2(45,30)
 _input(motion)
 assert(yaw!=previous_yaw)
 press.pressed=false
 _input(press)
 yaw=previous_yaw
 for i in 4:
  set_view(i)
  update_camera(1.)
  assert(absf(camera.position.distance_to(hero.position+Vector3.UP*(1.29+zoom*.109))-DISTANCES[i])<.08)
 toggle_height()
 var start=hero.position
 toggle_auto()
 for i in 2400:_physics_process(1./60.)
 print("Auto ",hero.position," ",next_station)
 assert(next_station>=3 and hero.position.distance_to(start)>205)
 assert(field.tiles.size()<=49)
 make_camp()
 jump()
 _physics_process(.016)
 assert(airborne>0)
 recall()
 assert(hero.position==camp)
 var before=elapsed
 update_scene(240.)
 assert(is_equal_approx(elapsed-before,5.))
 store_path="user://check_"+str(OS.get_process_id())+".cfg"
 no_save=false
 save_state()
 var saved=hero.position
 hero.position=Vector3.ZERO
 mode=0
 load_state()
 assert(hero.position.is_equal_approx(saved) and mode==3)
 assert(trails.sites.size()==10)
 var old=ConfigFile.new()
 old.set_value("game","position",hero.position)
 old.save(store_path)
 discovered=0
 load_state()
 assert(discovered==0)
 return_hill()
 toggle_map()
 assert(atlas.visible and atlas.fast.disabled)
 var initial=elapsed
 _process(1.)
 assert(initial==elapsed)
 atlas.walk()
 stick=Vector2(1,0)
 _physics_process(.016)
 assert(destination==-1)
 stick=Vector2.ZERO
 for i in 10:
  toggle_map()
  atlas.choose(i)
  atlas.walk()
  for step in 3600:
   _physics_process(1./30.)
   if destination<0:break
  print("Stop ",i," ",hero.position," ",count_found())
  assert(found(i) and destination==-1)
  assert(field.tiles.size()<=49)
 assert(discovered==1023)
 discovered=0
 load_state()
 assert(discovered==1023)
 toggle_map()
 atlas.choose(2)
 assert(not atlas.fast.disabled)
 atlas.warp()
 assert(Trails.flat(hero.position).distance_to(Trails.PLACES[2])<.01)
 rest(7)
 assert(trails.ants[0].visible)
 teleport(Trails.PLACES[7])
 rest(20)
 assert(trails.sparks[0].visible)
 return_hill()
 assert(Trails.flat(hero.position)==Trails.HILL)
 print("PASS atlas, 10 stops, cancel, return, fast travel, rest, day and night, old save")
 no_save=true
 DirAccess.remove_absolute(ProjectSettings.globalize_path(store_path))
 print("PASS Godot meadow | meshes=",meshes.size()," | stations=",next_station," | camera=4 | tiles=",field.tiles.size()," | touch, jump, camp, save and clock OK")
 get_tree().quit()
