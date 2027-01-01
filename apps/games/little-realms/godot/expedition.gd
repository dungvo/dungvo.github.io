extends Node3D
# A reversible visit. The page always stores an outdoor anchor, never a room-local position.
const Art=preload("res://terrarium.gd")
const Plan=preload("res://estate.gd")
const Map=preload("res://basin.gd")
const SCALE=Plan.TINY
const ARRIVAL=[0.,0.,5.82,3.05,7.32,7.54]
const LABELS=["","Kim bạc","Huy hiệu Kiến","Mật ổi","Vảy ngọc","Dấu khóa"]
const SITES=[12,13,14,15,16]
const NAMES=["Ghế và bàn học","Thành Kiến","Ruột ổi hồng","Ao hoa súng","Cống phòng tắm"]
const RIDE=["Đi bộ","Kiến đỏ","Chuồn chuồn","Cá khoang"]
var light=preload("res://starlight.gd").new()
var guard=preload("res://riverguard.gd").new()
var game
var zone
var riders
var mounts=[]
var wild_dragon
var shadow
var followers=[]
var leaders={}
var ward=false
var blade
var star
var kind=0
var anchor=Vector3.ZERO
var angle=0.
var slope=0.
var local=Vector2.ZERO
var step_id=0
var level=0
var climbing=[]
var chair=0
var target=null
var auto_next=-1
var mount=0
var lift=0.
var items=[0,0,0,0,0,0]
var befriended=false
var battle=false
var health=5
var foe=Vector2.ZERO
var hurt=0.
var blink=0.
var wait=0.
var swing=0.
var enemy_hp=3
var flight=0.
var mount_button=Button.new()
var quest_button=Button.new()
var held_view=0

func init(c):
 game=c
 add_child(light)
 light.install(c,self)
 add_child(guard)
 guard.install(c,self)
 riders=Art.new()
 add_child(riders)
 riders.setup(c.grove.home)
 riders.scale=Vector3.ONE
 mounts.append(null)
 for id in [0,4,7]:
  var animal=riders.bug(riders,id,Vector3.ZERO,SCALE*(1.09 if id==0 else 1.19))
  animal.hide()
  mounts.append(animal)
 leaders[0]=mounts[1]
 for i in 3:
  var ally=riders.bug(riders,1 if i!=1 else 2,Vector3.ZERO,SCALE*.67)
  ally.hide()
  followers.append(ally)
 wild_dragon=riders.bug(riders,4,Vector3.ZERO,SCALE*1.17)
 wild_dragon.hide()
 shadow=riders.o(0,0,0,1.09,.019,.73,"603d33",Vector3.ZERO,riders)
 shadow.hide()
 blade=riders.node(c.hero)
 riders.b(.0,.046,.0,.064,.418,.061,"e9a040",Vector3.ZERO,blade)
 riders.b(0,.219,0,.281,.072,.074,"ffde6f",Vector3.ZERO,blade)
 riders.b(0,.665,0,.094,.848,.056,"83f4fa",Vector3.ZERO,blade)
 star=riders.node(self)
 riders.o(0,0,0,.146,.146,.146,"fffebb",Vector3.ZERO,star)
 riders.circle(star,Vector3.ZERO,.252,"ffdf75")
 star.hide()
 c.button(c.hud,mount_button,"Cưỡi kiến",cycle_mount)
 c.button(c.hud,quest_button,"Nhiệm vụ",hint_route)
 for b in [mount_button,quest_button]:
  b.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
  b.grow_vertical=Control.GROW_DIRECTION_BEGIN
  b.custom_minimum_size=Vector2(182,76)
  b.hide()
 mount_button.position+=Vector2(261,-144)
 quest_button.position+=Vector2(261,-236)

func completed(k):
 return items[k]>=[0,1,4,3,4,1][k]

func destination():
 for i in range(1,5):
  if not completed(i):return i
 if not befriended:return 4
 if not completed(5):return 5
 return 0

func rewards():
 var names=[]
 for i in range(1,6):
  if completed(i):names.append(LABELS[i])
 if befriended:names.append("Bạn chuồn chuồn")
 if light.won(6):names.append(light.rewards())
 if guard.won:names.append("Tù và Kiến")
 if game.swim_skill:names.append("Bơi qua khe lá")
 if game.journey.earned(9):names.append("Kính mạch")
 if names.is_empty():return "Tìm kim bạc ở phòng của bé."
 var text=""
 for i in names.size():
  if i>0:text+=("  •  " if i%3 else "\n")
  text+=names[i]
 return text

func record(cfg):
 light.save(cfg)
 guard.record(cfg)
 var data={"version":1,"visit":kind,"where":local,"rewards":items,"tier":level,"chair":chair,"bond":befriended,"mount":mount,"return_yaw":angle,"return_pitch":slope,"return_view":held_view}
 for k in data:cfg.set_value("orchard",k,data[k])

