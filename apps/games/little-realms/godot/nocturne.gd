extends "res://terrarium.gd"
# MultiMesh billboards share a single draw call per effect. Distances use the parent's units.
const GLOW=preload("res://glow.gdshader")
var lamps=[]
var sparks=[]
var moon
var sun
var trail_light
var light_sky
var guide_bug
var wing_pair=[]
var lanterns=[]
var courtyard
var flicker
var specks
var pond_blossoms
var pollen
var bands=[]
var previous=-1.

func halos(parent,lights,drift=0.):
 var multi=MultiMesh.new()
 multi.transform_format=MultiMesh.TRANSFORM_3D
 multi.use_custom_data=true
 multi.mesh=QuadMesh.new()
 multi.instance_count=lights.size()
 for i in lights.size():
  var f=lights[i]
  multi.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*f[1]),f[0]))
  var col=Color(f[2])
  col.a=fmod(i*2.391,TAU)
  multi.set_instance_custom_data(i,col)
 var effect=MultiMeshInstance3D.new()
 effect.multimesh=multi
 var mat=ShaderMaterial.new()
 mat.shader=GLOW
 mat.set_shader_parameter("drift",float(drift))
 effect.material_override=mat
 effect.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 # Leave breathing room for particles drifting behind the camera.
 effect.extra_cull_margin=2.5+absf(drift)
 parent.add_child(effect)
 return mat

func lantern_row(a,end,count,drop):
 var prev=a
 for i in range(1,count+1):
  var at=a.lerp(end,float(i)/count)
  at.y-=drop*sin(PI*i/count)
  rod(prev,at,.018,"563430")
  prev=at
  if i==count:continue
  var v=at-Vector3.UP*.196
  var tone=["ff844a","ffd672","f47462","fff09f"][i%4]
  rod(at,v,.015,DARK)
  o(v.x,v.y,v.z,.201,.28,.201,tone)
  for h in [-.129,.129]:jar(v.x,v.y+h,v.z,.115,.038,"813d2c")
  b(v.x,v.y-.193,v.z,.028,.106,.028,"e6613a")
  lamps.append([v,1.5,tone])

func create_bug():
 var body=node(self)
 o(0,0,.18,.45,.42,.75,"264664",Vector3.ZERO,body)
 o(0,.05,-.22,.49,.44,.5,"194354",Vector3.ZERO,body)
 for s in [-1.,1.]:
  o(.16*s,.1,-.39,.13,.16,.14,LIGHT,Vector3.ZERO,body)
  rod(Vector3(.08*s,.16,-.24),Vector3(.22*s,.37,-.38),.029,INK,body)
  o(.22*s,.37,-.38,.099,.099,.099,SUN,Vector3.ZERO,body)
  var wing=node(body,Vector3(.13*s,.13,.04))
  o(.31*s,0,.11,.77,.045,.37,"aaeeda",Vector3(0,-s*.44,0),wing)
  wing_pair.append(wing)
 o(0,-.02,.49,.395,.45,.53,LIGHT,Vector3.ZERO,body)
 halos(body,[[Vector3(0,-.02,.55),2.24,"eaff60"]])
 return body

