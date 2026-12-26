extends Node3D
# Parts are authored in joint-local metres. Child joints inherit the parent swing.
var stride = 0.0
var phase = 0.0
var time = 0.0
var parts = {}
var body
var head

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

func animate(delta,velocity,grounded):
 time+=delta
 var speed = velocity.length()
 stride=lerpf(stride,minf(1,speed/3.2),1-exp(-13*delta))
 phase+=delta*(6+speed*.96)*stride
 if speed>.09:
  rotation.y=lerp_angle(rotation.y,atan2(-velocity.x,-velocity.z),1-exp(-17*delta))
 var walk = stride if grounded else 0.0
 body.position.y=.009*sin(time*2.6)+walk*(.018*cos(phase*2)-.02)
 body.rotation.y=walk*.10*sin(phase)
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
  chain[4].rotation.x=.31+.27*walk
