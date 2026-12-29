extends SceneTree
const Chart=preload("res://tide_chart.gd")
class Session extends "res://journey.gd":
 func _ready():testing=true
var host=Session.new()
var g
var frames=0
func _initialize():call_deferred("run")

func load_tide():
 host.launch(10)
 g=host.game
 g.set_process(false)
 assert(g.grove.port.get_child_count()>15 and g.grove.pilot.get_parent()==g.grove.port)
 assert(g.grove.port.name==Chart.PORT and g.grove.pilot.name==Chart.PILOT)
 assert(g.grove.find_children("drift_harbor","Node3D",true,false).size()==1)
 assert(g.grove.find_children("mien","Node3D",true,false).size()==1)

func tick(n=1,motion=Vector2.ZERO):
 for i in n:
  g.advance(.025,motion)
  g.refresh(false,.025)
  frames+=1
  assert(g.hero.position.is_finite() and g.camera.position.is_finite())

func restore_tide():
 g.save_game()
 var txt=host.logbook.encode_to_text()
 host.logbook.clear()
 assert(host.logbook.parse(txt)==OK)
 load_tide()
 tick()

func size_change():
 var old=g.factor
 var pos=g.hero.position
 var angle=g.yaw
 var cam=g.camera
 g.guide()
 assert(g.zoom_time>0.)
 tick(40)
 assert(absf(g.factor-10.)<.001)
 tick(42)
 assert(g.camera==cam and is_equal_approx(g.yaw,angle) and not is_equal_approx(g.factor,old))
 assert(g.hero.position.distance_to(pos)<.0001 and g.camera.fov==55.)

func sail(help=false):
 if help:g.other()
 else:g.guide()
 assert(g.walking)
 for j in 960:
  tick()
  if not g.walking:break
 assert(g.near() and not g.walking)

func signals(which):
 g.guide()
 assert(g.tuning and g.relay==which and g.board.visible)
 var code=g.expected()
 var last=g.elapsed
 tick(50)
 assert(last==g.elapsed)
 g.send(code[0]%3+1)
 assert(g.echo.is_empty() and g.board.reveal)
 g.board.keys[code[0]-1].pressed.emit()
 assert(g.echo.size()==1)
 restore_tide()
 assert(g.echo.size()==1 and g.tuning)
 g.board.close_chart()
 g.guide()
 for i in range(1,code.size()):
  g.board.clue()
  g.board.keys[code[i]-1].pressed.emit()
 tick(15)
 assert(not g.tuning and g.echo.is_empty())

func course(site,by_hand,public_signal):
 if site==Chart.DISH:g.guide()
 else:g.other()
 assert(g.site==site)
 g.yaw=.14
 restore_tide()
 assert(is_equal_approx(g.yaw,.14))
 g.guide()
 tick(22)
 restore_tide()
 assert(g.stage==0 and g.factor==100.)
 size_change()
 tick(18,Vector2(.24,-.82))
 var d=g.distance
 restore_tide()
 assert(d>0. and is_equal_approx(g.distance,d))
 sail()
 g.guide()
 assert(g.talking)
 var t=g.elapsed
 tick(20)
 assert(g.elapsed==t)
 if public_signal:g.other()
 else:g.guide()
 assert(g.stage==2 and g.broadcast==public_signal)
 restore_tide()
 g.show_menu()
 t=g.elapsed
 tick(45)
 assert(g.elapsed==t)
 g.resume()
 host.toggle_book()
 tick(64)
 assert(g.elapsed==t)
 host.toggle_book()
 g._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
 tick(30)
 assert(g.elapsed==t)
 g._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
 if by_hand:g.guide()
 else:
  for i in 3780:g.advance(.025,Vector2.ZERO)
  restore_tide()
  assert(g.flight==0. and g.deadline-g.elapsed<2.)
  tick(75)
 assert(g.flight>0. and g.by_hand==by_hand)
 tick(84)
 var f=g.flight
 restore_tide()
 assert(g.flight>f and g.flight-f<.03 and Chart.berth(g)=="current")
 var old_port=g.grove.port
 var pilot=g.grove.pilot
 tick(180)
 assert(g.grove.port==old_port and g.grove.pilot==pilot and g.stage==3 and Chart.berth(g)==site)
 var stamp=g.landed
 var point=g.grove.port.position
 restore_tide()
 tick(25)
 assert(g.grove.port.position.distance_to(point)<.2 and is_equal_approx(stamp,g.landed))
 assert(g.grove.port.position.x<0. if site==Chart.DISH else g.grove.port.position.x>0.)
 for i in 2:
  sail(by_hand)
  signals(i)
 assert(g.stage==4)
 sail(by_hand)
 if public_signal:g.guide()
 else:signals(2)
 assert(g.reunited and g.history.has(site) and g.history[site].pilot==Chart.PILOT)
 if by_hand:assert(g.count_pearls()==6)
 restore_tide()
 assert(g.reunited and g.history[site].public==public_signal)
 sail()
 size_change()
 assert(g.stage==5 and g.paused and host.earned(10))
 restore_tide()
 assert(g.stage==5 and g.paused)
 print("PASS TIDE LEG ",site," ",g.count_pearls()," pearls")

func run():
 root.add_child(host)
 load_tide()
 host.build_book()
 assert(host.entries.size()==host.SCENES.size())
 assert(Chart.date(60.,Chart.PORT)=="N2  06:00" and Chart.date(60.,"leaf_post")=="N1  12:00")
 assert(Chart.PEOPLE[Chart.HOME].pilot==Chart.PILOT)
 course(Chart.DISH,true,false)
 host.replay()
 assert(g.stage==0 and g.history.size()==1 and host.earned(10))
 course(Chart.LAKE,false,true)
 assert(g.history.size()==2)
 host.outside()
 await process_frame
 await process_frame
 assert(host.page==4 and host.game.outing.near()==4 and host.game.tide_btn.visible and host.game.tide_berth=="Hồ Súng")
 host.game.tide_btn.pressed.emit()
 await process_frame
 await process_frame
 assert(host.page==10 and host.game.history.size()==2 and host.game.paused)
 host.free()
 print("PASS tide, clocks, one port, both destinations, signals, reload and return ",frames)
 quit()