func restore(cfg):
 light.restore(cfg)
 guard.restore(cfg)
 var raw=cfg.get_value("orchard","rewards",[])
 if raw is Array and raw.size()==6:
  for i in range(1,6):items[i]=clampi(int(raw[i]),0,[0,1,4,3,4,1][i])
 befriended=cfg.get_value("orchard","bond",false)==true and completed(3) and completed(4)
 if game.big:return
 var visiting=clampi(int(cfg.get_value("orchard","visit",0)),0,8)
 if visiting==7 and not light.won(6):visiting=0
 var m=clampi(int(cfg.get_value("orchard","mount",0)),0,3)
 if visiting==1:
  chair=clampi(int(cfg.get_value("orchard","chair",0)),0,2)
  level=clampi(int(cfg.get_value("orchard","tier",0)),0,2)
  if level==0:visiting=0
 if visiting!=0:
  var look=game.yaw
  var pitch=game.pitch
  var view=game.mode
  enter(visiting,true)
  if kind!=visiting:return
  angle=float(cfg.get_value("orchard","return_yaw",0.))
  slope=clampf(cfg.get_value("orchard","return_pitch",.23),-.85,.98)
  held_view=clampi(int(cfg.get_value("orchard","return_view",0)),0,2)
  game.yaw=look
  game.pitch=pitch
  game.mode=view
  var at=cfg.get_value("orchard","where",Vector2.ZERO)
  if at is Vector2 and at.is_finite() and kind not in [7,8]:local=restrict(at)
  place()
 if m in allowed_mounts():mount=m
 print("ORCHARD_RESTORE ",kind," ",items," ",mount)

func free_zone():
 if zone:
  zone.free()
  zone=null
 game.grove.show()
 if game.world_env:
  game.world_env.background_color=Color("ffe59a")
  game.world_env.fog_light_color=Color("afd9d5")
  game.world_env.fog_density=.0042
  game.world_env.ambient_light_energy=.47

func clear():
 guard.hide_controls()
 game.hero.rotation.z=0.
 light.reset_action()
 if kind!=0:
  game.hero.position=anchor
  game.yaw=angle
  game.pitch=slope
  game.mode=held_view
  game.orbit=angle
  game.tilt=slope
 free_zone()
 kind=0
 level=0
 mount=0
 lift=0.
 target=null
 battle=false
 climbing.clear()
 star.hide()
 game.reset_input()
 auto_next=-1
 game.pin=-1
 game.arm_limit=INF
 game.hero.visible=true
 game.hero.rotation.y=game.yaw
 game.hint_time=0.
 game.vel=Vector3.ZERO

func leave():
 if game.paused or kind==0:return
 var old=kind
 clear()
 game.refresh(true)
 game.save_game()
 print("ORCHARD_EXIT ",old)
 if old==5 and completed(5):game.say("Có dấu chìa lá. Cửa ngoài còn khóa.")

func allowed_mounts():
 var ids=[0]
 if kind==0 and game.swimming():return ids
 if kind==4:
  if completed(4):ids.append(3)
 elif kind==0 or kind==2:
  if completed(2) or (kind==0 and guard.won):ids.append(1)
  if befriended and kind==0:ids.append(2)
 return ids

func cycle_mount():
 if game.paused or game.anim!="" or game.big or not climbing.is_empty():return
 var ids=allowed_mounts()
 if ids.size()==1:return
 if kind==0:
  if mount==2 and not Map.allows(game.where(),false,game.opened):
   game.say("Bay vào bờ trước khi xuống nhé!")
   return
  if ids[(ids.find(mount)+1)%ids.size()]==2 and not Map.can_fly(game.where()):
   game.say("Ra khỏi vòm thấp rồi gọi bạn.")
   return
 before_move()
 mount=ids[(ids.find(mount)+1)%ids.size()]
 if guard.won and mount==1:game.say(guard.CLANS[guard.lead]+" và đội hộ tống đã tới!")
 else:game.say(["Đã xuống đất.","Kiến đỏ dẫn cả đội chạy theo.","Vuốt dọc để bay cao hoặc thấp.","Cá khoang sẽ đưa bạn đi."][mount])
 print("ORCHARD_RIDE ",mount)
 game.save_game()

func hint_route():
 if game.paused or game.anim!="" or kind!=0:return
 var next=destination()
 if next==0:
  game.toggle_map(true)
  return
 var id=SITES[next-1]
 if near()==next:
  game.guide()
  return
 game.set_pin(17+id)

