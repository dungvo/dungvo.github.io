extends Node3D
# A stand-alone visual test. No Journey state, storage or story flags.
var art=preload("res://grove_art.gd").new()
var hero=Node3D.new()
var limbs=[]
var cam=Camera3D.new()
var light
var tracks
var lamp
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

func _ready():
 art.build(self)
 add_child(hero)
 art.explorer(hero,limbs)
 art.oval(Vector3.ZERO,Vector3(.237,.019,.163),0x805235,14,4)
 shadow=art.flush(self,2)
 art.oval(Vector3.ZERO,Vector3.ONE*.085,0xffeb68)
 for i in [-1,1]:
  art.oval(Vector3(i*.084,.062,0),Vector3(.066,.042,.023),0xfffce0)
 light=art.flush(self,2)
 var hook=Vector3(0,1.30,-1.80)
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
 art.flush(self)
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
 elif event is InputEventKey and event.pressed and event.keycode==KEY_R:
  reset()

func reset():
 hero.rotation.y=0.
 drag=-1
 stick=Vector2.ZERO
 stage=0
 pos=Vector2(0,3.48)
 stride=0.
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

func update_pose(dt,motion):
 hero.position=Vector3(pos.x,art.floor_at(pos.x,pos.y),pos.y)
 shadow.position=hero.position+Vector3.UP*.013
 var swing=0.
 if motion.length()>.00001:
  swing=sin(stride)
  hero.rotation.y=lerp_angle(hero.rotation.y,atan2(motion.x,motion.y),1.-exp(-dt*19.))
  hero.position.y+=.03*abs(swing)
 for i in range(4):
  limbs[i].rotation.x=swing*[.56,-.45,-.56,.45][i]
 light.position=Vector3(SPARK.x,.79,SPARK.y) if stage==0 else hero.position+Vector3(.46,.95,-.16)
 light.position.y+=.068*sin(clock*3)
 mote.position=Vector3(.12*sin(clock),.066*cos(clock*1.4),0)
 zoom_factor=lerpf(zoom_factor,1. if close_up else 0.,1.-exp(-5.*dt))
 cam.fov=lerpf(48.,40.,zoom_factor)
 var anchor=Vector3(pos.x,.14,pos.y)
 cam.position=anchor+Vector3(0,lerpf(2.15,1.22,zoom_factor),lerpf(3.51,1.99,zoom_factor))
 cam.look_at(anchor+Vector3(0,.60,-1.21+.76*zoom_factor))

func _process(dt):
 clock+=dt
 var move=Input.get_vector("ui_left","ui_right","ui_up","ui_down")
 if Input.is_key_pressed(KEY_W):move.y-=1
 if Input.is_key_pressed(KEY_S):move.y+=1
 if Input.is_key_pressed(KEY_A):move.x-=1
 if Input.is_key_pressed(KEY_D):move.x+=1
 if stick.length()>.05:move=stick
 advance(move.limit_length(),min(dt,.06))
 $CanvasLayer/Pad.queue_redraw()
