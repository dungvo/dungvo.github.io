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

func animate(delta,velocity,grounded,run_intent=-1.):
 time+=delta
 var speed = velocity.length()
 stride=lerpf(stride,minf(1,speed/3.2),1-exp(-13*delta))
 # The explicit gait is only used by the controllers that opt in.
 # Legacy cutscenes retain their exact timing.
 var target_run=clampf(run_intent,0.,1.) if grounded and speed>.1 else 0.
 run_blend=lerpf(run_blend,target_run,1.-exp(-9.*delta))
 phase+=delta*(lerpf(6.8,11.9,run_blend) if run_intent>=0. else 6+speed*.96)*stride
 if speed>.09:
  rotation.y=lerp_angle(rotation.y,atan2(-velocity.x,-velocity.z),1-exp(-17*delta))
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
  chain[0].rotation.x=(lerpf(.48,.88,run_blend) if run_intent>=0. else .57)*swing+(lerpf(.25,.51,run_blend) if run_intent>=0. else .36)*lift if grounded else .34+.24*s
  chain[1].rotation.x=-.09-(lerpf(.83,1.46,run_blend) if run_intent>=0. else .98)*lift if grounded else -.61
  chain[2].rotation.x=-(chain[0].rotation.x+chain[1].rotation.x)*.86
  chain[3].rotation=Vector3(-.16-(lerpf(.48,.91,run_blend) if run_intent>=0. else .55)*swing,0,s*(.14 if grounded else .91))
  chain[4].rotation.x=.31+lerpf(.27,1.1,run_blend)*walk
 if planted_gait:
  # Correct the visual pelvis, never the world/root or stored coordinates.
  # The foot mesh boot extends below its pivot; measure its transformed bounds.
  for side in parts:parts[side][0].position.y=.869
  if grounded:
   var correction=clampf(-sole_height(),-.32,.32)
   for side in parts:parts[side][0].position.y+=correction
   body.position.y+=correction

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