func prepare_yard(c):
 setup(c.grove.home)
 scale=Vector3.ONE*Plan.U
 area="near"
 rng.seed=1901
 for child in c.get_children():
  if child is DirectionalLight3D:sun=child
 light_sky=ShaderMaterial.new()
 light_sky.shader=preload("res://night_sky.gdshader")
 moon=Sky.new()
 moon.sky_material=light_sky
 moon.radiance_size=Sky.RADIANCE_SIZE_32
 # Strings terminate on pillars. The path between them stays open.
 lantern_row(Vector3(-14.7,2.98,-4.49),Vector3(.7,2.98,-4.49),21,.39)
 lantern_row(Vector3(8.43,2.76,-5.33),Vector3(13.57,2.76,-5.33),8,.35)
 for x in [-9.32,-4.68]:
  for i in 5:
   var z=5.8-1.95*i
   jar(x,.225,z,.082,.45,"5c493a")
   jar(x,.49,z,.215,.294,"ec9f4e")
   jar(x,.65,z,.258,.06,"673432")
   lamps.append([Vector3(x,.48,z),1.62,"ffbb59"])
 for i in [17,18]:
  var p=Plan.SPOTS[i]
  for s in [-1.,1.]:
   var x=p.x+s*.55
   var z=p.y-.49
   jar(x,.32,z,.046,.64,DARK)
   o(x,.68,z,.2,.24,.2,"ffc13b")
   lamps.append([Vector3(x,.68,z),1.61,"fff685"])
 # Dim vines until sunset. Keep metal, strings and lantern silhouettes by day.
 flush()
 lanterns=get_children()
 for i in 158:
  sparks.append([Vector3(rng.randf_range(-18.,18.),rng.randf_range(.42,2.9),rng.randf_range(-26.,13.)),rng.randf_range(.36,.87),"c6ff58" if i%2 else "fffba3"])
 courtyard=node(self)
 flicker=halos(courtyard,lamps)
 specks=halos(courtyard,sparks,14.2)
 pond_blossoms=node(self)
 var river=[]
 # Floating lights and overhead streamers appear after repairing the workshop.
 for i in 30:
  var a=i*.91
  var dist=1.+.062*i
  var q=Plan.LAKE+Vector2.from_angle(a)*dist
  jar(q.x,.245,q.y,.246,.071,"d65046",pond_blossoms)
  o(q.x,.32,q.y,.082,.16,.082,LIGHT,Vector3.ZERO,pond_blossoms)
  river.append([Vector3(q.x,.35,q.y),1.3,"ffb737"])
 for i in 45:
  var q=Vector3(rng.randf_range(-18.,18.),rng.randf_range(4.6,10.5),rng.randf_range(-26.,6.))
  var tint=["ff7056","ffc337","ff9552"][i%3]
  jar(q.x,q.y,q.z,.34,.49,tint,pond_blossoms)
  jar(q.x,q.y-.237,q.z,.316,.055,WOOD,pond_blossoms)
  river.append([q,2.86,tint])
 batch_shell(pond_blossoms)
 pollen=halos(pond_blossoms,river)
 guide_bug=create_bug()
 guide_bug.hide()
 trail_light=OmniLight3D.new()
 trail_light.light_color=Color("ffce80")
 trail_light.omni_attenuation=1.35
 trail_light.shadow_enabled=false
 add_child(trail_light)
 # Lights in the porch and the pavilion stay fixed in world coordinates.
 for pos in [Vector3(-7.,2.77,-4.14),Vector3(11.,2.4,-7.4),Vector3(-7.,2.85,2.2),Vector3(-7.,2.1,-10.),Vector3(3.9,2.07,-9.2)]:
  var light=OmniLight3D.new()
  light.position=pos
  light.omni_range=6.7
  light.light_color=Color("ffb66a")
  light.omni_attenuation=1.12
  light.shadow_enabled=false
  add_child(light)
  bands.append(light)

func illuminate(c,night,friend,party,boost):
 if not c.world_env:return
 var e=c.world_env
 var visit=c.outing.kind
 var garden=visit==0 or visit==1
 sun.directional_shadow_max_distance=clampf(c.factor*17.,8.,560.) if visit==0 else 51.
 if garden:
  if e.sky!=moon:e.sky=moon
  e.background_mode=Environment.BG_SKY
  if not is_equal_approx(night,previous):
   light_sky.set_shader_parameter("dusk",night)
   previous=night
  e.ambient_light_color=Color("e4f2fc").lerp(Color("99afff"),night)
  e.ambient_light_energy*=1.-.31*night
  e.fog_light_color=e.fog_light_color.lerp(Color("373775"),night)
  e.fog_sky_affect=.19
  sun.light_color=Color("fff0c4").lerp(Color("83b8ff"),night)
  sun.light_energy=lerpf(.53,.23,night) if visit==0 else .386-.156*night
 else:
  e.background_mode=Environment.BG_COLOR
  e.fog_sky_affect=1.
  e.ambient_light_color=Color("e4f2fc")
  sun.light_color=Color("fff0c4")
  sun.light_energy=.331 if visit>=6 else .45
 var t=c.elapsed
 var is_night=garden and night>.01
 visible=garden or (friend and visit==7)
 for prop in lanterns:prop.visible=garden
 courtyard.visible=is_night
 pond_blossoms.visible=is_night and party
 for lamp in bands:
  var distance=lamp.global_position.distance_squared_to(c.hero.position)
  lamp.visible=is_night and distance<197136.
  if lamp.visible:lamp.light_energy=1.39*night*(1.-smoothstep(80000.,197136.,distance))
 if is_night:
  for mat in [flicker,specks,pollen]:
   mat.set_shader_parameter("strength",night)
   mat.set_shader_parameter("clock_time",t)
  pond_blossoms.position.y=.013*sin(t*2.)
 var show_friend=friend and (visit==7 or (garden and not c.big and c.anim==""))
 guide_bug.visible=show_friend
 var scale_m=c.factor/Plan.U if garden else .01
 var hero=c.hero.position/Plan.U
 var lead=Vector3(.99+.14*sin(t*2.),1.63+.21*sin(3.*t),-.44+.16*sin(t*1.5)).rotated(Vector3.UP,c.orbit)*scale_m
 if show_friend:
  guide_bug.scale=Vector3.ONE*scale_m
  guide_bug.position=hero+lead
  guide_bug.rotation.y=c.orbit+.34*sin(t*2.)+PI
  for i in 2:wing_pair[i].rotation.z=(.49+.61*sin(t*32.))*(1-2*i)
 trail_light.visible=show_friend or is_night
 if trail_light.visible:
  trail_light.position=hero+(lead if show_friend else Vector3.UP*scale_m*1.84)
  # Omni range is in world units, independent of the parent's scale.
  trail_light.omni_range=scale_m*Plan.U*(6.1 if show_friend else 4.3)
  trail_light.light_energy=(1.0 if show_friend else .74*night)+(1.4 if boost else 0.)
