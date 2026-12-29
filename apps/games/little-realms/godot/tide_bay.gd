extends "res://lotus_harbor.gd"
const Chart=preload("res://tide_chart.gd")
var port=Node3D.new()
var pilot
var shell
var jewel
var sea
var guide_lights=[]
var pearls=[]
var floats=[]
var signals=[]
var shimmer=[]
var spectators=[]
var mist=[]
var big_world=Node3D.new()
var shore=Node3D.new()
var old_post=Node3D.new()
var route_land=Node3D.new()
var destination=""
var splash
var tail=[]
var marker_lights=[]
var port_light

func setup(bank):
 # The moving port owns the pilot and all its houses for the whole visit.
 for unused in [wick,pack,canoe,anchor_node]:unused.free()
 rng.seed=25081
 for group in [port,old_post,raft,big_world,shore,route_land]:add_child(group)
 port.name=Chart.PORT
 port.set_meta("community",Chart.HOME)
 var water=MeshInstance3D.new()
 water.mesh=PlaneMesh.new()
 water.mesh.size=Vector2(3500.,3500.)
 sea=ShaderMaterial.new()
 sea.shader=preload("res://tide_water.gdshader")
 water.material_override=sea
 add_child(water)
 glow("ffb74e","ff972c",.73)
 glow("ffa6af","ff697d",.19)
 glow("2ad3d8","38eaea",.77)
 glow("ffc980","ffb75a",.14)
 glow("ffd5dc","ff9caa",.15)
 var glass=tint("78deff")
 glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 glass.albedo_color=Color("7eeaff36")
 glass.roughness=.15
 glass.cull_mode=BaseMaterial3D.CULL_BACK
 make_horizon()
 make_leaf(bank)
 make_port(bank)
 make_boat()
 for i in 11:
  guide_lights.append(oval(Vector3.ZERO,Vector3(.18,.09,.46),"ffeda4",0.,self))
 for i in 18:
  tail.append(oval(Vector3.ZERO,Vector3.ONE*.13,"93ffdc",0.,self))
 for i in 42:
  var q=Vector3(rng.randf_range(-11.,11.),rng.randf_range(.27,6.7),rng.randf_range(-12.,21.))
  mist.append([oval(q,Vector3.ONE*rng.randf_range(.033,.092),"ffeda4",0.,self),q])
 for i in 6:
  var s=Node3D.new()
  add_child(s)
  torus(Vector3.ZERO,.65,.41,"ffcd4f",s).rotation.x=PI*.5
  oval(Vector3.ZERO,Vector3(.45,.66,.45),"fffbd8",0.,s)
  pearls.append(s)
 for i in 2:
  var n=Node3D.new()
  add_child(n)
  signals.append(n)
  for side in [-1.,1.]:
   var foot=Vector3(3.83*side,0,-.56)
   oval(foot,Vector3(1.17,.63,1.17),"d15d36",0.,n)
   rod(foot,foot+Vector3.UP*3.8,.145,"935442",n)
   oval(foot+Vector3.UP*3.44,Vector3(.94,1.28,.94),"ffb74e",0.,n)
   torus(foot+Vector3.UP*3.98,.51,.57,"65452f",n)
   torus(foot+Vector3.UP*2.98,.51,.57,"65452f",n)
  var halo=torus(Vector3(0,2.1,-.61),2.08,1.4,"ffcd4f",n)
  halo.rotation.x=PI*.5
  marker_lights.append(halo)
 splash=torus(Vector3.ZERO,1.,1.,"93ffdc",self)

