# No writes to the player's slots. Exercise the guide, collision and defence.
extends SceneTree

class Trial extends "res://journey.gd":
 func _ready():
  testing=true

func _initialize():
 call_deferred("run_paths")

func run_paths():
 var host=Trial.new()
 root.add_child(host)
 host.launch(6)
 host.build_book()
 var g=host.game
 g.set_process(false)
 # Simulate the two independent fingers. Looking must not release the stick.
 var finger=InputEventScreenTouch.new()
 finger.index=0
 finger.pressed=true
 finger.position=Vector2(125,592)
 g._unhandled_input(finger)
 var movement=InputEventScreenDrag.new()
 movement.index=0
 movement.position=Vector2(210,592)
 g._unhandled_input(movement)
 finger.index=1
 finger.position=Vector2(917,366)
 g._unhandled_input(finger)
 var look=InputEventScreenDrag.new()
 look.index=1
 look.relative=Vector2(53,21)
 g._unhandled_input(look)
 assert(g.stick.x>.9 and g.yaw<-.19 and g.pitch>.3)
 finger.pressed=false
 for i in 2:
  finger.index=i
  g._input(finger)
 assert(g.stick==Vector2.ZERO and g.finger==-1 and g.look_id==-1)
 # A failed dodge brings the whole team back. The same collision can be blocked.
 for defend in [false,true]:
  g.vane=PI/2./1.18
  g.hero.position=Vector3(0,14,47)
  if defend:g.other()
  g.advance(.016,Vector2.ZERO)
  if defend:assert(g.blocked and g.hero.position.z<48.)
  else:assert(g.hit and g.hero.position==g.TreeTop.BEGIN and g.moc.position.distance_to(g.hero.position)<3.)
 print("PASS P06 touch, look, retreat and hook")
 var count=0
 var misses=0
 var guards=0
 var stops=0
 var max_gap=0.
 for stage in [0,2,3,4]:
  g.stage=stage
  g.rescued=stage>=3
  for i in 96:
   var a=i*TAU/96.
   var r=[.91,.46,.82][i%3]
   var origin=g.TreeTop.TOP+Vector3(11.5*cos(a),0,15.*sin(a))*r
   if stage==0:origin=g.TreeTop.BEGIN
   if stage==4:origin=Vector3(cos(a),0,sin(a))*[3.4,12.,17.9][i%3]
   if not g.valid_point(origin):continue
   g.vane=a*2.
   g.route=1+i%2
   g.scraps=i%3
   g.hero.position=origin
   g.arrange()
   g.reset_input()
   g.hit=false
   g.shield=0.
   g.blocked=false
   g.walking=true
   count+=1
   if stage==0 and i%2==0:g.other()
   for k in 460:
    g.advance(.028,Vector2.ZERO)
    if not g.walking:break
   if not g.near_goal():
    misses+=1
    print("MISS ",stage," ",i," ",origin," -> ",g.hero.position)
   if g.blocked:guards+=1
   if g.hit:stops+=1
   for k in 35:g.advance(.028,Vector2.ZERO)
   max_gap=maxf(max_gap,g.hero.position.distance_to(g.moc.position))
   if g.rescued:max_gap=maxf(max_gap,g.hero.position.distance_to(g.van.position))
 print("PATHS ",count," MISSES ",misses," DEFLECT ",guards," RETREAT ",stops," MAX GAP ",max_gap)
 var ok=misses==0 and guards>0 and max_gap<3.8
 host.free()
 quit(0 if ok else 1)
