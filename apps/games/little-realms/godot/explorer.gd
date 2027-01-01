extends Node3D
# Parts are authored in joint-local metres. Child joints inherit the parent swing.
var stride = 0.0
var phase = 0.0
var time = 0.0
var parts = {}
var body
var head
# Opt-in for the garden and village player; scripted scenes keep their original poses.
var planted_gait=false
var boot_floor=Callable()
var run_blend=0.

func piece(lib, key, base, pivot):
 var n = MeshInstance3D.new()
 n.mesh = lib[key]
 n.name = key
 base.add_child(n)
 n.position = pivot
 return n

func assemble(lib):
 body = piece(lib,"body",self,Vector3.ZERO)
 head = piece(lib,"head",body,Vector3.UP*1.479)
 for side in [-1,1]:
  var hip = piece(lib,"thigh",self,Vector3(.115*side,.869,0))
  var knee = piece(lib,"shin",hip,Vector3.DOWN*.393)
  var shoe = piece(lib,"boot",knee,Vector3.DOWN*.36)
  var shoulder = piece(lib,"sleeve",body,Vector3(.238*side,1.344,0))
  var elbow = piece(lib,"wrist",shoulder,Vector3.DOWN*.274)
  parts[side]=[hip,knee,shoe,shoulder,elbow]

func animate(delta,velocity,grounded,run_intent=-1.,travel_distance=-1.):
 time+=delta
 var speed = velocity.length()
 var gait_target=lerpf(1.15,2.7,clampf(run_intent,0.,1.)) if travel_distance>=0. else 3.2
 stride=lerpf(stride,minf(1,speed/gait_target),1-exp(-13*delta))
 # The explicit gait is only used by the controllers that opt in.
 # Legacy cutscenes retain their exact timing.
 var target_run=clampf(run_intent,0.,1.) if grounded and speed>.1 else 0.
 run_blend=lerpf(run_blend,target_run,1.-exp(-9.*delta))
 if speed>.09:
  rotation.y=lerp_angle(rotation.y,atan2(-velocity.x,-velocity.z),1-exp(-17*delta))
 if planted_gait and grounded and run_intent>=0.:
  if travel_distance>=0.:
   # A stance sweeps .424 walk / .475 run model metres. Divide by
   # stance fraction to get the cycle length, then advance by distance.
   var cycle_length=lerpf(.424/.61,.475/.342,run_blend)*maxf(.18,stride)
   phase=fposmod(phase+TAU*travel_distance/cycle_length,TAU)
  else:
   phase=fposmod(phase+delta*lerpf(8.4,11.7,run_blend)*smoothstep(0.,.72,stride),TAU)
  step_pose()
  return
 phase+=delta*(6+speed*.96)*stride
 body.position=Vector3.ZERO
 head.rotation.x=0.
 head.rotation.z=0.
 var walk = stride if grounded else 0.0
 body.position.y=.009*sin(time*2.6)+walk*(.018*cos(phase*2)-.02)
 body.rotation.x=-.23*run_blend*walk
 body.rotation.y=walk*lerpf(.10,.16,run_blend)*sin(phase)
 body.rotation.z=.025*walk*cos(phase)
 head.rotation.y=-body.rotation.y*.74+.06*sin(time*.85)*(1-walk)
 for s in parts:
  var chain=parts[s]
  var swing=s*sin(phase)*walk
  var lift=maxf(0,s*cos(phase))*walk
  chain[0].rotation.x=.57*swing+.36*lift if grounded else .34+.24*s
  chain[1].rotation.x=-.09-.98*lift if grounded else -.61
  chain[2].rotation.x=-(chain[0].rotation.x+chain[1].rotation.x)*.86
  chain[3].rotation=Vector3(-.16-.55*swing,0,s*(.14 if grounded else .91))
  chain[4].rotation.x=.31+lerpf(.27,1.1,run_blend)*walk
 if planted_gait:
  # Correct the visual pelvis, never the world/root or stored coordinates.
  # The foot mesh boot extends below its pivot; measure its transformed bounds.
  for side in parts:parts[side][0].position.y=.869
  if grounded:
   var correction=clampf(-sole_height(),-.32,.32)
   for side in parts:parts[side][0].position.y+=correction
   body.position.y+=correction