func near():
 if kind!=0 or Map.little(game.where()):return 0
 var p=game.where()/Plan.U
 if p.distance_to(Plan.SPOTS[19])<(.91 if game.big else .48):return 10
 for i in [17,18]:
  if p.distance_to(Plan.SPOTS[i])<(.96 if game.big else .59):return i-11
 for i in 5:
  if p.distance_to(Plan.SPOTS[SITES[i]])<([1.07,1.18,1.08,1.28,.52][i] if game.big else [.94,1.06,.86,1.,.52][i]):return i+1
 if not game.big:
  for i in [1,2]:
   if p.distance_to(Plan.CLIMB[i][0])<.468:return 7+i
 return 0

func visit(k):
 if k==10:
  if game.big:game.resize_here()
  else:enter(8)
  return
 if k in [6,7]:
  light.visit(k)
  return
 if game.big:
  game.resize_here()
  return
 if k==2 and not completed(1):
  game.say("Lấy kim ở bàn học để gỡ tơ.")
  game.set_pin(29)
  return
 if k==3 and not completed(2):
  game.say("Đội Kiến biết lối vào trái ổi.")
  game.set_pin(30)
  return
 if k==4 and completed(4) and completed(3) and not befriended:
  befriended=true
  mount=2
  game.save_game()
  game.say("Chuồn chuồn nhận mật và đón bạn!")
  print("ORCHARD_BOND")
  return
 if k==1 or k>7:
  chair=0 if k==1 else k-7
  if game.where().distance_to(Plan.CLIMB[chair][0]*Plan.U)>1.3:
   game.set_pin([29,18,19][chair])
   return
  enter(1)
 else:enter(k)

func enter(k,restoring=false):
 var prepared=null
 if k==8:
  prepared=guard.prepare()
  if not prepared:return
 elif k>=6:
  prepared=light.prepare(k)
  if not prepared:return
 light.reset_action()
 before_move()
 anchor=game.hero.position
 angle=game.yaw
 slope=game.pitch
 held_view=game.mode
 kind=k
 game.reset_input()
 game.pin=-1
 game.arm_limit=INF
 game.mode=0
 game.yaw=0.
 game.orbit=0.
 game.pitch=.283
 game.tilt=.283
 game.hero.rotation.y=0.
 game.hero.show()
 mount=0
 lift=0.
 game.hint_time=0.
 target=null
 health=5
 enemy_hp=3
 battle=false
 swing=0.
 blink=0.
 hurt=0.
 if kind==1:
  if not restoring:
   level=0
   climb()
 elif k>=6:
  game.grove.hide()
  zone=prepared
  add_child(zone)
  zone.position=anchor
  if k==8:guard.enter_zone()
  else:light.enter_zone()
 else:
  game.grove.hide()
  zone=Art.new()
  add_child(zone)
  zone.position=anchor
  zone.build_zone(kind,game.grove.home)
  local=Vector2(0,ARRIVAL[kind])
  place()
 if not restoring:
  game.save_game()
  game.refresh(true)
 print("ORCHARD_ENTER ",kind)

func chair_pos(n):
 var data=Plan.CLIMB[chair]
 var i=1 if n==1 else 3
 return Map.xyz(data[i]+Vector2(0,.17 if i==1 and data[1]!=data[3] else .28),data[i+1]+.006)*Plan.U

func climb():
 var path=Plan.CLIMB[chair]
 var goal=2 if level==1 or chair==1 else 1
 var end=chair_pos(goal)
 var edge=end+Vector3(0,.006,.177 if goal==2 else .075)*Plan.U
 var base=Vector3(edge.x,game.hero.position.y,edge.z+.13*Plan.U)
 if level==1:base.z=game.hero.position.z-.025*Plan.U
 climbing=[base,edge,end]
 step_id=goal
 game.yaw=0.
 game.pitch=.11
 game.reset_input()
 target=null
 print("ORCHARD_CLIMB ",goal)

func footpoint():
 return Vector3(Plan.DESK.x,.751,Plan.DESK.y+.089)*Plan.U

func desk_goal():
 if level==1:return chair_pos(1)
 if chair==0 and not completed(1):return footpoint()
 return chair_pos(2)

func restrict(v):
 if kind>=6:return light.clamp_position(v)
 if kind==1:
  var data=Plan.CLIMB[chair]
  var i=1 if level==1 else 3
  var half=(Vector2(.47,.45) if level==1 else data[5])*.5-Vector2.ONE*.017
  var p=(data[i]-Map.flat(anchor)/Plan.U)*100.
  if level==2 and chair==2:p.x-=72.
  if level==2 and chair==1:p.x-=22.
  var low=p-half*100.
  var high=p+half*100.
  if level==2 and chair==0:
   low.x=maxf(low.x,p.x-17.)
   high.x=minf(high.x,p.x+28.)
  if level==1 and chair==0:high.y=minf(high.y,p.y+12.)
  return v.clamp(low,high)
 if kind==5:return v.clamp(Vector2(-2.85,-10.63),Vector2(2.85,10.53))
 return v.limit_length(Art.BOUNDS[kind].x)

