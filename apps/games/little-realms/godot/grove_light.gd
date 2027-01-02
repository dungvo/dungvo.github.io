extends Node3D
# A stand-alone visual test. No Journey state, storage or story flags.
var art=preload("res://grove_art.gd").new()
var hero=Node3D.new()
var limbs=[]
var models=[]
var rigs=[]
var mode=0
var mode_button=Button.new()
var cam=Camera3D.new()
var light
var tracks
var lamp
var dim_lamp
var mote
var shadow
var pos=Vector2(0,3.48)
var stage=0
var clock=0.
var stride=0.
var hud=Label.new()
var drag=-1
var origin=Vector2.ZERO
var stick=Vector2.ZERO
var close_up=false
var zoom_factor=0.
var travelled=0.
const SPARK=Vector2(-.64,2.47)
const LAMP=Vector2(0,-1.04)

const SCOUT_SCALE=.223
var scout_head:Node3D
var scout_shin=[]
var scout_boot=[]
var scarf:Node3D
var gait=0.
func load_scout(model,joints):
 # The same GLB is read by native Godot and the portable Web pack.
 var doc=GLTFDocument.new()
 var state=GLTFState.new()
 var bytes=FileAccess.get_file_as_bytes("res://ScoutCute.glb")
 if bytes.is_empty() or doc.append_from_buffer(bytes,"",state)!=OK:return false
 var rig=doc.generate_scene(state)
 if not rig:return false
 var parts=[]
 for part in ["LeftLeg","LeftArm","RightLeg","RightArm","Head","Coat","LeftShin","RightShin","LeftBoot","RightBoot","Scarf"]:
  var node=rig.find_child(part,true,false)
  if not node is MeshInstance3D:
   rig.free()
   return false
  parts.append(node)
 var paint=ShaderMaterial.new()
 paint.shader=preload("res://scout_cute.gdshader")
 for node in parts: node.material_override=paint
 model.add_child(rig)
 rig.scale=Vector3.ONE*SCOUT_SCALE
 scout_head=parts[4]
 scout_shin=[parts[6],parts[7]]
 scout_boot=[parts[8],parts[9]]
 scarf=parts[10]
 for i in range(4):joints.append(parts[i])
 print("SCOUT_GLB_READY ",bytes.size())
 return true

func lamp_hook():return Vector3(0,1.30,-1.80)

func _ready():
 art.build(self)
 add_child(hero)
 for i in range(2):
  var model=Node3D.new()
  hero.add_child(model)
  var joints=[]
  if i==1 or not load_scout(model,joints):
   if i==0:push_warning("Scout GLB unavailable, using VB01 r2")
   art.explorer(model,joints,i==1)
  models.append(model)
  rigs.append(joints)
  model.visible=i==0
 limbs=rigs[0]
 shadow=Sprite3D.new()
 var falloff=Gradient.new()
 falloff.offsets=PackedFloat32Array([0.,.32,.67,1.])
 falloff.colors=PackedColorArray([Color("241023bf"),Color("31132790"),Color("3f1a263a"),Color("40172500")])
 var contact=GradientTexture2D.new()
 contact.gradient=falloff
 contact.fill=GradientTexture2D.FILL_RADIAL
 contact.fill_from=Vector2(.5,.5)
 contact.fill_to=Vector2(1.,.5)
 shadow.texture=contact
 shadow.pixel_size=.012
 shadow.rotation.x=-PI/2
 shadow.scale.y=.65
 add_child(shadow)
 art.oval(Vector3.ZERO,Vector3.ONE*.085,0xffeb68)
 for i in [-1,1]:
  art.oval(Vector3(i*.084,.062,0),Vector3(.066,.042,.023),0xfffce0)
 light=art.flush(self,2)
 var hook=lamp_hook()
 art.tube([hook,hook+Vector3.UP*.53],[.018,.018],art.BARK)
 for side in [-1,1]:
  art.oval(hook+Vector3.UP*.143*side,Vector3(.16,.044,.16),art.GOLD)
 art.flush(self)
 art.oval(hook,Vector3(.121,.152,.121),0xffec76)
 lamp=art.flush(self,2)
 lamp.visible=false
 glow(light,Vector3.ZERO,.75)
 glow(lamp,hook,1.3)
 for i in range(6):
  art.oval(Vector3(-.16+.055*i+.046*(i%2),.145,-.42-i*.207),Vector3(.041,.008,.078),0xffcf42,7,3)
 tracks=art.flush(self,2)
 tracks.visible=false
 art.oval(hook,Vector3(.119,.15,.119),0x76462d)
 dim_lamp=art.flush(self)
 for i in range(105):
  art.oval(Vector3(art.r(-4,4),art.r(.21,2.78),art.r(-4,3)),Vector3.ONE*art.r(.006,.017),0xffef8d,4,3)
 mote=art.flush(self,2)
 cam.environment=Environment.new()
 cam.environment.background_mode=Environment.BG_COLOR
 cam.environment.background_color=Color("d6efd0")
 add_child(cam)
 cam.current=true
 cam.near=.035
 ui()
 update_pose(0.,Vector2.ZERO)
 print("VB01_R4 garden and fallback geometry ",art.vertex_count," vertices ",art.triangle_count," triangles")
 print("VB01_READY")

