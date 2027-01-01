extends SceneTree
const Home=preload("res://estate.gd")
const Map=preload("res://basin.gd")
class Session extends "res://journey.gd":
 func _ready():testing=true
func _initialize():call_deferred("run")
func run():
 Home.prepare()
 var center=Vector2(-10.4,-5.42)
 var p=center+Vector2(.29,0.)
 assert(Home.ray_blocked(p,.34*1.18,.002))
 assert(not Home.ray_blocked(p,.08,.002))
 assert(Home.permits(p,false))
 var host=Session.new()
 root.add_child(host)
 host.launch(4)
 host.build_book()
 var g=host.game
 g.set_process(false)
 g.factor=Home.TINY
 g.big=false
 var focus=Map.xyz((center+Vector2(.33,0.))*Home.U)+Vector3.UP*.34*1.18*Home.U
 g.hero.position=focus
 var length=2.5
 var arm=g.estate_camera_arm(focus,Vector3.LEFT,length,false)
 assert(arm>0. and arm<length)
 var sample=focus+Vector3.LEFT*arm
 assert(not Home.ray_blocked(Map.flat(sample)/Home.U,sample.y/Home.U,.002))
 assert(is_equal_approx(g.estate_camera_arm(focus,Vector3.RIGHT,length,false),length))
 print("PASS F02 camera rim, foot clearance and refined ray; arm ",arm)
 host.free()
 quit()