func make_horizon():
 # Large shapes stay in the same frame as the crescent of reeds when changing scale.
 oval(Vector3(0,-55,238),Vector3(804,110,523),"739944",0.,big_world)
 for i in 28:
  var a=TAU*i/28.
  var p=Vector3(cos(a),0,sin(a))*rng.randf_range(461.,590.)
  var high=rng.randf_range(199.,474.)
  oval(p,Vector3(418.,163.,390.),"568d54",0.,big_world)
  rod(p,p+Vector3.UP*high,29.,"745334",big_world)
  for j in 3:
   var top=p+Vector3(cos(j*2.+a)*71.,high-j*31.,sin(j*2.+a)*73.)
   oval(top,Vector3(214.,222.,227.),["83b840","489457","2b7552"][j],.23*j,big_world)
 for i in 26:
  var a=TAU*i/26.
  var p=Vector3(cos(a)*223.,1.,sin(a)*126.-151.)
  var s=rng.randf_range(13.,23.)
  oval(p,Vector3(4.6,.15,4.6)*s,"48a979",0.,big_world)
  for j in 9:
   var k=j*TAU/9.
   var q=p+Vector3(cos(k)*.89,.69,sin(k)*.89)*s
   add_form("seed",q,Vector3(2.96,.54,1.25)*s,"f67b9e" if i%2 else "fff0bf",Vector3(0,-k,.66),big_world)
  oval(p+Vector3.UP*s,Vector3(1.43,1.11,1.43)*s,"ffbc47",0.,big_world)

func make_leaf(bank):
 # Keep the torn leaf, the measuring post and its observer after the port has gone.
 old_post.position=Vector3(-3.06,.07,-18.63)
 oval(Vector3.ZERO,Vector3(3.3,.4,3.3),"54974c",0.,old_post)
 var weaver=Chart.PEOPLE.light_weavers
 var person=local_person(bank,weaver.color,Vector3(0,.16,0),old_post)
 person.name=weaver.pilot
 person.rotation.y=PI
 spectators.append(person)
 rod(Vector3(1.,0,0),Vector3(1.,3.05,0),.13,"915635",old_post)
 jewel=oval(Vector3(1.,3.1,0),Vector3(.59,.85,.59),"ffcd4f",0.,old_post)
 var tip=Vector3(.08,8.66,-22.)
 for side in [-1.,1.]:
  var a=tip+Vector3(side*13.,-9.,-4.)
  var b=tip+Vector3(side*7.9,1.32,-3.)
  rod(a,b,.58,"417649",shore)
  rod(b,tip,.36,"659c43",shore)
  for i in 5:
   var k=.32*i
   var p=tip+Vector3(side*(5.32+cos(k)),.34+sin(k),-4.65+i*1.74)
   add_form("seed",p,Vector3(12.58,.61,3.97),"449a50" if i%2 else "78b842",Vector3(.09,side*(k-.64)*.72,side*.17),shore)
   rod(p-Vector3(side*5.1,1.18,0),p+Vector3(side*4.,.57,0),.125,"bcdc6b",shore)
  for i in 4:
   var p=Vector3((5.49+rng.randf_range(0.,2.05))*side,.03,1.-i*5.96)
   pad_at(p,.95)
   if i%2==0 or side>0:bloom(p,1.59 if side<0 else 1.13)
 for x in [-3.56,3.56]:
  var q=Vector3(x,0,-1.72)
  rod(q,q+Vector3.UP*2.83,.17,"73392b",shore)
  lantern(q+Vector3.UP*2.29,.86)
 for i in 14:
  var z=2.91+.54*i
  add_form("box",Vector3(0,.07,z),Vector3(8.16,.39,.52),"b56d3d" if i%2 else "da954f")
 flush_to(shore)