func glow(parent,at,size):
 var sprite=Sprite3D.new()
 var gradient=Gradient.new()
 gradient.offsets=PackedFloat32Array([0.,.26,.6,1.])
 gradient.colors=PackedColorArray([Color("fff9c9ee"),Color("ffd5499a"),Color("ffb72138"),Color("ffb42100")])
 var tex=GradientTexture2D.new()
 tex.gradient=gradient
 tex.fill=GradientTexture2D.FILL_RADIAL
 tex.fill_from=Vector2(.5,.5)
 tex.fill_to=Vector2(1.,.5)
 sprite.texture=tex
 sprite.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 sprite.pixel_size=size/64.
 sprite.position=at+Vector3.BACK*.095
 parent.add_child(sprite)

func ui():
 var layer=CanvasLayer.new()
 layer.name="CanvasLayer"
 add_child(layer)
 var bar=PanelContainer.new()
 layer.add_child(bar)
 bar.position=Vector2(24,22)
 var style=StyleBoxFlat.new()
 style.bg_color=Color("103635de")
 style.set_corner_radius_all(24)
 style.content_margin_left=21
 style.content_margin_right=21
 style.content_margin_top=12
 style.content_margin_bottom=12
 bar.add_theme_stylebox_override("panel",style)
 bar.add_child(hud)
 hud.add_theme_font_size_override("font_size",21)
 hud.add_theme_color_override("font_color",Color("fff4cf"))
 var btn=Button.new()
 layer.add_child(btn)
 btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
 btn.offset_left=-185
 btn.offset_right=-24
 btn.offset_top=22
 btn.offset_bottom=78
 btn.add_theme_font_size_override("font_size",20)
 btn.text="Xem gần"
 btn.add_theme_stylebox_override("normal",style)
 btn.focus_mode=Control.FOCUS_NONE
 btn.pressed.connect(func():
  close_up=not close_up
  btn.text="Toàn cảnh" if close_up else "Xem gần"
  print("VB01_CAMERA ",close_up))
 layer.add_child(mode_button)
 mode_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
 mode_button.offset_left=-440
 mode_button.offset_right=-199
 mode_button.offset_top=22
 mode_button.offset_bottom=78
 mode_button.add_theme_font_size_override("font_size",20)
 mode_button.text="Đổi sang Adventure"
 mode_button.focus_mode=Control.FOCUS_NONE
 mode_button.add_theme_stylebox_override("normal",style)
 mode_button.pressed.connect(switch_model)
 for control in [btn,mode_button]:
  control.add_theme_stylebox_override("hover",style)
  control.add_theme_stylebox_override("pressed",style)
 var again=Button.new()
 layer.add_child(again)
 again.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
 again.offset_left=-185
 again.offset_right=-24
 again.offset_top=-78
 again.offset_bottom=-22
 again.add_theme_font_size_override("font_size",20)
 again.text="Chơi lại"
 again.add_theme_stylebox_override("normal",style)
 again.focus_mode=Control.FOCUS_NONE
 again.pressed.connect(reset)
 again.name="Replay"
 var pad=Control.new()
 layer.add_child(pad)
 pad.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
 pad.position=Vector2(112,get_viewport().get_visible_rect().size.y-109)
 pad.mouse_filter=Control.MOUSE_FILTER_IGNORE
 pad.draw.connect(func():
  pad.draw_circle(Vector2.ZERO,69,Color("10363561"))
  pad.draw_arc(Vector2.ZERO,69,0,TAU,48,Color("fff9deb4"),2,true)
  pad.draw_circle(stick*44,25,Color("fff6daba")))
 pad.name="Pad"
 message()

func switch_model():
 models[mode].visible=false
 mode=1-mode
 models[mode].visible=true
 limbs=rigs[mode]
 mode_button.text="Đổi sang Cute" if mode else "Đổi sang Adventure"
 print("VB01_MODEL ",mode," STAGE ",stage)