func step_pose():
 var effort=stride*run_blend
 var sway=sin(phase)*stride
 var breath=sin(time*2.6)*(1.-stride)
 var loading=cos(2.*phase-2.14)
 var hips=.856+.006*breath-stride*lerpf(.026+.021*cos(2.*phase),.061+.043*loading,run_blend)
 var pivot=Vector3.UP*.869
 body.rotation=Vector3(-.024*stride-(.285+.021*loading)*effort-.008*breath,.16*stride*cos(phase+.32),.05*sway)
 body.position=Vector3(.022*sway,hips,0)-body.basis*pivot
 head.rotation=Vector3(-body.rotation.x*.73,-body.rotation.y*.75+.06*sin(time*.85)*(1.-stride),-.032*sway)
 for side in parts:
  var chain=parts[side]
  var cycle=fposmod(phase/TAU+(.5 if side<0 else 0.),1.)
  var stance=lerpf(.61,.342,run_blend)
  var swing=clampf((cycle-stance)/(1.-stance),0.,1.)
  var contact=minf(cycle/stance,1.)
  var walk=.212*(1.-2.*contact+2.*smoothstep(0.,1.,swing))
  var drive=.20-.475*contact-.078*sin(PI*minf(1.,swing/.48))
  drive+=.59*smoothstep(.22,.84,swing)-.115*smoothstep(.84,1.,swing)
  var forward=stride*lerpf(walk,drive,run_blend)
  var lift=sin(PI*swing)*stride
  var height=.125+lift*lerpf(.116,.37+.09*cos(PI*swing),run_blend)
  if boot_floor.is_valid():
   var rise=boot_floor.call(chain[0].position.x,forward,chain[2].mesh.get_aabb())
   height=maxf(height,.125+rise+lift*.035)
  var drop=hips-height
  var knee=-acos(clampf((drop*drop+forward*forward-.393*.393-.36*.36)/(2.*.393*.36),-1.,1.))
  var thigh=atan2(forward,drop)-atan2(.36*sin(knee),.393+.36*cos(knee))
  chain[0].position.y=hips
  chain[0].rotation=Vector3(thigh,0,0)
  chain[1].rotation.x=knee
  chain[2].rotation.x=-thigh-knee-lift*(.19+.94*run_blend)*(1.-swing)
  var pump=side*stride*cos(phase+lerpf(-.24,.36,run_blend))
  chain[3].rotation=Vector3(-.12-.17*effort-lerpf(.39,1.08,run_blend)*pump,0,side*(.13+.095*effort))
  chain[4].rotation.x=.32+.31*stride+.86*effort-.19*pump

func sole_height():
 var lowest=INF
 for side in parts:
  var chain=parts[side]
  var pose=chain[0].transform*chain[1].transform*chain[2].transform
  var bounds=chain[2].mesh.get_aabb()
  for x in [bounds.position.x,bounds.end.x]:
   for y in [bounds.position.y,bounds.end.y]:
    for z in [bounds.position.z,bounds.end.z]:
     lowest=minf(lowest,(pose*Vector3(x,y,z)).y)
 return lowest

var wings=[]
func make_wings():
 for s in [-1,1]:
  var hinge=Node3D.new()
  body.add_child(hinge)
  hinge.position=Vector3(.09*s,1.29,.21)
  hinge.visible=false
  wings.append(hinge)
  for i in 2:
   var blade=MeshInstance3D.new()
   var mesh=SphereMesh.new()
   mesh.radial_segments=20
   mesh.rings=10
   blade.mesh=mesh
   var tint=StandardMaterial3D.new()
   tint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
   tint.albedo_color=Color("c4ffebca" if i==0 else "ffe897dd")
   tint.emission_enabled=true
   tint.emission=tint.albedo_color
   tint.emission_energy_multiplier=.5
   blade.material_override=tint
   blade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   hinge.add_child(blade)
   blade.position=Vector3(.83*s,.36,0) if i==0 else Vector3(.59*s,-.16,.04)
   blade.scale=Vector3(1.79,.23,.085) if i==0 else Vector3(1.28,.18,.075)
   blade.rotation.z=s*(.42 if i==0 else -.27)

func flap(active):
 for i in wings.size():
  wings[i].visible=active
  if active:
   wings[i].rotation.y=(1.-2.*i)*(.43+.68*sin(18.*time))