func place():
 if kind==8:
  guard.place()
  return
 if kind>=6:
  light.update_position()
  return
 var height=0.
 if kind==1:height=(chair_pos(level).y-anchor.y)/SCALE
 if kind==4:height=.34+.093*sin(game.elapsed*2.)
 if kind==5:height=.086
 game.hero.position=anchor+Map.xyz(local,height)*SCALE

func next_point():
 if kind==1:return Map.flat(desk_goal()-anchor)/SCALE
 if completed(kind):return Vector2.ZERO
 if battle:return foe
 return Art.POINTS[kind][items[kind]]

func begin_fight():
 battle=true
 enemy_hp=3 if items[2]==1 else 4
 ward=guard.won
 hurt=0.
 wait=2.8
 foe=next_enemy_pos()
 blink=0.
 swing=0.
 game.yaw=atan2(local.x-foe.x,local.y-foe.y)
 game.say("Đánh khi tới gần. Né vòng đỏ!")
 print("ORCHARD_BATTLE ",items[2])

func next_enemy_pos():
 return Art.POINTS[2][items[2]]+Vector2(0,-2.4)

func win_step():
 items[kind]+=1
 game.save_game()
 print("ORCHARD_STEP ",kind," ",items[kind])
 if completed(kind):
  game.say(["","Đã lấy kim bạc. Tìm Thành Kiến!","Kiến đỏ đã nhận bạn vào đội!","Mật thơm sẽ gọi chuồn chuồn.","Đã học cưỡi cá khoang.","Ổ khóa hình lá. Chưa có chìa."][kind])
  if kind==4:
   game.yaw=0.
   game.pitch=.33
   mount=3
   game.save_game()
 else:
  var tips={2:["","Cắt đứt tơ! Đuổi muỗi cứu đàn.","Ruồi xanh đang chặn lối vào.","Kiến chúa đang đợi."],3:["","Mật ấm. Còn hai giọt nữa.","Giọt cuối ở phía hạt vàng."],4:["","Cá non mất hai viên ngọc.","Còn một viên dưới rặng rong.","Đưa ngọc về vỏ trai lớn."]}
  game.say(tips[kind][items[kind]])

func guide():
 if kind==8:
  guard.act()
  return
 if kind>=6:
  light.guide()
  return
 if not climbing.is_empty():return
 game.hint_time=0.
 if target!=null:
  target=null
  return
 if kind==1 and level==1:
  climb()
  return
 if completed(kind) or (kind==1 and chair!=0):
  leave()
  return
 if battle:
  if swing>.22:return
  if local.distance_to(foe)>3.45:
   target=foe
   return
  swing=.41
  blink=.32
  enemy_hp-=1
  game.hero.rotation.y=atan2(local.x-foe.x,local.y-foe.y)
  foe=(foe+foe.direction_to(local)*(-.52)).limit_length(9.5)
  print("ORCHARD_HIT ",enemy_hp)
  if enemy_hp<=0:
   battle=false
   health=mini(5,health+2)
   win_step()
  return
 if local.distance_to(next_point())> (1.13 if kind==1 else 1.95):
  target=next_point()
  return
 if kind==2 and items[2] in [1,2]:
  begin_fight()
  return
 win_step()

func fight(dt):
 hurt=maxf(0.,hurt-dt)
 blink=maxf(0.,blink-dt)
 swing=maxf(0.,swing-dt)
 if not battle:return
 wait-=dt
 var ranged=items[2]==1
 var d=foe.distance_to(local)
 if wait>.72 and d>1.61:
  foe=foe.move_toward(local,(2.7 if ranged else 3.55)*dt)
 elif wait<=0.:
  if d<(2.89 if ranged else 2.28):
   if ward:
    ward=false
    game.say("Đội hộ tống đỡ đòn đầu cho bạn!")
    print("GUARD_ASSIST")
   else:
    health-=1
    hurt=.44
    game.say("Trúng đòn! Lùi khỏi vòng đỏ.")
  wait=2.68 if ranged else 2.18
  if health<=0:
   battle=false
   target=null
   health=5
   local=Vector2(0,6.5)
   game.say("Đội Kiến đã cứu bạn. Thử lại nhé!")
   print("ORCHARD_RETRY")

