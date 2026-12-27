# Exercise the actual guide from arbitrary player positions, including the edge of the lamp.
# Run with a disposable user directory. This test does not read or write story saves.
extends SceneTree
func _initialize():
 call_deferred("exercise")

func exercise():
 var host=preload("res://journey.gd").new()
 host.testing=true
 var g=host.SCENES[5].new()
 host.game=g
 host.page=5
 g.journey=host
 root.add_child(g)
 g.dry=true
 g.set_process(false)
 var total=0
 for i in 8:
  g.stage=[0,0,2,2,2,3,3,4][i]
  g.route=[0,0,1,2,2,1,2,1][i]
  g.visit=3 if i==1 else 0
  g.flowers=1 if i==4 else 0
  for edge in [false,true]:
   var count=120 if edge else 90
   var rings=[2.36,2.65,3.31,4.21,5.25] if edge else [3.5,12.,18.5]
   for j in count:
    var a=j*TAU/count
    for r in rings:
     var start=Vector3(r*cos(a),0,r*sin(a))
     if edge:start+=g.Village.TOWER
     if not g.safe(start):continue
     g.hero.position=start
     g.vel=Vector3.ZERO
     g.walking=true
     total+=1
     for k in 470:
      g.advance(.028,Vector2.ZERO)
      if not g.walking:break
     if not g.near_goal():
      push_error("Unreachable %s from %s"%[g.goal(),start])
      quit(1)
      return
 print("PASS P05 routes ",total)
 for obj in [host.garden,host.layer,host.cover,host.book,host.ledger,host.tag,host.heading,host]:obj.free()
 quit()