func make_port(bank):
 var team=Chart.PEOPLE[Chart.HOME]
 oval(Vector3.ZERO,Vector3(7.65,.56,5.11),"ac5a34",0.,port)
 oval(Vector3.UP*.21,Vector3(7.73,.31,5.12),"ffcb73",0.,port)
 torus(Vector3(.0,.24,.0),3.75,1.2,"2ad3d8",port).scale.z=2.54
 shell=oval(Vector3(0,1.63,0),Vector3(8.83,7.36,7.55),"78deff",0.,port)
 shell.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 for i in 12:
  var a=TAU*i/12.
  var p=Vector3(4.24*cos(a),1.62+sin(a*2.+.7)*1.26,3.44*sin(a))
  shimmer.append(oval(p,Vector3.ONE*(.083+.044*(i%3)),"fffbd8",0.,port))
 for i in 3:
  var p=Vector3((i-1)*2.34,.27,-.32 if i!=1 else -1.39)
  var h=1.36 if i!=1 else 3.01
  oval(p+Vector3.UP*h*.53,Vector3(1.84,h*1.31,1.75),"ffe1a3",0.,port)
  for j in 7:
   var a=TAU*j/7.
   var q=p+Vector3(cos(a)*.66,h+.41,-sin(a)*.66)
   add_form("seed",q,Vector3(1.63,.34,.93),"e0524a" if i!=1 else "237f9f",Vector3(0,a,-.51),port)
  oval(p+Vector3(0,h+.99,0),Vector3(.48,.89,.48),"ffcd4f",0.,port)
  for side in [-1.,1.]:
   oval(p+Vector3(side*.32,h*.49,.81),Vector3(.34,.58,.19),"ffb74e",0.,port)
 port_light=oval(Vector3(0,4.14,-1.42),Vector3(.87,1.18,.87),"93ffdc",0.,port)
 torus(Vector3(0,4.14,-1.42),.86,.76,"ffcd4f",port).rotation.x=PI*.33
 pilot=local_person(bank,team.color,Vector3(.47,.37,1.51),port)
 pilot.name=team.pilot
 pilot.rotation.y=PI
 rod(Vector3(-.89,.29,1.38),Vector3(-.89,2.85,1.38),.072,"603842",port)
 add_form("box",Vector3(-1.38,2.5,1.38),Vector3(1.,.61,.06),"c43e4b",Vector3.ZERO,port)
 for i in 3:oval(Vector3(-1.69+i*.3,2.51,1.44),Vector3(.175,.175,.11),"fffbd8",0.,port)
 for i in 2:
  var ship=Node3D.new()
  add_child(ship)
  oval(Vector3.ZERO,Vector3(1.44,.52,2.53),"ad5133",0.,ship)
  oval(Vector3.UP*.13,Vector3(1.48,.29,2.64),"f7be67",0.,ship)
  rod(Vector3.ZERO,Vector3.UP*2.7,.076,"995344",ship)
  oval(Vector3(.35,1.55,0),Vector3(1.03,1.8,.27),"ffa6af" if i else "ffd57b",.25,ship)
  oval(Vector3.UP*2.7,Vector3.ONE*.28,"ffcd4f",0.,ship)
  floats.append(ship)

func make_boat():
 oval(Vector3(0,-.15,0),Vector3(2.04,.48,3.72),"723c31",0.,raft)
 oval(Vector3(0,.016,0),Vector3(2.06,.19,3.73),"d88845",0.,raft)
 for s in [-1.,1.]:
  oval(Vector3(s*.77,.15,0),Vector3(.22,.34,2.41),"f4bb63",0.,raft)
  oval(Vector3(0,.28,1.53*s),Vector3(1.37,.53,1.31),"b85439",0.,raft).rotation.x=-s*.52
  rod(Vector3(s*.67,.17,.4),Vector3(s*1.69,-.29,1.22),.123,"613b29",raft)
 rod(Vector3(-.64,.13,-.58),Vector3(-.64,2.05,-.58),.088,"7b3931",raft)
 oval(Vector3(-.64,1.96,-.58),Vector3(.41,.58,.43),"ffcd4f",0.,raft)
 for i in 12:foam.append(oval(Vector3.ZERO,Vector3(.21,.055,.43),"a8fff7",0.,self))

func flush_to(parent):
 for g in groups.values():
  var first=get_child_count()
  batch(g[0],g[1],g[2])
  for t in get_children().slice(first):
   t.reparent(parent,false)
   t.visibility_range_end=78.
 groups.clear()

