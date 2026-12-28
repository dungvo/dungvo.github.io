extends SceneTree
const Estate=preload("res://estate.gd")
const Map=preload("res://basin.gd")
const World=preload("res://festival.gd")
class Session extends "res://journey.gd":
 func _ready():testing=true
var host=Session.new()
var g
var tour
var quest
var frames=0

func _initialize():call_deferred("run")

func open():
 host.launch(4)
 g=host.game
 g.set_process(false)
 tour=g.outing
 quest=tour.light

func tick(input=Vector2.ZERO):
 g.advance(.025,input)
 g.refresh(false,.025)
 assert(g.hero.position.is_finite() and g.camera.position.is_finite())
 frames+=1

func settle():
 for i in 3500:
  tick()
  if not g.walking and g.anim=="" and tour.target==null and quest.jump<0.:return
 assert(false,"Movement time exceeded")

func tap():
 g.guide()
 settle()

func restore():
 var state=[tour.kind,quest.stage,quest.rung,quest.evening,quest.finished]
 g.save_game()
 var data=host.logbook.encode_to_text()
 host.logbook.clear()
 assert(host.logbook.parse(data)==OK)
 open()
 assert([tour.kind,quest.stage,quest.rung,quest.evening,quest.finished]==state)
 tick()

func listen():
 g.guide()
 tick()
 assert(quest.solving)
 var seen=[]
 for i in 260:
  if quest.lit_id()>=0 and (seen.is_empty() or seen.back()!=quest.lit_id()):seen.append(quest.lit_id())
  if quest.playhead<0.:break
  tick()
 assert(quest.playhead<0. and seen==quest.TUNES[quest.stage])
 return seen

func jump_on(green):
 for i in 250:
  if quest.safe()==green:break
  tick()
 assert(quest.safe()==green)
 var n=quest.rung
 g.guide()
 assert(quest.jump>=0.)
 var ground=g.hero.position.y
 for i in 15:tick()
 assert(g.hero.position.y>ground+.29)
 settle()
 assert(quest.rung==n+int(green))
 assert(g.hero.position.distance_to(tour.anchor+World.seed_position(quest.rung,quest.clock)*Estate.TINY)<.002)

func run():
 root.add_child(host)
 open()
 host.build_book()
 g.arrive_home()
 g.change_pace()
 # Old journey restored without the new section, preserving a collected needle.
 tour.items[1]=1
 g.things["tv"]=true
 g.save_game()
 var page=host.bridge_state()
 page.erase_section("festival")
 host.logbook.set_value("pages","4",page.encode_to_text())
 open()
 assert(tour.completed(1) and g.things.has("tv") and g.running and not quest.finished)
 print("FEST_MIGRATION r4 needle, TV and run")
 g.toggle_map(true)
 assert(g.atlas.fruit[0].visible)
 g.atlas.to_fruit(1)
 settle()
 assert(g.where().distance_to(Map.mark(35))<.04 and tour.near()==7)
 var p=g.where()
 var dir=g.yaw
 quest.switch_hour()
 for i in 50:tick()
 assert(g.where()==p and g.yaw==dir and quest.exposure>.98)
 tap()
 assert(not g.big and g.where()==p and not quest.won(6))
 tap()
 assert(g.where().distance_to(Map.mark(34))<.03 and g.big and tour.near()==6)
 p=g.where()
 dir=g.yaw
 var view=g.camera.fov
 var scene=g.grove
 var h=g.factor
 tap()
 assert(g.grove==scene and is_equal_approx(h/g.factor,100.) and g.where()==p and g.yaw==dir and view==g.camera.fov)
 tap()
 assert(tour.kind==6 and not scene.visible and tour.zone.chimes.size()==3)
 tap()
 assert(tour.local.distance_to(World.DAIS)<.16)
 listen()
 quest.press(1)
 assert(quest.stage==0 and quest.entry==0)
 for id in listen():quest.press(id)
 assert(quest.stage==1)
 restore()
 assert(quest.stage==1 and not quest.won(6))
 g.toggle_map()
 assert(g.paused and not quest.display.visible)
 g.resume()
 for id in listen():quest.press(id)
 assert(quest.won(6) and not quest.finished)
 tick()
 assert(quest.replay_btn.visible)
 quest.challenge()
 for i in 212:tick()
 assert(quest.solving and quest.memory.size()==4 and quest.playhead<0.)
 for id in quest.memory.duplicate():quest.press(id)
 assert(quest.best==4 and quest.won(6))
 tap()
 assert(tour.kind==0 and g.where().distance_to(p)<.05 and g.grove.visible and quest.yard.guide_bug.visible)
 restore()
 assert(quest.yard.guide_bug.visible)
 quest.go_fruit()
 settle()
 assert(g.big and tour.near()==7)
 tap()
 tap()
 assert(tour.kind==7 and tour.zone.pads.size()==5 and quest.rung==0)
 jump_on(false)
 jump_on(true)
 jump_on(true)
 g.guide()
 for i in 14:tick()
 restore()
 assert(quest.rung==2 and quest.jump<0.)
 jump_on(true)
 jump_on(true)
 assert(quest.rung==4 and not quest.finished)
 tap()
 assert(quest.finished and quest.evening and tour.zone.surprise.visible)
 assert(quest.replay_btn.visible)
 quest.challenge()
 tick()
 assert(quest.racing and quest.rung==0)
 for i in 4:jump_on(true)
 assert(not quest.racing and quest.personal_best==4 and quest.best==4)
 restore()
 assert(quest.best==4 and quest.personal_best==4)
 quest.challenge()
 tick()
 assert(quest.rung==0)
 g.save_game()
 open()
 assert(quest.rung==4 and quest.finished and not quest.racing)
 tick()
 tap()
 assert(g.big and tour.kind==0 and g.where().distance_to(Map.mark(17))<.02)
 assert(quest.yard.pond_blossoms.visible and tour.items[5]==0)
 tap()
 assert(g.where().distance_to(Map.mark(29))<.02)
 g.resize_here()
 settle()
 var start=g.where()
 quest.boost()
 for i in 18:tick(Vector2.DOWN)
 assert(quest.glow_run>.1 and start.distance_to(g.where())>4.2 and quest.rest>0.)
 var prior=quest.rest
 quest.boost()
 assert(quest.rest==prior)
 g.arrive_home()
 quest.switch_hour()
 for i in 55:tick()
 assert(not quest.yard.pond_blossoms.visible and quest.finished)
 restore()
 assert(not quest.evening and quest.finished and tour.completed(1))
 for id in [34,35]:
  g.arrive_home()
  g.set_pin(id)
  settle()
  tap()
  tap()
  assert(quest.won(tour.kind))
  g.resize_here()
  tick()
  assert(tour.kind==0)
 print("FEST_FRAMES ",frames)
 host.free()
 print("PASS festival, memory, jump, rescue, return, night and upgrade")
 quit()