func message():
 $CanvasLayer/Replay.visible=stage==2
 hud.text=["Đèn hang đã tắt  ·  Đón đốm sáng","Qua cầu  ·  Thắp đèn cửa hang","Đèn đã sáng  ·  Có dấu chân dưới rễ!"][stage]
 print("VB01_STAGE ",stage)

func _unhandled_input(event):
 if event is InputEventScreenTouch:
  if event.pressed and drag==-1 and event.position.x<get_viewport().get_visible_rect().size.x*.65:
   drag=event.index
   origin=event.position
  elif not event.pressed and event.index==drag:
   drag=-1
   stick=Vector2.ZERO
 elif event is InputEventScreenDrag and event.index==drag:
  stick=((event.position-origin)/60.).limit_length()
 elif event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_C:
  switch_model()
 elif event is InputEventKey and event.pressed and event.keycode==KEY_R:
  reset()

func reset():
 hero.rotation.y=0.
 drag=-1
 stick=Vector2.ZERO
 stage=0
 pos=Vector2(0,3.48)
 stride=0.
 gait=0.
 travelled=0.
 lamp.visible=false
 tracks.visible=false
 light.visible=true
 message()

func can_walk(q):
 if abs(q.x)>3.9 or q.y>4.32 or q.y< -1.32: return false
 if abs(q.y-art.creek(q.x))<.89 and (abs(q.x)>.44 or abs(q.y-1.15)>1.16): return false
 if abs(q.y-1.15)<1.10 and abs(q.x)>.44 and abs(q.x)<.79: return false
 if q.distance_to(Vector2(2.65,-2.22))<1.17 or q.distance_to(Vector2(-1.6,-3.15))<2.26:return false
 return true

func advance(move,dt):
 var old=pos
 var delta=move*dt*1.27
 var x=pos+Vector2(delta.x,0)
 if can_walk(x):pos=x
 var y=pos+Vector2(0,delta.y)
 if can_walk(y):pos=y
 var d=pos.distance_to(old)
 stride+=d*TAU/.62
 travelled+=d
 if stage==0 and pos.distance_to(SPARK)<.79:
  stage=1
  message()
 if stage==1 and pos.distance_to(LAMP)<.41:
  stage=2
  tracks.visible=true
  lamp.visible=true
  light.visible=false
  message()
 update_pose(dt,pos-old)

# Each planted boot moves backward in local space by exactly the root's
# forward distance on a straight walk. The free leg passes it on a cubic arc.
func scout_step(side:int,amount:float,forward:Vector2):
 var sign_x=side*2.-1.
 var phase=fposmod(stride/TAU+side*.5,1.)
 var swing=phase>=.5
 var u=phase*2.-(1. if swing else 0.)
 var offset=.155-.31*u
 var arch=0.
 if swing:
  offset=-.155+.31*(2.*smoothstep(0.,1.,u)-u)
  arch=pow(sin(PI*u),2.)
 offset*=amount
 var foot=pos+forward*offset+Vector2(forward.y,-forward.x)*sign_x*.324*SCOUT_SCALE
 var a=foot-forward*.04
 var b=foot+forward*.04
 var slope=clampf((art.floor_at(b.x,b.y)-art.floor_at(a.x,a.y))/.08,-.28,.28)
 var floor_y=art.floor_at(foot.x,foot.y)
 # The bridge has rounded timbers above the walk surface.
 floor_y+=.034*(1.-smoothstep(1.08,1.18,abs(foot.y-1.15)))*(1.-smoothstep(.57,.66,abs(foot.x)))
 var boot:Node3D=scout_boot[side]
 var shin:Node3D=scout_shin[side]
 var thigh:Node3D=limbs[side*2]
 var ankle_y=.23+(clampf(floor_y-hero.position.y,-.063,.085)+.066*arch*amount)/SCOUT_SCALE
 var ankle_z=offset/SCOUT_SCALE
 boot.position=Vector3(sign_x*.324,ankle_y,ankle_z)
 boot.rotation.x=-atan(slope)+.25*arch*(1.-1.6*u)*amount
 # Solve in the sagittal plane. A small stretch is allowed on slopes.
 var down=1.88-ankle_y
 var reach=sqrt(down*down+ankle_z*ankle_z)
 var bend=sqrt(maxf(0.,.825*.825-.25*reach*reach))
 var knee_z=.5*ankle_z+down*bend/reach
 var knee_drop=.5*down-ankle_z*bend/reach
 shin.position=Vector3(sign_x*.264,1.88-knee_drop,knee_z)
 thigh.rotation.x=-atan2(knee_z,knee_drop)
 shin.rotation.x=-atan2(ankle_z-knee_z,down-knee_drop)
 thigh.scale.y=Vector2(knee_drop,knee_z).length()/.81
 shin.scale.y=Vector2(down-knee_drop,ankle_z-knee_z).length()/.84
 var arm:Node3D=limbs[side*2+1]
 arm.rotation.x=amount*(.38*cos(phase*TAU-.21)-.048*sin(phase*TAU*2.))-.045
 arm.rotation.z=sign_x*(.062+.032*amount*sin(phase*TAU))

