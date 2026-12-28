extends SceneTree
const Estate=preload("res://estate.gd")
const Map=preload("res://basin.gd")
const W=preload("res://floodplain.gd")
class Host extends "res://journey.gd":
 func _ready():testing=true
var host=Host.new()
var g
var tour
var q
var frames=0

func _initialize():call_deferred("run")

func enter():
 host.launch(4)
 g=host.game
 g.set_process(false)
 tour=g.outing
 q=tour.guard

func reload_game():
 g.save_game()
 var bytes=host.logbook.encode_to_text()
 host.logbook.clear()
 assert(host.logbook.parse(bytes)==OK)
 enter()
 tick()

func tick(motion=Vector2.ZERO):
 g.advance(.025,motion)
 g.refresh(false,.025)
 if tour.kind==8:assert(W.supported(tour.local,mini(3,q.stage+1)))
 assert(g.hero.position.is_finite() and g.camera.position.is_finite())
 frames+=1

func settle():
 for i in 3000:
  tick()
  if not g.walking and g.anim=="" and q.next_target.is_empty():return
 assert(false,"Route took too long")

func begin():
 g.guide()
 settle()
 assert(q.phase=="battle")
 assert(tour.zone.opposition[q.stage].visible)
 assert(q.rival==q.FOE_HP[q.stage])

func take_battle():
 var idx=q.stage
 if idx==2:
  g.guide()
  assert(q.rival==q.FOE_HP[idx] and q.arrow==0.)
 var blocks=0
 for i in 1800:
  tick()
  if q.attack=="mark" and q.clock<.58 and q.refill<=0.:
   q.defend()
   assert(q.shield>0.)
   blocks+=1
  if q.phase!="battle":break
  if q.exposed() and q.cooldown<=0.:g.guide()
 assert(q.phase=="safe" and q.rival==0)
 if idx==2:assert(blocks>0)
 # Rapid taps used for shooting must not confirm the reward.
 g.guide()
 assert(q.phase=="safe" and q.stage==idx)
 for i in 34:tick()
 g.guide()
 tick()
 assert(q.stage==idx+1 and q.medals>=0)
 for i in 50:tick()
 for i in mini(q.stage,2):
  assert(tour.zone.convoy[i].visible and not tour.zone.trapped[i].visible)
 if q.stage<3:assert(tour.zone.crossings[q.stage].visible)

func run():
 root.add_child(host)
 enter()
 host.build_book()
 g.arrive_home()
 g.change_pace()
 tour.light.evening=true
 tour.items[1]=1
 g.save_game()
 var page=host.bridge_state()
 page.erase_section("riverguard")
 host.logbook.set_value("pages","4",page.encode_to_text())
 enter()
 assert(tour.light.evening and tour.completed(1) and not q.won)
 g.toggle_map(true)
 assert(g.atlas.fruit.size()==4)
 g.atlas.to_fruit(2)
 settle()
 assert(g.where().distance_to(Map.mark(36))<.01 and tour.near()==10)
 var at=g.where()
 var yaw=g.yaw
 var yard=g.grove
 var f=g.factor
 var fov=g.camera.fov
 g.guide()
 settle()
 assert(not g.big and is_equal_approx(f/g.factor,100.))
 assert(g.where()==at and g.yaw==yaw and yard==g.grove and fov==g.camera.fov)
 g.guide()
 tick()
 assert(tour.kind==8 and q.phase=="pick" and q.choices[2].visible)
 q.choose(0)
 tick()
 assert(q.hp==6)
 var old=tour.local
 for i in 28:tick(Vector2.RIGHT)
 assert(tour.local.distance_to(old)>2.)
 g.toggle_map()
 assert(g.paused and not q.guard_btn.visible)
 var prev=q.clock
 for i in 15:tick()
 assert(q.clock==prev)
 g.resume()
 begin()
 g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
 assert(g.paused)
 var frozen=q.clock
 for i in 11:tick()
 assert(q.clock==frozen)
 g.resume()
 for i in 1100:
  tick()
  if q.phase=="lost":break
 assert(q.phase=="lost" and q.hp==0 and q.stage==0)
 g.guide()
 tick()
 assert(q.phase=="trail" and q.hp==6)
 begin()
 take_battle()
 reload_game()
 assert(q.stage==1 and tour.kind==8 and q.clan==0 and q.phase=="trail")
 begin()
 take_battle()
 # Walk back over both restored bridges and rejoin from the first platform.
 for goal in [W.BANK[1],W.BANK[0]]:
  for i in 160:
   var gap=goal-tour.local
   if gap.length()<.23:break
   tick(gap.normalized().rotated(g.orbit))
  assert(tour.local.distance_to(goal)<.24)
 begin()
 for i in 1000:
  tick()
  if q.phase=="lost":break
 assert(q.phase=="lost" and q.stage==2)
 reload_game()
 assert(q.phase=="trail" and q.stage==2 and q.hp==q.LIFE[q.clan])
 g.resize_here()
 tick()
 assert(tour.kind==0 and g.where().distance_to(at)<.01 and not q.won)
 g.guide()
 tick()
 assert(q.phase=="trail" and q.stage==2)
 begin()
 take_battle()
 assert(q.won and q.medals==1 and g.grove.home.victory_arch.visible)
 reload_game()
 assert(q.phase=="won" and q.won)
 for k in [1,2]:
  q.replay()
  tick()
  assert(q.won and q.stage==0 and q.clan==-1)
  q.choose(k)
  assert(q.hp==q.LIFE[k])
  for j in 3:
   begin()
   if j==0 and k==2:
    var full=q.hp
    for i in 390:
     tick()
     if q.hp<full:break
    assert(q.hp==full-2)
    for i in 450:
     tick()
     if q.attack=="mark" and q.clock<.51 and q.refill<=0.:q.defend()
     if q.hp==full:break
    assert(q.hp==full)
   if j==2 and k==1:
    for i in 230:
     tick(Vector2.RIGHT if q.attack=="mark" else Vector2.ZERO)
     if q.attack=="low":break
    assert(q.hp==q.LIFE[k] and q.attack=="low" and q.exposed())
    for i in 130:tick()
   take_battle()
 assert(q.medals==7 and q.lead==2)
 g.guide()
 tick()
 assert(tour.kind==0 and tour.allowed_mounts().has(1) and not tour.completed(2))
 tour.cycle_mount()
 tick()
 assert(tour.mount==1 and tour.followers[0].visible)
 reload_game()
 assert(tour.mount==1 and q.medals==7 and q.won and tour.completed(1) and not tour.completed(5))
 assert(tour.leaders[2]==tour.mounts[1] and tour.leaders[2].visible)
 tour.cycle_mount()
 g.resize_here()
 settle()
 assert(g.big and g.where().distance_to(at)<.01)
 g.arrive_home()
 q.at_post()
 assert(g.big and tour.near()==10 and q.won and tour.light.evening)
 g.set_pin(30)
 settle()
 g.guide()
 settle()
 g.guide()
 tick()
 assert(tour.kind==2 and tour.completed(1) and not tour.completed(2))
 # Rescue the worker. Test real attacks in the old colony while carrying the horn.
 for i in 1000:
  if tour.battle:break
  if tour.target==null:g.guide()
  tick()
 assert(tour.battle and tour.ward)
 for i in 450:
  if tour.target==null and tour.local.distance_to(tour.foe)>2.89:g.guide()
  tick()
  if not tour.ward:break
 assert(not tour.ward and tour.health==5)
 print("RIVERGUARD_FRAMES ",frames)
 host.free()
 print("PASS colony, camera, rescue, combat, clans, restore, horn and replay")
 quit()