func advance(dt,motion):
 if kind==8:
  guard.move(dt,motion)
  return
 if kind>=6:
  light.move(dt,motion)
  return
 fight(dt)
 if not climbing.is_empty():
  var cur=game.hero.position
  var d=climbing[0]-cur
  var vertical=absf(d.y)>.066
  game.pitch=lerpf(game.pitch,-.36 if vertical else .17,1.-exp(-5.*dt))
  game.hero.position=cur.move_toward(climbing[0],(16.8 if vertical else 22.1)*dt)
  game.hero.animate(dt,d.normalized()*3.1,true)
  game.hero.rotation.y=lerp_angle(game.hero.rotation.y,0.,1.-exp(-9.*dt))
  if vertical:
   for s in [-1,1]:
    game.hero.parts[s][3].rotation.x=2.48+s*.52*sin(game.elapsed*14.)
    game.hero.parts[s][0].rotation.x=.67-s*.52*sin(game.elapsed*14.)
  if game.hero.position.distance_to(climbing[0])<.002:
   climbing.pop_front()
   if climbing.is_empty():
    level=step_id
    local=restrict(Map.flat(game.hero.position-anchor)/SCALE)
    place()
    game.pitch=.224
    game.save_game()
    print("ORCHARD_LEVEL ",level)
  return
 if motion.length()>.1:target=null
 var wish=motion.rotated(-game.yaw)
 var speed=11. if game.running or Input.is_key_pressed(KEY_SHIFT) else 6.3
 if mount>0:speed*=1.89
 if kind==1:speed*=1.61
 var old=local
 if target!=null:
  var dest=foe if battle else target
  var v=local.direction_to(dest)
  game.yaw=lerp_angle(game.yaw,atan2(-v.x,-v.y),1.-exp(-dt*6.))
  local=local.move_toward(dest,dt*speed)
  if local.distance_to(dest)<(2.05 if battle else (.47 if kind==1 else 1.2)):
   target=null
   print("ORCHARD_NEAR ",kind," ",items[kind])
 else:local+=wish*speed*dt
 local=restrict(local)
 place()
 game.vel=Map.xyz(local-old)*SCALE/maxf(.001,dt)
 game.hero.animate(dt,game.vel/SCALE if mount==0 else Vector3.ZERO,kind!=4)
 if mount!=0 and game.vel.length()>.04:game.hero.rotation.y=lerp_angle(game.hero.rotation.y,atan2(-game.vel.x,-game.vel.z),1.-exp(-12.*dt))
 if game.elapsed-game.save_time>.78:game.save_game()

func update_mount(dt):
 var t=game.elapsed
 var walking=game.vel.length()>.15
 var face=game.hero.rotation.y
 var marker=Plan.SPOTS[15]*Plan.U
 wild_dragon.visible=kind==0 and not befriended and game.where().distance_squared_to(marker)<400.
 if wild_dragon.visible:
  wild_dragon.position=Map.xyz(marker+Vector2(1.93*sin(t*1.7),-2.42+.63*cos(t)),1.04+.166*sin(t*3.))
  wild_dragon.rotation.y=-1.44+.72*sin(t*1.6)
 if mount==2:
  if walking:flight=clampf(flight+(.18-game.pitch)*dt*39.,0.,37.)
  var pond=Plan.over_water(game.where()/Plan.U)
  var low=18.4 if pond else 3.55
  lift=lerpf(lift,low+flight+.23*sin(t*3.),1.-exp(-7.*dt))
  if pond:lift=maxf(lift,10.4)
 else:
  flight=0.
  lift=lerpf(lift,0.,1.-exp(-7.*dt))
 var p=game.hero.position
 if mount==1:
  var lead=guard.lead if guard.won else 0
  if not leaders.has(lead):
   leaders[lead]=riders.bug(riders,lead,Vector3.ZERO,SCALE*1.09)
  if mounts[1]!=leaders[lead]:
   mounts[1].hide()
   mounts[1]=leaders[lead]
 var y=[0.,.59+sin(11.*t)*.047,.53+lift,.38+sin(4.*t)*.11][mount]
 for i in range(1,4):
  mounts[i].visible=mount==i
  if i==mount:
   mounts[i].rotation.y=face
   mounts[i].position=p+Vector3.UP*(y-[0.,.59,.53,.38][i])*SCALE
 if mount!=0:
  for s in [-1,1]:
   game.hero.parts[s][0].rotation=Vector3(1.34,0,.64*s)
   game.hero.parts[s][1].rotation.x=-1.37
   game.hero.parts[s][3].rotation.x=.71
 for i in followers.size():
  var n=followers[i]
  n.visible=mount==1 or (kind==2 and guard.won and battle and i<2)
  if not n.visible:continue
  var delta=Vector3([1.54,-1.54,0.][i],0.,2.17 if i<2 else 3.42).rotated(Vector3.UP,face)*SCALE
  if kind==2 and ward:delta=Vector3(1.48 if i==0 else -1.48,0.,-1.19).rotated(Vector3.UP,face)*SCALE
  var wanted=p+delta
  if n.position.distance_to(wanted)>3.1 or dt<=0.:n.position=wanted
  else:n.position=n.position.lerp(wanted,1.-exp(-dt*17.))
  n.rotation.y=face+.14*sin(t*2.+i)
  if kind==0 and not Map.allows(Map.flat(n.position),false,game.opened):n.hide()
 riders.pulse(t,1. if walking else .046)
 blade.visible=completed(1) and not game.big and game.anim=="" and climbing.is_empty() and mount==0
 blade.position=Vector3(.355,.87,-.211)
 blade.rotation=Vector3(-.5-1.8*sin(swing*PI/.41),0,-.57+.77*sin(swing*PI/.41))
 if swing>0.:game.hero.parts[1][3].rotation.x=1.31+sin(swing*7.1)
 shadow.visible=kind>1
 if kind>1:
  shadow.position=Vector3(p.x,anchor.y+.124*SCALE,p.z)
  shadow.scale=Vector3(1.09,.019,.73)*SCALE*(1.9 if mount else 1.)
 return y*SCALE