func pose_scout(dt:float,motion:Vector2):
 var moving=motion.length()>.00001
 gait=move_toward(gait,1. if moving else 0.,dt*(10. if moving else 6.))
 var forward=Vector2(sin(hero.rotation.y),cos(hero.rotation.y))
 var sway=sin(stride)*gait
 var bounce=gait*pow(sin(stride),2.)
 var deck=(1.-smoothstep(1.08,1.18,abs(pos.y-1.15)))*(1.-smoothstep(.57,.66,abs(pos.x)))
 hero.position.y+=deck*.034+.012*bounce-.016*gait
 scout_head.rotation.z=.025*sin(clock*1.7)+sway*.038
 scout_head.rotation.y=.045*sin(clock*1.19)-.054*cos(stride)*gait
 scout_head.rotation.x=.105+.014*sin(clock*2.6)+.023*bounce
 scarf.rotation.y=.046*sin(clock*2.)+(.29+.10*sin(stride-.62))*gait
 scarf.rotation.z=.024*sin(clock*2.4)+(.16+.092*sin(stride*2.-1.1))*gait
 for side in range(2):scout_step(side,gait,forward)

func update_pose(dt,motion):
 hero.position=Vector3(pos.x,art.floor_at(pos.x,pos.y),pos.y)
 shadow.position=hero.position+Vector3.UP*.028
 var slope=art.floor_at(pos.x,pos.y+.08)-art.floor_at(pos.x,pos.y-.08)
 shadow.rotation.x=-PI/2-atan(slope/.16)
 var swing=0.
 if motion.length()>.00001:
  swing=sin(stride)
  hero.rotation.y=lerp_angle(hero.rotation.y,atan2(motion.x,motion.y),1.-exp(-dt*19.))
 if not mode and scout_head:
  pose_scout(dt,motion)
 else:
  hero.position.y+=.014*abs(swing)
  for i in range(4):
   var pitch=swing*[.56,-.45,-.56,.45][i]
   if mode and i%2==0: pitch*=.69
   limbs[i].rotation.x=pitch
   if i%2==0:
    var rest=.279 if mode else .206
    var lift=maxf(0.,cos(stride)*(1. if i==0 else -1.))*.046 if motion.length()>.00001 else 0.
    limbs[i].position.y=rest-(rest-.061)*(1.-cos(pitch))-.014*abs(swing)+lift
 light.position=Vector3(SPARK.x,.79,SPARK.y) if stage==0 else hero.position+Vector3(.46,.95,-.16)
 light.position.y+=.068*sin(clock*3)
 mote.position=Vector3(.12*sin(clock),.066*cos(clock*1.4),0)
 zoom_factor=lerpf(zoom_factor,1. if close_up else 0.,1.-exp(-5.*dt))
 cam.fov=lerpf(48.,40.,zoom_factor)
 var anchor=Vector3(pos.x,.14,pos.y)
 cam.position=anchor+Vector3(0,lerpf(2.15,1.01,zoom_factor),lerpf(3.51,1.93,zoom_factor))
 cam.look_at(anchor+Vector3(0,.60-.09*zoom_factor,-1.21+.89*zoom_factor))

func _process(dt):
 clock+=dt
 var move=Input.get_vector("ui_left","ui_right","ui_up","ui_down")
 if Input.is_key_pressed(KEY_W):move.y-=1
 if Input.is_key_pressed(KEY_S):move.y+=1
 if Input.is_key_pressed(KEY_A):move.x-=1
 if Input.is_key_pressed(KEY_D):move.x+=1
 if stick.length()>.05:move=stick
 # Bound long frames while keeping the collision step shorter than a boot.
 var remaining=min(dt,.15)
 while remaining>.00001:
  var step=min(remaining,.03)
  advance(move.limit_length(),step)
  remaining-=step
 $CanvasLayer/Pad.queue_redraw()