func set_course(site):
 if site==destination:return
 destination=site
 for n in route_land.get_children():n.free()
 rng.seed=2511 if site==Chart.DISH else 2512
 var data=Chart.COURSES[site]
 var end=Chart.point(data.gates[2]+5.1,site)
 sea.set_shader_parameter("basin",1. if site==Chart.DISH else 0.)
 sea.set_shader_parameter("landing",Vector2(end.x,end.z))
 var dish=site==Chart.DISH
 for i in 2:
  signals[i].position=Chart.point(data.gates[i],site)-Vector3.UP*.27
 for i in 6:pearls[i].position=Chart.pearl(i,site)
 for i in range(-5,35):
  var d=i*5.4
  for s in [-1.,1.]:
   var p=Chart.point(d,site)+Vector3(rng.randf_range(13.,34.)*s,-.4,rng.randf_range(-2.,2.))
   if p.distance_to(end)<16.:continue
   var h=rng.randf_range(8.,25.)
   var q=p+Vector3(1.5,h,-1.)
   rod(p,q,.26,"337c57")
   if i%3==0:
    oval(q,Vector3(1.4,5.1,1.4),"ac6337",-.15)
   else:
    oval(q,Vector3(12.9,.68,12.3),"399464",rng.randf_range(-.4,.4))
    if i%3==1:bloom(q,2.51)
   oval(p,Vector3(9.,4.,8.),"377459")
 for i in range(0,ceili(data.gates[2]/4.)+3):
  for s in [-1.,1.]:
   var p=Chart.point(i*4.+1.,site)+Vector3(s*rng.randf_range(7.,9.),-.28,0.)
   if p.distance_to(end)<14.:continue
   var a=rng.randf_range(.75,1.32)
   if (i+int(s))%3==0 and i>5:
    if dish:
     oval(p,Vector3(4.,1.21,4.),"d5eee1")
     torus(p+Vector3.UP*.39,1.5,.85,"2787b8")
     lantern(p+Vector3.UP*1.58,1.3)
    else:
     for j in 6:
      var v=p+Vector3(1.13*cos(j),-.32,1.16*sin(j))
      var q=v+Vector3(.21,rng.randf_range(1.91,6.4),.25)
      rod(v,q,.15,"417649")
      oval(q,Vector3(.51,1.38,.51),"af6336")
   else:
    pad_at(p,a)
    if i%3!=1:bloom(p,a*1.41)
    elif i>6:hut(p,.63)
 if dish:
  for d in data.gates.slice(0,2):
   var p=Chart.point(d+2.4,site)
   for i in 22:
    var a=PI*(i+.5)/22.
    var q=p+Vector3(cos(a)*5.69,sin(a)*5.69-.39,0)
    add_form("box",q,Vector3(.71,.91,.83),"357cbb" if i%5==1 else "e5f7e6",Vector3(0.,0.,a))
 for i in 54:
  var a=i*TAU/54.
  var v=Vector3(cos(a),0,sin(a))
  if v.z>.9:continue
  var p=end+v*14.-Vector3.UP*.22
  if dish:
   add_form("box",p,Vector3(1.05,2.,1.72),"fff1ce",Vector3(0,-a,0))
   add_form("box",p+Vector3.UP,Vector3(.92,.42,1.72),"3d8ddd",Vector3(0,-a,0))
   oval(p+Vector3.UP*.52-v*.56,Vector3(.36,.36,.36),"2787b8")
  elif i%3==0:
   pad_at(p,1.7)
   bloom(p,2.8)
  if i%6==0:hut(p-v*3.,.96)
 flush_to(route_land)