func show_actor(dt):
 var height=update_mount(dt)
 # Offset the mesh for the saddle while preserving the feet used by movement and save.
 game.hero.position.y+=height
 if mount==0:
  for s in [-1,1]:game.hero.parts[s][0].rotation.z=0.

func before_move():
 if mount!=0:
  if kind>1:place()
  elif kind==0:game.hero.position.y=Map.level(game.where(),game.big,game.opened)+floor_delta()

func floor_delta():
 var p=game.where()/Plan.U
 if Plan.NURSERY.has_point(p) and p.distance_to(Vector2(3.88,-8.34))<.88:return .019*Plan.U
 if Rect2(-14.12,-11.38,4.8,3.82).has_point(p):return .018*Plan.U
 if absf(p.x+7.)<.6 and p.y< -6. and p.y> -18.:return .007*Plan.U
 if p.distance_to(Plan.SPOTS[16])<.58:return .014*Plan.U
 if p.distance_squared_to(Plan.SPOTS[17])<.29:return .007*Plan.U
 if p.distance_squared_to(Plan.SPOTS[19])<.17:return .009*Plan.U
 if p.distance_to(Plan.SPOTS[14])<.53 or p.distance_to(Plan.SPOTS[13])<.54:return .006*Plan.U
 return Plan.tree_ground(p)*Plan.U

func draw_zone(snap,dt):
 if kind==8:
  guard.render(snap,dt)
  return
 if kind>=6:
  light.render(snap,dt)
  return
 var t=game.elapsed
 var running_up=not climbing.is_empty()
 var at=game.hero.position
 var c=game.camera
 c.far=184. if kind==1 else 32.
 var alpha=1. if snap else 1.-exp(-9.*dt)
 game.hero.scale=Vector3.ONE*SCALE
 game.hero.show()
 game.orbit=lerp_angle(game.orbit,game.yaw,alpha)
 game.tilt=lerpf(game.tilt,clampf(game.pitch,-.49,.94),alpha)
 var arm=[6.65,8.39,10.6][game.mode]
 if kind==1:arm=6.7 if running_up else [8.3,13.,19.][game.mode]
 if mount>0:arm+=2.66
 game.dist=lerpf(game.dist,arm,alpha)
 c.near=.018
 var dir=Vector3(0,sin(game.tilt),cos(game.tilt)).rotated(Vector3.UP,game.orbit)
 var focus=at+Vector3.UP*1.25*SCALE
 var r=game.dist
 if kind!=1:
  var limit=Art.BOUNDS[kind]
  for i in range(1,21):
   var sample=local+Map.flat(dir)*r*i/20.
   var outside=absf(sample.x)>2.965 or sample.y>11.7 or sample.y< -11.
   if kind!=5:
    var edge=8.88 if kind==2 else (limit.x+.44 if kind!=3 else 6.12)
    outside=sample.length()>edge and sample.length_squared()>local.length_squared()
   if outside:
    r=maxf(.32,r*(i-1)/20.)
    break
 if (mount>0 or kind in [2,3]) and r<4.62:
  # At the bank, ease above the rider instead of putting the camera inside the saddle.
  var rise=4.62-r
  var raised=dir*r+Vector3.UP*maxf(0.,sqrt(4.62*4.62-r*r)-dir.y*r)
  r=raised.length()
  dir=raised.normalized()
 var eye=r<1.33
 if eye:game.hero.hide()
 c.position=focus+dir*r*SCALE if not eye else at+Vector3.UP*1.38*SCALE
 c.position.y=maxf(c.position.y,anchor.y+.26*SCALE)
 if kind==1 and not running_up:c.position.y=maxf(c.position.y,at.y+.35*SCALE)
 if kind==5:c.position.y=minf(c.position.y,anchor.y+5.43*SCALE)
 c.look_at(focus if not eye else c.position-dir,Vector3.UP)
 if game.world_env:
  var e=game.world_env
  e.fog_density=[.004,.005,.051,.072,.108,.069][kind]
  e.fog_light_color=Color(["afd9d5","b5e1d5","ffbb72","ffae83","1b8fa4","396175"][kind])
  e.background_color=e.fog_light_color
  e.ambient_light_energy=.56 if kind!=5 else .39
 var point=next_point()
 if kind==1:
  game.grove.update_gap(game)
  game.grove.ring.hide()
  game.grove.shade.position.y=game.hero.position.y+.013
  for bead in game.grove.trail:bead.hide()
  star.visible=level==2 and chair==0 and not completed(1) and not running_up
  star.position=footpoint()+Vector3.UP*(.556+.084*sin(t*4.))
  return
 zone.animate_zone(t)
 # Keep shoals, patrols and the first fish out of the camera as it follows a rider.
 var lens=zone.to_local(c.global_position)
 var centre=zone.to_local(at)+Vector3.UP*.79
 for unit in zone.troop:
  var closest=Geometry3D.get_closest_point_to_segment(unit.position,lens,centre)
  unit.visible=unit.position.distance_squared_to(lens)>3.4 and unit.position.distance_squared_to(closest)>1.52
 if kind==4:
  zone.fin.visible=zone.fin.position.distance_squared_to(lens)>5.2 and mount!=3
 zone.path_ring.visible=not completed(kind) and not battle
 zone.path_ring.position=Map.xyz(point,.114)
 zone.path_ring.scale=Vector3.ONE*(1.+.057*sin(t*4.21))
 zone.beacon.visible=not completed(kind)
 zone.beacon.position=Map.xyz(point,(3.04 if battle else 2.4)+.17*sin(t*3.))
 zone.beacon.rotation.y=game.orbit
 if kind==2:
  zone.worker.visible=items[2]==0
  for i in zone.troop.size():
   var s=1 if i>=4 else -1
   zone.troop[i].position.z=2.93-1.9*(i%4)+.372*sin(t*1.8+s)
  zone.enemy.visible=items[2]<2
  zone.firefly.visible=items[2]==2
  var bug=zone.firefly if items[2]==2 else zone.enemy
  var pos=foe if battle else Art.POINTS[2][clampi(items[2],1,2)]+Vector2(1.46*sin(t),-.66)
  bug.position=Map.xyz(pos,1.16+.23*sin(t*5.)+blink*1.94)
  bug.rotation.y=atan2(pos.x-local.x,pos.y-local.y)
  bug.rotation.z=blink*2.
  zone.flash.visible=battle
  zone.flash.position=Map.xyz(foe,.143)
  zone.flash.scale=Vector3.ONE*((2.89 if items[2]==1 else 2.28) if wait<.78 else .66)
  if hurt>.1:c.position+=Vector3(.036*sin(t*78.),.021*sin(t*63.),0)
 for j in zone.prizes.size():zone.prizes[j].visible=j>=items[kind]

func hud():
 var c=game
 var busy=c.paused or c.anim!=""
 var ids=allowed_mounts()
 mount_button.visible=not busy and not c.big and ids.size()>1
 if mount_button.visible:
  var new_id=ids[(ids.find(mount)+1)%ids.size()]
  mount_button.text=["Xuống","Gọi đội kiến" if guard.won else "Cưỡi kiến","Cưỡi chuồn","Cưỡi cá"][new_id]
 quest_button.visible=not busy and kind==0 and not c.walking and not Map.little(c.where()) and near()<6 and destination()!=0 and near()!=destination() and (completed(1) or c.home_place()!=0)
 if quest_button.visible:quest_button.text="Tới mốc "+str(destination()+12)
 light.external_hud()
 guard.outside()
 if kind==0:
  c.map_button.text="Bản đồ"
  c.home_button.text="Nhà tôi"
  if c.anim!="" or c.pin>=0 or c.walking:return
  var k=near()
  if k==10:guard.post_hud()
  elif k in [6,7]:light.outside(k)
  elif k!=0:
   var id=1 if k>7 else k
   c.title.text=NAMES[id-1] if k<=5 else ("Bàn trà" if k==8 else "Ghế ăn")
   if c.big:
    c.hint.text=["","Thu nhỏ để leo lên bàn học.","Tí hon mới lọt vào tổ dưới gốc mít.","Có một lối vào bên vỏ ổi.","Tìm cá khoang dưới lá súng.","Thu nhỏ để lọt qua song sắt."][id]
    c.action.text="Thu nhỏ"
   else:
    c.hint.text=["","Theo hai sợi dây vàng lên mặt ghế.","Cứu kiến thợ bị quấn tơ.","Gom ba giọt mật cho chuồn chuồn.","Giúp cá non tìm lại ngọc.","Bên kia cửa sắt là ngoài vườn."][id]
    c.action.text=["","Leo lên ghế","Vào tổ kiến","Chui vào ổi","Lặn xuống","Xuống cống"][id]
    if k==8:c.action.text="Leo bàn trà"
    if id==2 and not completed(1):c.action.text="Đi tìm kim"
    if id==3 and not completed(2):c.action.text="Tới tổ kiến"
    if id==4 and completed(4) and completed(3) and not befriended:
     c.hint.text="Một đôi cánh đang đợi trên bờ."
     c.action.text="Tặng mật"
    if id==2 and completed(2):c.hint.text="Thăm đội kiến đã được giải cứu."
    if id==3 and completed(3):c.hint.text="Mật ổi đã được cất trong ba lô."
    if id==4 and befriended:c.hint.text="Xuống ao hoặc bay qua mặt nước."
    if id==5 and completed(5):c.hint.text="Ổ khóa hình lá vẫn thiếu chìa."
  if mount>0:c.status.text="1/100    •    "+(guard.CLANS[guard.lead] if mount==1 and guard.won else RIDE[mount])+"    /    "+Map.zone(c.where())
  if mount==2 and k==0:c.hint.text="Vừa bay vừa vuốt dọc để đổi độ cao."
  if mount==2 and not Map.allows(c.where(),false,c.opened):
   c.action.text="Đang bay"
   c.hint.text="Vuốt dọc để bay. Đáp trên bờ."
  if c.hint_time>0.:c.hint.text=c.note
  if c.big and k>0:c.size_button.hide()
  return
 if kind<6:
  c.status.text="1/100   •   "+Art.FIELDS[kind]+("   /   "+RIDE[mount] if mount>0 else "")
  c.title.text=Art.FIELDS[kind]
 c.action.text="Trở về"
 c.hint.text="Tự đi hoặc chọn nút vàng."
 c.home_button.text="Rời nơi này"
 c.map_button.text="Nhiệm vụ"
 c.size_button.text="Xuống đất" if kind==1 else "Trở ra"
 c.backpack.text="Ba lô"
 c.cam_btn.text=["Góc gần","Góc xa","Góc cao"][c.mode]
 c.pace_button.text="Đi bộ" if c.running else "Chạy"
 for b in [c.action,c.cam_btn,c.rest,c.size_button,c.map_button,c.backpack,c.home_button,c.pace_button]:
  b.visible=not c.paused
  b.disabled=false
 if kind==8:
  guard.hud()
  return
 if kind>=6:
  light.habitat_hud()
  return
 if kind==1:
  c.title.text="Mặt ghế" if level==1 else "Trên mặt bàn"
  if not climbing.is_empty():
   c.title.text="Leo theo dây"
   c.hint.text="Giữ thăng bằng…"
   c.action.text="Đang leo…"
  elif level==1:
   c.action.text="Leo lên bàn"
   c.hint.text="Đi trên ghế rồi bám dây thứ hai."
  elif chair==0 and not completed(1):
   c.hint.text="Kim bạc ở trên hộp màu xanh."
   c.action.text="Tới hộp kim" if local.distance_to(next_point())>1.13 else "Lấy kim bạc"
  else:
   c.action.text="Xuống đất"
   c.hint.text="Dùng cần để đi trên bàn."
 elif completed(kind):
  c.title.text=["","","Đồng minh của kiến","Ba giọt mật","Bạn cá khoang","Cửa sắt còn khóa"][kind]
  c.hint.text=["","","Đã mở cưỡi kiến ở cỡ tí hon.","Đến ao súng để tặng mật.","Thử cưỡi cá hoặc lên bờ.","Chìa lá nằm ở chuyến đi sau."][kind]
  c.action.text="Lên bờ" if kind==4 else "Trở ra"
 elif battle:
  var name_foe="Muỗi" if items[2]==1 else "Ruồi xanh"
  c.title.text=name_foe+"  "+str(enemy_hp)+"   /   Bạn  "+str(health)
  c.hint.text="Né khỏi vòng đỏ!" if wait<.78 else "Áp sát rồi chạm để đâm kim."
  c.action.text="Đâm kim" if local.distance_to(foe)<=3.45 else "Áp sát"
 else:
  var act=[[],[],["Gỡ tơ","Đấu muỗi","Đấu ruồi","Gặp kiến chúa"],["Hứng mật","Hứng mật","Hứng mật"],["Gặp cá non","Nhặt ngọc","Nhặt ngọc","Trả ngọc"],["Xem ổ khóa"]][kind][items[kind]]
  c.title.text=act+"   •   "+str(items[kind])+"/"+str(Art.POINTS[kind].size())
  c.action.text="Đến dấu vàng" if local.distance_to(next_point())>1.95 else act
  if kind==5:c.hint.text="Đi theo đèn xanh tới cuối cống."
 if target!=null:c.action.text="Dừng đi"
 if c.action.text==c.size_button.text or c.action.text=="Lên bờ":
  c.action.text=["","Rời bàn","Rời tổ kiến","Ra khỏi ổi","Lên bờ","Về nhà tắm"][kind]
  c.home_button.hide()
 if c.hint_time>0.:c.hint.text=c.note
 if not c.valid:c.hint.text="Máy chưa lưu được tiến độ."