func update_bay(g,dt):
 var t=g.elapsed
 var active=g.stage>0 or g.site!=""
 var site=g.course()
 set_course(site)
 var here=Chart.point(g.distance,site)+Vector3.RIGHT*g.offset
 var bob=.047*sin(t*3.2)
 var flight=g.flight
 var day=fposmod(t/60.,1.)
 var dusk=smoothstep(.26,.52,day)*(1.-smoothstep(.55,.93,day))
 var night=dusk*.66 if g.stage>0 else 0.
 sea.set_shader_parameter("dusk",night)
 sea.set_shader_parameter("near_view",clampf(1.-log(g.factor)/log(100.),0.,1.))
 sea.set_shader_parameter("tide_time",t)
 big_world.visible=g.factor>2.4
 shore.visible=g.factor<49.
 route_land.visible=active
 raft.visible=g.factor<19.
 raft.position=here+Vector3.UP*bob
 raft.rotation=Vector3(.017*sin(t*3.1),g.facing,.032*sin(t*2.6)+g.roll*.1)
 for i in foam.size():
  var p=Vector3((1. if i%2 else -1.)*(.8+i*.087),-.236,1.+fposmod(i*.355+t*3.,4.))
  foam[i].position=here+p.rotated(Vector3.UP,g.facing)
  foam[i].visible=g.vel.length()>.4 and g.factor==1.
 port.position=Chart.port_at(site,flight)+Vector3.UP*(bob if flight==0. or flight>=Chart.FALL else 0.)
 shell.visible=flight<Chart.FALL or g.stage<3
 shell.scale.y=7.36+1.57*sin(PI*clampf(flight/1.55,0.,1.))
 port_light.scale=Vector3.ONE*(.83+.22*sin(t*4.))
 for i in shimmer.size():
  shimmer[i].scale=Vector3.ONE*(.153+.076*sin(i+3.3*t))
 pilot.animate(dt,Vector3.ZERO,true)
 pilot.parts[-1][3].rotation.z=-2.33+.39*sin(t*3.66)
 for person in spectators:person.animate(dt,Vector3.ZERO,true)
 old_post.visible=g.factor<37.
 jewel.material_override=tint("93ffdc" if g.stage>=3 else "ffcd4f")
 for i in 2:
  var s=-1. if i==0 else 1.
  floats[i].visible=g.stage>=3 and (g.broadcast or g.reunited)
  floats[i].position=port.position+Vector3(s*(5.1+.32*sin(t)),.08+bob,1.81+sin(i+t))
  signals[i].visible=g.stage>=3
  marker_lights[i].material_override=tint("93ffdc" if i<g.relay else "ffcd4f")
  marker_lights[i].scale=Vector3.ONE*(2.08+.13*sin(t*3.))
 for i in 6:
  pearls[i].visible=g.stage>=3 and not (g.collected&(1<<i)) and not g.reunited
  pearls[i].position.y=.98+.18*sin(i+t*3.)
  pearls[i].rotation.y=.34*sin(t+i)
 var delta=g.target()-g.distance
 for i in guide_lights.size():
  var d=(i+1)*1.42
  guide_lights[i].visible=absf(delta)>d and g.travel()
  if guide_lights[i].visible:
   var u=g.distance+signf(delta)*d
   guide_lights[i].position=Chart.point(u,site)+Vector3.UP*(-.197+.052*sin(i-t*3.8))
   guide_lights[i].scale.y=.103+.075*sin(i-t*4.)
 for i in tail.size():
  tail[i].visible=flight>0. and flight<Chart.FALL and flight>i*.047
  if tail[i].visible:tail[i].position=Chart.port_at(site,flight-i*.047)+Vector3(sin(i*5.)*.72,.07,.23)
 splash.visible=flight>1.54 and flight<2.61
 if splash.visible:
  splash.position=Chart.point(22.,site)-Vector3.UP*.23
  splash.scale=Vector3.ONE*(flight-1.52)*6.67
 for o in mist:
  o[0].visible=g.factor<12.
  o[0].position=here+o[1]+Vector3(sin(t+o[1].x),sin(2.*t+o[1].y)*.63,-8.)
 return night
