extends "res://dew.gd"
const Gap=preload("res://garden_land.gd")
const Map=preload("res://basin.gd")
const Home=preload("res://estate.gd")
var outing=preload("res://expedition.gd").new()
var things={}
var home_button=Button.new()
var eyes=false
var tide_btn=Button.new()
var tide_berth=""
var atlas=preload("res://atlas_panel.gd").new()
var size_button=Button.new()
var map_button=Button.new()
var pin=-1
var route=[]
var gem=false
var opened=false
const Haven=preload("res://havens.gd")
var tasks=[0,0,0]
var seeds=0
var lit=false
var branch=""
var work=0
var frame_dt=0.
var last_zone=""
var after_move=false
var built=false
var big=false
var taken=false
var braid=false
var worn=false
var learned=false
var stored=false
var factor=Home.TINY
var running=false
var pace_button=Button.new()
var arm_limit=INF
var world_env
func change_pace():
 if paused:return
 running=not running
 save_game()
 print("ORCHARD_RUN ",running)

var anim=""
var timer=0.
var backwards=false
var arrived=false
var mode=0
var backpack=Button.new()
var satchel=preload("res://satchel.gd").new()
var depot=Button.new()
var remove=Button.new()
var pouch=false
var note=""
var save_time=0.

var swim_skill=false

func swimming():
 return swim_skill and not big and anim=="" and outing.kind==0 and outing.mount==0 and Map.stream(where()) and not (opened and Map.lily(where()))

func swim_pose():
 var water=where()
 var depth=smoothstep(0.,1.15,minf(-3.-water.y,water.y+43.))
 hero.position.y=(-.46-Home.TINY*.92+sin(elapsed*4.)*.021)*depth
 for s in [-1,1]:
  var limb=hero.parts[s]
  var beat=elapsed*5.8+(PI if s<0 else 0.)
  limb[3].rotation=Vector3(beat if vel.length()>.2 else .45,0.,.91*s)
  limb[0].rotation.x=-.79+.41*sin(beat)
  limb[1].rotation.x=-.36-.29*cos(beat)

func _ready():
 var cfg=ConfigFile.new()
 var data=journey.logbook.get_value("pages","8","")
 if data!="":cfg.parse(data)
 swim_skill=journey.earned(8) or cfg.get_value("lotus","learned",false)==true
 grove.free()
 grove=Gap.new()
 hero.position=Gap.START
 pitch=.436332
 var village=ConfigFile.new()
 var prior=journey.logbook.get_value("pages","5","")
 if prior!="" and village.parse(prior)==OK:lit=village.get_value("village","lit",false)
 super._ready()
 hero.planted_gait=true
 grove.home.canopy(1. if journey.earned(9) else 0.)
 if journey.earned(11):grove.home.light_for_grandfather()
 for child in get_children():
  if child is WorldEnvironment:
   world_env=child.environment
   child.environment.fog_light_color=Color("aedcd1")
   child.environment.background_color=Color("b9d9c7")
  if child is DirectionalLight3D:
   child.light_energy=.66
   child.rotation_degrees=Vector3(-51,41,0)
   child.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
   child.directional_shadow_split_1=.43
   child.shadow_opacity=.68
 refresh(true)

func interface_ui():
 super.interface_ui()
 cam_btn.custom_minimum_size.x=156
 rest.custom_minimum_size.x=116
 action.custom_minimum_size=Vector2(253,86)
 button(hud,home_button,"Nhà tôi",open_home,true)
 home_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
 home_button.grow_horizontal=Control.GROW_DIRECTION_BEGIN
 home_button.custom_minimum_size=Vector2(167,68)
 home_button.position+=Vector2(-354,24)
 button(hud,backpack,"Ba lô",bag)
 backpack.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
 backpack.grow_horizontal=Control.GROW_DIRECTION_BEGIN
 backpack.grow_vertical=Control.GROW_DIRECTION_BEGIN
 backpack.position-=Vector2(51,147)
 button(hud,size_button,"Lớn lên",resize_here)
 button(hud,map_button,"Bản đồ",toggle_map)
 for b in [size_button,map_button]:
  b.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
  b.grow_horizontal=Control.GROW_DIRECTION_BEGIN
  b.grow_vertical=Control.GROW_DIRECTION_BEGIN
  b.custom_minimum_size=Vector2(185,81)
 size_button.position-=Vector2(320,46)
 map_button.position-=Vector2(320,147)
 button(hud,pace_button,"Chạy",change_pace)
 pace_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
 pace_button.grow_vertical=Control.GROW_DIRECTION_BEGIN
 pace_button.custom_minimum_size=Vector2(150,76)
 pace_button.position+=Vector2(274,-50)
 add_child(outing)
 outing.init(self)
 button(hud,tide_btn,"Bến Trôi",visit_tide)
 tide_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
 tide_btn.grow_vertical=Control.GROW_DIRECTION_BEGIN
 tide_btn.custom_minimum_size=Vector2(188,76)
 tide_btn.position+=Vector2(261,-144)
 tide_btn.hide()
 var tide_record=ConfigFile.new()
 var raw=journey.logbook.get_value("pages","10","")
 if raw!="" and tide_record.parse(raw)==OK:
  var key=tide_record.get_value("tide","berth","")
  var routes=preload("res://tide_chart.gd").COURSES
  if routes.has(key):tide_berth=routes[key].name
 hud.add_child(atlas)
 atlas.build(self)
 backpack.custom_minimum_size=Vector2(196,77)
 menu.get_parent().add_child(satchel)
 menu.get_parent().move_child(satchel,0)
 button(menu.get_parent(),depot,"Gửi cánh hoa",store_petal)
 button(menu.get_parent(),remove,"Tháo chỉ",unmake)
 depot.hide()
 remove.hide()

func arrive_home():
 outing.clear()
 if stage==5:stage=work
 reset_input()
 pin=-1
 backwards=false
 arrived=false
 big=true
 factor=Home.U
 hero.position=Map.xyz(Home.START*Home.U)
 yaw=0.
 pitch=.436332
 mode=0
 eyes=false
 hero.rotation.y=0.
 resume()
 save_game()
 print("HOME_READY")

func back_to_bay():
 arrive_home()
 hero.position=Map.xyz(Home.SPOTS[15]*Home.U)
 yaw=Home.FACE[15]
 pitch=Home.VIEW[15]
 hero.rotation.y=yaw
 refresh(true)
 save_game()
 print("TIDE_GARDEN ",tide_berth)

func by_porch():
 return (where()/Home.U).distance_to(Home.SPOTS[9])<1.65

func back_to_porch():
 arrive_home()
 hero.position=Map.xyz(Home.SPOTS[9]*Home.U)
 yaw=Home.FACE[9]
 pitch=Home.VIEW[9]
 hero.rotation.y=yaw
 refresh(true)
 save_game()
 print("GLASS_GARDEN ",journey.earned(11))

func visit_tide():
 if not tide_btn.visible or paused or not big:return
 if by_porch():journey.visit(11)
 elif outing.near()==4:journey.visit(10)

func back_to_tree():
 arrive_home()
 hero.position=Map.xyz(Home.SPOTS[20]*Home.U)
 yaw=Home.FACE[20]
 pitch=Home.VIEW[20]
 hero.rotation.y=yaw
 refresh(true)
 save_game()
 print("P09_ORCHARD ",journey.earned(9))

func open_home():
 if outing.kind:
  outing.leave()
  return
 if paused or anim!="":return
 toggle_map(true)

func home_place():
 if Map.little(where()):return -1
 return Home.region(where()/Home.U)

func near_action():
 var id=home_place()
 if id>=1 and id<=7 and (where()/Home.U).distance_to(Home.SPOTS[id])<(2.18 if id!=6 else 2.8):return id
 return -1

func home_suggestion():
 var room=home_place()
 if room==0:return 12
 if room>=13:return room-1
 if room==8:return 1
 if room==12 or room==11:return 6
 if room==9:return 5
 return room

func use_home():
 if home_place()==21:
  if not big:resize_here()
  else:journey.visit(9)
  return
 var id=near_action()
 if id<0:
  set_pin(17+home_suggestion())
  return
 if not big:
  resize_here()
  return
 var key=Home.FLAGS[id-1]
 if things.has(key) and id!=6:things.erase(key)
 else:things[key]=true
 save_game()
 say(Home.EFFECT[id-1] if things.has(key) else "Đã tắt • "+Home.ROOMS[id])
 print("HOME_USE ",key," ",things.has(key))

func look(delta):
 if delta.length_squared()<.1:return
 walking=false
 yaw-=delta.x*.004
 pitch=clampf(pitch+delta.y*.002,-.96,1.42 if eyes and big else 1.20)

func eye_mode():
 if anim!="" or paused or not big:return
 eyes=not eyes
 pitch=.104 if eyes else .436332
 if eyes and home_place()==21 and journey.earned(9):pitch=-.31
 mode=0
 refresh(true)
 save_game()
 print("HOME_VIEW ",eyes)

func say(s):
 note=s
 hint_time=2.1

func where():
 return Map.flat(hero.position)

func nearby(id):
 return where().distance_to(Map.PINS[id])<=(6.7 if big else 2.35)

func local_target():
 for id in [8,9,0,1,2,3,5,6,7,13]:
  if nearby(id):return id
 return -1

func active_district():
 var i=Map.district(where())
 return i if i>=0 and (seeds & (1<<i))==0 and pin<0 else -1

func help_resident(i):
 if big:
  resize_here()
  return
 if not close_to_mark():
  walk_to_goal()
  return
 if tasks[i]>=3:
  collect(i)
  return
 if i==2 and tasks[i]==2 and Haven.wind(elapsed)<.38:
  say("Chờ gió thổi ngang lá cờ đỏ.")
  print("GARDEN_WAIT_WIND")
  return
 tasks[i]+=1
 print("GARDEN_TASK ",i," ",tasks[i])
 if tasks[i]==3:say("Về vòng sáng nhận hạt gió!")
 save_game()

func collect(i):
 if (seeds & (1<<i))!=0:return
 seeds|=1<<i
 say("Đủ hạt gió! Chạy nhanh hơn." if seeds==7 else Haven.FINISH[i])
 print("GARDEN_GIFT ",i," ",seeds)
 save_game()

func target_valid():
 return pin!=-1 or (Map.little(where()) and not Map.inside(where()))

func goal():
 if pin!=-1:return Map.grounded(Map.mark(pin),big,opened)
 var i=active_district()
 if i>=0:return Map.xyz(Haven.spot(i,tasks[i]) if tasks[i]<3 else Map.LOOT[i])
 if big and stage==0 and not arrived:return Gap.MEET
 if arrived:return Gap.B if backwards else Gap.MEET
 return Gap.PORCH if stage==2 else Gap.A

func close_to_mark():
 return where().distance_to(Map.flat(goal()))<(6.5 if big else 1.32)

func waypoint():
 if route.is_empty():return goal()
 return Map.grounded(route[0],big,opened)

func toggle_map(estate=false):
 if outing.kind:
  if not paused:
   show_menu()
   if outing.kind==8:
    letter.text=outing.guard.help_text()
    return
   if outing.kind>=6:
    letter.text=outing.light.instructions()
    return
   letter.text="NHỮNG VƯƠNG QUỐC SAU HIÊN\n\n1   Leo ghế lấy kim trên bàn học\n2   Giúp gia tộc kiến dưới gốc mít\n3   Tìm mật trong quả ổi\n4   Cứu cá, lên bờ tặng mật\n5   Điều tra ổ khóa trong cống\n\n"+outing.rewards()
  elif not pouch:resume()
  return
 if atlas.visible:
  atlas.hide()
  paused=false
  reset_input()
  return
 if anim!="" or paused:return
 reset_input()
 paused=true
 outing.light.reset_ui()
 outing.guard.hide_controls()
 save_game()
 atlas.display(estate)
 print("GARDEN_MAP ",Map.zone(where()))

func set_pin(id):
 if outing.kind:outing.clear()
 if outing.mount==2 and not Map.allows(where(),false,opened):
  say("Bay vào bờ để dùng đường đi bộ.")
  return
 if not big and id>=29 and where().distance_to(Map.mark(id))>1.8*Home.U and Map.allows(where(),true,opened):
  outing.auto_next=id
  resize_here()
  return
 pin=id
 reset_input()
 if id>=17 and not big:
  say("Đi tí hon sẽ lâu • Có thể lớn lên.")
 if big and id in [8,9]:
  say("Hốc thấp. Thu nhỏ để vào cống.")
  pin=7 if where().y> -23 else 13
 if id==10 and not opened:say("Tìm ngọc và bật guồng để gọi sen.")
 print("GARDEN_SELECT ",pin)
 walk_to_goal()

func walk_to_goal():
 route=Map.route(where(),Map.flat(goal()),big,opened,swim_skill and outing.mount==0)
 walking=not route.is_empty()
 if not walking:say("Chọn lối ra cống hoặc đổi cỡ.")
 elif pin<0:print("P04_WALK ",stage)

func resize_here():
 if paused or anim!="":return
 if outing.kind:
  outing.leave()
  return
 var p=where()
 if swimming():
  say("Bơi lên bờ trước khi lớn lên.")
  return
 if not Map.allows(p,not big,opened):
  if not Map.little(p):say("Hãy lùi khỏi tường hoặc đồ đạc.")
  else:say("Nước sâu với tí hon. Lên bờ trước." if big else "Mái thấp. Ra khỏi hốc để lớn lên.")
  print("GARDEN_DENIED ",Map.zone(p))
  return
 outing.before_move()
 outing.mount=0
 outing.lift=0.
 start("shrink" if big else "grow")

func at_site(i,grow=false):
 outing.clear()
 reset_input()
 work=work if stage==5 else stage
 stage=work
 backwards=false
 pin=-1
 var q=Map.PINS[i]
 hero.position=Map.grounded(q,grow)
 big=grow
 factor=Home.U if big else Home.TINY
 arrived=q.y<=-43.
 yaw=0.
 hero.rotation.y=yaw
 resume()
 refresh(true)
 save_game()
 print("GARDEN_RETURN ",i," ",big)

func continue_here():
 stage=work
 backwards=false
 resume()
 save_game()

func take_gem():
 if not gem:
  gem=true
  save_game()
  say("Đã lấy ngọc! Đến guồng nước.")
  print("GARDEN_GEM")
 pin=9 if not opened else 13

func power():
 if not gem:
  pin=8
  say("Ổ trục thiếu viên ngọc trong xóm.")
  return
 pin=13
 if opened:return
 opened=true
 save_game()
 say("Sen đã nối hai bờ phía tây!")
 print("GARDEN_WHEEL")

func local_action(k):
 if k in [0,1,2,3,5,6]:
  journey.visit(k)
 elif k in [8,9]:
  if opened:set_pin(13)
  elif k==8 and gem:set_pin(9)
  elif k==8:take_gem()
  else:power()
 elif k in [7,13]:
  if big:resize_here()
  else:set_pin(8 if not gem else (9 if not opened else (13 if k==7 else 7)))


func save_game():
 if dry or anim!="":return
 var cfg=ConfigFile.new()
 var values={"step":stage,"arrived":arrived,"back":backwards,"p":outing.anchor if outing.kind else hero.position,"yaw":yaw,"pitch":pitch,"view":mode,"large":big,"taken":taken,"span":built,"knot":braid,"worn":worn,"skill":learned,"depot":stored,"pearl":gem,"wheel":opened,"dew":seeds,"way":branch,"work":work,"pin":pin}
 for k in values:cfg.set_value("thread",k,values[k])
 outing.record(cfg)
 cfg.set_value("home","run",running)
 cfg.set_value("home","items",things.keys())
 cfg.set_value("home","eyes",eyes)
 cfg.set_value("thread","mushrooms",tasks[0])
 cfg.set_value("thread","honey",tasks[1])
 cfg.set_value("thread","kite",tasks[2])
 valid=journey.record(cfg)
 save_time=elapsed

func restore():
 var cfg=ConfigFile.new()
 var raw=journey.snapshot()
 if raw=="" or cfg.parse(raw)!=OK:return
 stage=clampi(int(cfg.get_value("thread","step",0)),0,5)
 arrived=cfg.get_value("thread","arrived",false)
 backwards=cfg.get_value("thread","back",false)
 big=cfg.get_value("thread","large",false)
 factor=Home.U if big else Home.TINY
 taken=cfg.get_value("thread","taken",false)
 built=cfg.get_value("thread","span",false)
 learned=cfg.get_value("thread","skill",false)
 braid=cfg.get_value("thread","knot",false)
 worn=cfg.get_value("thread","worn",false) and braid
 stored=cfg.get_value("thread","depot",false)
 mode=clampi(int(cfg.get_value("thread","view",0)),0,2)
 pitch=clampf(cfg.get_value("thread","pitch",.28),-.96,1.42)
 yaw=float(cfg.get_value("thread","yaw",0.))
 gem=cfg.get_value("thread","pearl",false)==true
 opened=gem and cfg.get_value("thread","wheel",false)==true
 seeds=int(cfg.get_value("thread","dew",0))&7
 for i in 3:
  tasks[i]=clampi(int(cfg.get_value("thread",["mushrooms","honey","kite"][i],0)),0,3)
  if seeds & (1<<i):tasks[i]=3
 branch=cfg.get_value("thread","way","")
 work=clampi(int(cfg.get_value("thread","work",4 if built else 0)),0,4)
 for key in cfg.get_value("home","items",[]):
  if key in Home.FLAGS:things[key]=true
 running=cfg.get_value("home","run",false)==true
 eyes=cfg.get_value("home","eyes",false)==true
 pin=clampi(int(cfg.get_value("thread","pin",-1)),-1,Map.PINS.size()+Home.SPOTS.size()-1)
 var at=cfg.get_value("thread","p",Gap.START)
 var valid_p=null
 if at is Vector3 and at.is_finite():
  var on_wing=not big and cfg.get_value("orchard","mount",0)==2 and cfg.get_value("orchard","bond",false)==true
  valid_p=Map.flat(at) if on_wing and Map.can_fly(Map.flat(at)) else Map.relocate(Map.flat(at),big,opened,swim_skill)
 if valid_p!=null:
  hero.position=Map.grounded(valid_p,big,opened)
  if not Map.little(where()):hero.position.y+=outing.floor_delta()
 else:hero.position=Gap.MEET if arrived else Gap.START
 hero.rotation.y=yaw
 outing.restore(cfg)
 print("P04_RESTORE ",stage," ",worn," ",learned," ",built," ",stored)

func zoom():
 if big and (eyes or home_place()>=0):
  eye_mode()
  return
 mode=(mode+1)%3
 pitch=[.436332,.56,.88][mode]

func show_menu():
 super.show_menu()
 outing.light.reset_ui()
 outing.guard.hide_controls()
 outing.mount_button.hide()
 outing.quest_button.hide()
 pace_button.hide()
 backpack.hide()
 home_button.hide()
 size_button.hide()
 map_button.hide()
 menu.get_parent().get_node("Rescue").visible=not pouch and stage<5 and anim==""
 depot.visible=pouch and hero.position.distance_to(Gap.PORCH)<10.
 remove.visible=pouch and not arrived and built and stage==4 and where().length()<2. and anim==""
 if pouch:
  inventory()
 elif outing.kind:
  letter.text="CUỘC THÁM HIỂM   /   P04 r7\n\nKéo bên trái để đi, bên phải để nhìn.\nNút vàng giúp đến gần và tương tác.\nChọn Trở ra để về đúng điểm vào.\n\n"+outing.rewards()
  if outing.kind==8:
   var q=outing.guard
   var current=("Bạn đã đưa đàn kiến về làng." if q.stage==3 else "Bến tiếp theo   •   "+q.ROUTE[q.stage])
   var team="Chọn một gia tộc để bắt đầu." if q.clan<0 else (q.CLANS[q.clan]+"   /   Máu  "+str(q.hp)+"/"+str(q.LIFE[q.clan]))
   letter.text="Tạm dừng   •   Trạm Kiến\n\n"+team+"\n"+current+"\nĐã cứu  "+str(mini(q.stage,2))+"/2 kiến thợ      •      Cờ  "+q.flags()
   if q.phase=="battle":letter.text+="\n\nChờ vòng vàng co lại rồi dùng khiên.\nBắn hạt khi đối thủ hạ thấp."
  elif outing.kind>=6:
   letter.text=outing.light.instructions()
  menu.get_parent().get_node("Rescue").visible=false
 elif stage==5:
  var story={"wings":"Bay cùng chuồn chuồn","path":"Đi vòng qua sân nhà","swim":"Bơi cùng Lam","stream":"Lội qua bãi cạn","pipe":"Theo dòng nước qua cống","lotus":"Băng qua cầu sen","line":"Trượt theo dây"}
  letter.text="HẠ  •  BẾN THANH DIỆP\n\n“Bạn qua được rồi! Đèn sen ở phía sau\nnhững mái nhà. Tối nay gặp ở đó nhé!”\n\n"+story.get(branch,"Đã đến bến")+("  •  Cầu chỉ còn nguyên" if built else "")
 else:
  letter.text="VƯỜN SAU MƯA    /    P04 r7\n\nKéo cần để đi, vuốt phải để nhìn.\nC đổi cỡ ở bãi trống. M mở bản đồ.\nLớn lên để lội hoặc rẽ phải xuống cống.\nTự chọn xây cầu ở hai cuống lá.\nĐi theo chấm vàng hoặc dùng Space."

  if home_place()>=0:
   letter.text="SAU HIÊN    /    P04 r7\n\nKéo bên trái để đi, bên phải để nhìn.\nNhà tôi mở sơ đồ. Nút vàng dùng đồ.\nMắt nhìn đưa máy về tầm mắt.\nKhung ngắm cạnh sổ  •  Ẩn giao diện\nH • Nhà    R • Chạy    P • Ngắm cảnh"

func inventory():
 var carrying=taken and not built
 letter.hide()
 satchel.fill(self)
 depot.text="Lấy lại cánh hoa" if stored else "Gửi cánh hoa vào kho"
 depot.disabled=stored and carrying
 if depot.disabled:depot.text="Túi đầy • Chờ dùng chỉ"

func bag():
 if anim!="" or stage==5:return
 if paused:
  if pouch:resume()
  return
 pouch=true
 show_menu()
 print("P04_BAG ",stored," ",learned)

func store_petal():
 if not depot.visible or depot.disabled:return
 stored=not stored
 save_game()
 inventory()
 print("P04_STORAGE ",stored)

func unmake():
 if not remove.visible or not built:return
 stored=true
 built=false
 worn=false
 big=true
 factor=Home.U
 stage=3
 hero.position=Gap.A
 resume()
 say("Đã thu chỉ. Vẫn biết bện đai.")
 save_game()
 print("P04_UNDO ",learned," ",built)

func resume():
 pouch=false
 satchel.hide()
 letter.show()
 depot.hide()
 remove.hide()
 paused=false
 modal.hide()
 for b in [action,cam_btn,rest,backpack,map_button,size_button,home_button]:b.show()
 if stage==5:
  backwards=built and worn
  pin=-1
  yaw=PI
  step(work)
 refresh(true)

func checkpoint():
 if anim!="" or stage==5:return
 outing.clear()
 reset_input()
 pin=-1
 hero.position=Gap.START if stage==0 else (Gap.PORCH if stage==3 else Gap.A)
 if arrived:hero.position=Gap.MEET if backwards else Gap.B
 yaw=PI if stage==2 or backwards else 0.
 save_game()
 resume()

# If the browser backgrounds an active fight, require an explicit resume.
func _notification(what):
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT or what==NOTIFICATION_APPLICATION_PAUSED:
  if is_node_ready() and outing.kind==8 and outing.guard.phase=="battle" and not paused:
   show_menu()
   print("GUARD_SUSPEND")

func _unhandled_input(ev):
 if ev is InputEventKey and ev.pressed and not ev.echo:
  if ev.keycode==KEY_G and not paused:
   outing.guard.go_post()
   return
  if outing.kind==8 and not paused:
   if ev.keycode in [KEY_1,KEY_2,KEY_3]:
    outing.guard.choose(ev.keycode-KEY_1)
    return
   if ev.keycode==KEY_E:
    outing.guard.defend()
    return
   if ev.keycode==KEY_Y:
    outing.guard.replay()
    return
  if ev.keycode==KEY_Y:
   outing.light.challenge()
   return
  if ev.keycode==KEY_N:
   outing.light.switch_hour()
   return
  if ev.keycode==KEY_L:
   outing.light.boost()
   return
  if ev.keycode==KEY_T:
   outing.light.go_fruit()
   return
  if outing.kind==6 and ev.keycode in [KEY_1,KEY_2,KEY_3]:
   outing.light.press(ev.keycode-KEY_1)
   return
  if ev.keycode==KEY_Q:
   outing.hint_route()
   return
  if ev.keycode==KEY_X:
   outing.cycle_mount()
   return
  if ev.keycode==KEY_R:
   change_pace()
   return
  if ev.keycode==KEY_H:
   if atlas.visible:toggle_map()
   else:open_home()
   return
  if ev.keycode==KEY_F and not atlas.visible:
   eye_mode()
   return
  if ev.keycode==KEY_M or (atlas.visible and ev.keycode in [KEY_ESCAPE,KEY_ENTER]):
   toggle_map()
   return
  if ev.keycode==KEY_C:
   resize_here()
   return
 if atlas.visible:return
 if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode==KEY_B:
  bag()
  return
 if anim!="" and not paused and not (ev is InputEventKey and ev.keycode==KEY_ESCAPE):return
 super._unhandled_input(ev)

func step(n):
 if n==5:work=stage
 stage=n
 hint_time=0.
 reset_input()
 save_game()
 print("P04_STEP ",n)
 if stage==5:
  refresh(true)
  show_menu()

func start(kind):
 reset_input()
 save_game()
 anim=kind
 timer=0.
 hint_time=0.
 print("P04_ACTION ",kind," ",backwards)

func guide():
 if paused or anim!="":return
 if outing.kind:
  outing.guide()
  return
 if outing.mount==2 and not Map.allows(where(),false,opened):
  say("Hạ cánh ở bờ để tương tác.")
  return
 if walking:
  reset_input()
  pin=-1
  return
 hint_time=0.
 if pin==-1 and home_place()>=0:
  var portal=outing.near()
  if portal!=0:
   outing.visit(portal)
   return
  use_home()
  return
 var region=active_district()
 if region>=0:
  help_resident(region)
  return
 var k=local_target()
 if k!=-1 and (pin==-1 or pin==k):
  local_action(k)
  return
 if Map.inside(where()) and pin==-1:
  set_pin(8 if not gem else (9 if not opened else 13))
  return
 if pin!=-1 and close_to_mark():
  pin=-1
 if pin!=-1:
  walk_to_goal()
  return
 if arrived and not backwards:
  if close_to_mark():
   if big:resize_here()
   else:step(5)
  else:walk_to_goal()
  return
 if not close_to_mark():
  walk_to_goal()
  return
 if backwards:
  if big:resize_here()
  else:start("slide")
  return
 if stage==0:
  if big:
   set_pin(11)
   return
  step(1)
 elif stage==1:
  if big:step(2)
  else:resize_here()
 elif stage==2:
  if not big:
   resize_here()
   return
  if not stored:
   bag()
   return
  taken=true
  yaw=0.
  step(3)
 elif stage==3:
  if not big:
   resize_here()
   return
  hero.position=Gap.A
  built=true
  step(4)
 elif stage==4:
  if big:resize_here()
  elif not braid:start("weave")
  elif not worn:
   worn=true
   save_game()
   print("P04_WORN")
  elif built:
   backwards=false
   start("slide")

func transition(dt):
 timer+=dt
 var seconds={"grow":2.,"shrink":2.,"weave":1.65,"slide":7.6}[anim]
 var x=minf(1.,timer/seconds)
 var t=smoothstep(0.,1.,x)
 if anim=="slide":
  var u=(1.-t) if backwards else t
  var lift=smoothstep(0.,.09,x)*(1.-smoothstep(.91,1.,x))
  var at=Gap.point(u)
  at.y=(at.y-2.62*factor)*lift
  hero.position=at
  hero.animate(dt,Vector3.ZERO,false)
  hero.rotation.y=PI if backwards else 0.
  for side in [-1,1]:hero.parts[side][3].rotation=Vector3(2.65,0,side*.13)
  yaw=lerp_angle(yaw,PI if backwards else 0.,1.-exp(-dt*3.))
 elif anim=="weave":
  hero.animate(dt,Vector3.ZERO,true)
  for side in [-1,1]:hero.parts[side][3].rotation.x=1.24+.37*sin(17.*timer+side)
 else:
  factor=Home.TINY*pow(100.,t if anim=="grow" else 1.-t)
  # Keep the traveller facing the way they were walking, even after strafing.
 if x<1.:return
 var kind=anim
 anim=""
 if kind=="slide":
  hero.animate(.01,Vector3.ZERO,true,0.)
  hero.position=Gap.A if backwards else Gap.B
  if backwards:yaw=0.
  arrived=not backwards
  if arrived:branch="line"
  backwards=false
  step(4)
  print("P04_SHORE ",arrived)
 elif kind=="weave":
  learned=true
  braid=true
  save_game()
  print("P04_SKILL ",journey.earned(1))
 else:
  big=kind=="grow"
  factor=Home.U if big else Home.TINY
  if stage==1 and big and not arrived:step(2)
  save_game()
  print("P04_BIG ",big)
  if big and outing.auto_next>=0:
   var next=outing.auto_next
   outing.auto_next=-1
   set_pin(next)

func can_reach(old,q):
 if not Map.clears_roots(old,q,big) or not Home.swept(old/Home.U,q/Home.U,big,outing.mount==2):return false
 if outing.mount==2:return Map.can_fly(q)
 return Map.allows(q,big,opened,swim_skill and outing.mount==0)

func settle_at_edge(target):
 var start_point=where()
 var low=0.
 var high=1.
 for iteration in 8:
  var mid=(low+high)*.5
  if can_reach(start_point,start_point.lerp(target,mid)):low=mid
  else:high=mid
 if low>0.:move_to(start_point.lerp(target,low))

func move_to(q):
 var old=where()
 if not can_reach(old,q):return false
 hero.position=Map.grounded(q,big,opened)
 if not Map.little(q):hero.position.y+=outing.floor_delta()
 if q.y<=-43. and not Map.inside(q):
  if not arrived:
   arrived=true
   backwards=false
   branch="wings" if outing.mount==2 else (("stream" if big else ("swim" if swim_skill and Map.stream(old) and not (opened and Map.lily(old)) else ("lotus" if Map.lily(old) else "pipe"))) if Map.little(q) else "path")
   print("GARDEN_CROSS ",branch)
   save_game()
 elif q.y>=-3. and not Map.inside(q):
  if arrived:
   arrived=false
   backwards=false
   save_game()
 return true

func boot_rise(lateral,forward,bounds):
 var top=hero.position.y
 for edge in [bounds.position.x,bounds.end.x]:
  for tip in [bounds.position.z,bounds.end.z]:
   var offset=Vector2(lateral+edge,tip-forward).rotated(-hero.rotation.y)
   var probe=(where()+offset*factor)/Home.U
   top=maxf(top,Home.deck_height(probe)*Home.U)
 return clampf((top-hero.position.y)/factor,0.,.31)

func advance(dt,motion):
 if paused:return
 elapsed+=dt
 outing.light.glow_run=maxf(0.,outing.light.glow_run-dt)
 outing.light.rest=maxf(0.,outing.light.rest-dt)
 outing.before_move()
 if anim!="":
  transition(dt)
  return
 hint_time=maxf(0.,hint_time-dt)
 if outing.kind:
  outing.advance(dt,motion)
  return
 if motion.length()>.1:
  pin=-1
  walking=false
 var previous=where()
 var direction=motion.rotated(-yaw)
 var sprint=running or Input.is_key_pressed(KEY_SHIFT)
 var speed=12.6 if sprint else 6.9
 if seeds==7:speed*=1.35
 if big:
  speed=(51. if sprint else 32.) if Map.little(where()) else ((86. if sprint else 59.) if Home.indoors(where()/Home.U) else (166. if sprint else 91.))
 elif not Map.little(where()):speed*=1.53
 if not big and outing.mount!=0:speed*=2.23 if outing.mount==1 else 3.54
 if outing.light.glow_run>0. and not big and not walking:
  if motion.length()<.1:direction=outing.light.stride_dir
  else:outing.light.stride_dir=direction
  speed=minf(105.,speed*1.76+36.)
 # F01: precision locomotion at tiny scale; guided routes and unlocked
 # traversal abilities retain their established speeds and save semantics.
 var precision_gait=not big and not Map.little(where()) and not walking and outing.mount==0 and not swimming() and outing.light.glow_run<=0.
 if precision_gait:
  speed=factor*(2.7 if sprint else 1.15)
 if walking:
  var delta=route[0]-where()
  direction=delta.normalized()
  speed=31. if big else 10.7
  if pin>=17 or not Map.little(where()):
   speed=(84. if Home.indoors(where()/Home.U) else 139.) if big else 21.
  if running:speed*=1.33
  if not big and outing.mount!=0:speed*=1.81
  var facing=atan2(-direction.x,-direction.y)
  var landmark=pin>=17 or pin in [7,8,9,5,13,14,15,16] or (pin==-1 and active_district()>=0)
  # Turn on approach, before the player can start a size change at the landmark.
  if route.size()==1 and landmark:
   var near=1.-smoothstep(.34,1.23,delta.length()/speed)
   var look_at_end=Home.FACE[pin-17] if pin>=17 else (PI if pin==13 else 0.)
   facing=lerp_angle(facing,look_at_end,near)
  yaw=lerp_angle(yaw,facing,1.-exp(-dt*6.))
  var dest=where().move_toward(route[0],speed*dt)
  vel=Map.xyz(direction*speed)
  if not move_to(dest):
   reset_input()
   say("Lối hẹp. Mở bản đồ để đi tiếp.")
  elif dest.distance_to(route[0])<.01:
   route.pop_front()
   if route.is_empty():
    reset_input()
    var at=pin
    pin=-1
    if landmark:
     yaw=Home.FACE[at-17] if at>=17 else (PI if at==13 else 0.)
     if at>=17:
      pitch=Home.VIEW[at-17]
      if at in [18,19,20,21,22,24,28,29,30,31,32,33,34,35]:eyes=big
      else:eyes=false
      print("HOME_AT ",at-17)
     hero.rotation.y=yaw
    if at==9:pitch=.26
    save_game()
    print("P04_AT ",stage)
    print("GARDEN_AT ",at)
 else:
  vel=vel.lerp(Map.xyz(direction*speed),1.-exp(-dt*14.))
  if vel.length()>.04:
   for axis in [0,2]:
    var p=hero.position
    p[axis]+=vel[axis]*dt
    if not move_to(Map.flat(p)):
     settle_at_edge(Map.flat(p))
     vel[axis]=0.
     if Map.WALL.grow(5.).has_point(Map.flat(p)):say("Chỉ tí hon lọt qua hốc có hai đèn.")
     elif Map.stream(Map.flat(p)):say("Lớn lên để lội, hoặc đi theo cống.")
     elif not Home.LAND.grow(-.32).has_point(Map.flat(p)/Home.U):say("Hàng rào • Đi dọc theo bờ.")
     else:say("Đi vòng qua hoặc chọn điểm trên sơ đồ.")
 var here=where()
 var label=Map.zone(here)
 if label!=last_zone:
  last_zone=label
  print("GARDEN_ZONE ",label," ",big)
  save_game()
 if not big:
  for i in Map.LOOT.size():
   if tasks[i]==3 and here.distance_to(Map.LOOT[i])<1.97:collect(i)
 if vel.length()>.07:
  after_move=true
  if elapsed-save_time>.85:save_game()
 elif after_move:
  after_move=false
  save_game()
 # Convert movement speed (which varies with world scale) into gait speed.
 var run_pose=sprint or (walking and running)
 var moved=Map.xyz(here-previous)/maxf(dt,.00001)
 var gait_speed=moved/maxf(speed,.01)*(5.7 if run_pose else 3.12)
 hero.boot_floor=boot_rise if not big and outing.mount==0 and Home.DECK.grow(.012).has_point(where()/Home.U) else Callable()
 if precision_gait and not swimming():
  # Use actual movement after collision in model-local units, not input speed.
  hero.animate(dt,moved/maxf(factor,.001),true,1. if run_pose else 0.,moved.length()*dt/maxf(factor,.001))
 else:
  hero.animate(dt,Vector3.ZERO if outing.mount!=0 else gait_speed,not swimming() and outing.mount==0,1. if run_pose else 0.)

# F02: sample in proportion to the current avatar size, then refine first
# hit. Keep the same authored estate ray data and never change movement.
func estate_camera_arm(focus,axis,arm,under):
 var step=minf(2.,maxf(.03,factor*.20))
 var n=clampi(ceili(arm/step),5,160)
 var margin=clampf(factor*.0033,.002,.12)
 for i in range(1,n+1):
  var d=arm*i/n
  if not estate_camera_blocked(focus+axis*d,under,margin):continue
  var low=arm*(i-1)/n
  var high=d
  for j in range(8):
   var middle=(low+high)*.5
   if estate_camera_blocked(focus+axis*middle,under,margin):high=middle
   else:low=middle
  return maxf(0.,low-margin*Home.U)
 return arm

func estate_camera_blocked(sample,under,margin):
 if not under:sample.y=maxf(sample.y,hero.position.y+.09*factor)
 return Home.ray_blocked(Map.flat(sample)/Home.U,sample.y/Home.U,margin)

func refresh(snap,dt=0.):
 frame_dt=dt
 outing.before_move()
 if outing.mount!=0 and vel.length()>.02:hero.rotation.y=lerp_angle(hero.rotation.y,atan2(-vel.x,-vel.z),1.-exp(-dt*13.))
 outing.show_actor(dt)
 if swimming():swim_pose()
 if outing.kind:
  outing.draw_zone(snap,dt)
  outing.light.illuminate(dt,snap)
  outing.hud()
  return
 var smooth=1. if snap else 1.-exp(-dt*7.)
 var large=clampf(log(factor/Home.TINY)/log(100.),0.,1.)
 var slide=anim=="slide"
 var side=(sin(PI*clampf(timer/7.6,0.,1.)) if slide else 0.)
 if anim not in ["grow","shrink"]:
  orbit=lerp_angle(orbit,yaw,smooth)
 var outside=not Map.little(where())
 var at_home=Home.indoors(where()/Home.U)
 var eye_weight=smoothstep(.62,1.,large) if eyes else 0.
 var land_angle=clampf(pitch,-.96,1.43)
 var view_pitch=pitch
 if outside and eyes and pitch>.49:
  view_pitch=lerpf(.19,pitch,large)
  land_angle=view_pitch
 tilt=lerpf(tilt,lerpf(lerpf(view_pitch,land_angle,large),view_pitch,eye_weight),smooth)
 dist=lerpf(dist,float([5.,8.5,12.][mode]),smooth)
 hero.scale=Vector3.ONE*factor
 var focus=hero.position+Vector3.UP*1.12*factor
 camera.near=minf(.66,.076*factor)
 var arm=(dist+(5.4 if outing.mount>0 else 0.))*lerpf(factor,4.6*factor/5.,large)+side*6.
 if outside and large>.0:
  arm=lerpf(arm,(3.1 if at_home else 4.8)*factor,large)
 var angle=tilt+side*.19
 var offset=side*.99

 var axis=Vector3(0,sin(angle),cos(angle)).rotated(Vector3.UP,orbit+offset)
 var under=Map.inside(where())
 camera.far=2550.
 if under:camera.far=162.
 if under:arm=minf(arm,8.)
 if large<.5 and not slide:
  for i in range(1,29):
   var distance=arm*i/28.
   var sample=focus+axis*distance
   var q=Map.flat(sample)
   var roof=6.2 if Map.PORT.has_point(q) else (-.24 if Map.CROSS.has_point(q) and not Map.PIPE.has_point(q) else 6.)
   if Map.WALL.grow(.45).has_point(q) and (not Map.conduit(q) or sample.y>roof or sample.y<Map.level(q,false)+.25):
    arm=maxf(.75,distance-.61)
    break
 if outside:arm=estate_camera_arm(focus,axis,arm,under)
 if snap or anim!="" or arm_limit>arm:arm_limit=arm
 else:arm_limit=lerpf(arm_limit,arm,1.-exp(-10.*dt))
 arm=arm_limit
 if outside:eye_weight=maxf(eye_weight,1.-smoothstep(.94,1.47,arm/factor))
 hero.visible=eye_weight<.82
 var eye=hero.position+Vector3.UP*1.53*factor
 camera.position=(focus+axis*arm).lerp(eye,eye_weight)
 if not under:camera.position.y=maxf(camera.position.y,hero.position.y+.09*factor)
 if factor<Home.U and not under:
  camera.position.y=maxf(camera.position.y,Home.deck_height(Map.flat(camera.position)/Home.U)*Home.U+.1*factor)
 camera.look_at(camera.position-axis,Vector3.UP)
 if world_env:
  world_env.fog_density=.0023 if under else lerpf(.00056,.00028,large)
  world_env.fog_light_color=Color("1c5667") if under else Color("9bbeb5")
  world_env.ambient_light_energy=.65 if under else .36
 grove.update_gap(self)
 grove.update_world(self)
 grove.home.animate(things,elapsed)
 grove.home.scan(eyes and big and home_place()==21 and journey.earned(9),elapsed)
 outing.light.illuminate(dt,snap)
 if not hero.visible:
  for x in [grove.motif,grove.wick,grove.belt,grove.shade]:x.hide()
 status.text="F01 r1    •    "+("NGƯỜI" if big else "TÍ HON  1/100")+"   /   "+Map.zone(where())
 var k=local_target()
 title.text=["Hai bờ, nhiều lối","Lấy chỉ ở hiên","Cuộn chỉ của Hạ","Căng chỉ qua khe","Đai trượt","Bến Thanh Diệp"][stage]
 hint.text=["Lớn để lội • Tí hon đi cống bên phải.","Lớn lên để mang cuộn chỉ.","Gửi cánh hoa để lấy chỗ cho chỉ.","Căng chỉ ở cuống lá đầu tiên.","Bện, đeo đai rồi trượt qua khe.","Đã tới ngôi làng."][stage]
 if stage==2 and stored:hint.text="Còn một chỗ trống cho cuộn chỉ."
 cam_btn.text=["Góc gần","Góc xa","Góc cao"][mode]
 backpack.text="Ba lô  %d/2"%(1+int(not stored)+int(taken and not built))
 size_button.text="Thu nhỏ" if big else "Lớn lên"
 action.text=["Xem khe","Lớn lên","Lấy chỉ" if stored else "Gửi đồ","Căng chỉ","Thu nhỏ" if big else ("Bện đai" if not braid else ("Đeo đai" if not worn else "Trượt qua")),"Đã tới"][stage]
 if stage in [2,3] and not big:action.text="Lớn lên"
 if arrived:
  title.text="Trở về cuống lá" if backwards else "Gặp Hạ ở bến"
  hint.text="Trượt ngược để về hiên." if backwards else "Theo hàng đèn đến gặp Hạ."
  action.text="Thu nhỏ" if big else ("Trượt về" if backwards else "Nói với Hạ")
 if not close_to_mark():action.text="Dẫn đường" if stage>0 or arrived else "Đến cuống lá"
 if big and not arrived and stage==0:
  title.text="Bãi cạn"
  hint.text="Lội qua nước để gặp Hạ."
  action.text="Lội qua nước"
 if under:
  title.text="Theo đèn xanh"
  hint.text="Ngã ba giữa cống dẫn vào xóm."
  if Map.PORT.has_point(where()):hint.text="Nhặt ngọc để chạy guồng nước." if not gem else ("Sen đã nối hai bờ phía tây." if opened else "Gắn ngọc vào guồng nước.")
 if k!=-1:
  title.text=Map.NAMES[k]
  if k in [7,13]:
   action.text="Thu nhỏ" if big else ("Vào xóm" if not gem else ("Tới guồng" if not opened else "Xuyên cống"))
   hint.text="Đi thẳng qua cống hoặc rẽ vào xóm."
  elif k in [8,9]:
   action.text=("Tới guồng" if gem else "Nhặt ngọc") if k==8 else ("Bật guồng" if gem else "Tìm ngọc")
   if opened:action.text="Ra bờ bắc"
  else:
   hint.text="Làm nhiệm vụ hoặc đi tiếp tùy bạn."
   action.text="Vào "+Map.NAMES[k]
 var i=active_district()
 if i>=0:
  var task=tasks[i]
  title.text=Map.NAMES[14+i]+"   "+str(task)+"/3"
  hint.text=Haven.TIPS[i][task] if task<3 else "Đến vòng sáng nhận hạt gió."
  action.text="Nhận hạt" if task==3 else Haven.ACTIONS[i][task]
  if not close_to_mark():action.text="Đi theo dấu"
  if big:
   hint.text="Thu nhỏ ở đây để gặp cư dân."
   action.text="Thu nhỏ"
  elif i==2 and task==2 and close_to_mark():
   action.text="Thả diều!" if Haven.wind(elapsed)>=.38 else "Chờ gió"
 elif Map.district(where())>=0:
  var district=Map.district(where())
  title.text=Map.NAMES[14+district]+"  •  Đã giúp"
  hint.text=Haven.FINISH[district]
  if stage==0 and not arrived and big:action.text="Tới bến Hạ"
 if outside:
  var action_id=near_action()
  title.text=Map.zone(where())
  status.text="F01 r1    •    "+("NGƯỜI" if big else "TÍ HON  1/100")+"    /    NHÀ TÔI"
  hint.text="Kéo để nhìn  •  Nhà tôi mở sơ đồ"
  action.text=Home.ROOMS[home_suggestion()]
  if action_id>0:
   var done=things.has(Home.FLAGS[action_id-1])
   hint.text=Home.EFFECT[action_id-1] if done else "Chạm nút vàng để dùng đồ vật."
   action.text=(Home.OFF[action_id-1] if done else Home.ON[action_id-1]) if big else "Lớn lên"
  elif not big:hint.text="Lớn lên để dùng vật dụng trong nhà."
  elif home_place()==12:hint.text="Phòng ở hai bên • Vườn ở cuối sảnh."
  elif home_place()==8:hint.text="Cổng đã khóa • Đi dạo trong sân."
 if big and (outside or eyes):cam_btn.text="Theo sau" if eyes else "Mắt nhìn"
 if outside and home_place()==0:
  hint.text="Chọn Đến khế để tìm Đốm." if not outing.light.won(6) else "Đốm đang đợi ở Bến Mít."
  if outing.light.finished:hint.text="Đêm hội ở ao súng. Thu nhỏ để lướt."
 if pin>=0:
  title.text=Map.tag(pin)
  action.text="Đi tiếp"
  hint.text="Đi bộ đến dấu trên bản đồ."
  if pin>=17:hint.text="Kéo cần để tự đi  •  H mở sơ đồ" if big else "Có thể lớn lên để di chuyển nhanh."
 if walking:action.text="Dừng đi"
 if anim!="":
  action.text={"slide":"Đang trượt","grow":"Lớn lên…","shrink":"Thu nhỏ…","weave":"Đang bện"}[anim]
  hint.text="Giữ chắc đai!" if slide else "Đợi một chút nhé…"
 pace_button.text="Đi bộ" if running else "Chạy"
 for b in [size_button,action,map_button,backpack,home_button,pace_button]:
  b.disabled=anim!=""
  b.visible=not paused
 if hint_time>0.:hint.text=note
 outing.hud()
 tide_btn.visible=not paused and anim=="" and big and not walking and pin<0 and outing.kind==0 and (outing.near()==4 or by_porch())
 if tide_btn.visible and by_porch():
  tide_btn.text="Thư của ông" if journey.earned(11) else "Gương đồng"
  hint.text="Ba đốm sáng chờ ông." if journey.earned(11) else "Gương của ông vừa bắt nắng."
 elif tide_btn.visible:
  tide_btn.text="Bến Trôi"
  hint.text="Bến Trôi  •  "+tide_berth if tide_berth!="" else "Tìm Miên hoặc thu nhỏ để lặn."
 if home_place()==21 and not walking and anim=="" and outing.kind==0:
  title.text="Vú sữa cổ thụ"
  hint.text="Chồi non đã mọc bên nhánh cũ." if journey.earned(9) else "Một cành khô giữa tán xanh."
  if big and journey.earned(9):
   cam_btn.text="Theo sau" if eyes else "Kính mạch"
   hint.text="Nước lên chồi  •  3/3 van mở" if eyes else "Bật Kính mạch để xem nước."
  action.text=("Mở sổ cây" if journey.earned(9) else "Soi lá héo") if big else "Lớn lên"
 if swimming():
  title.text="Bơi qua khe lá"
  hint.text="Kéo cần để bơi • Lên bờ để lớn."
  size_button.disabled=true
 elif swim_skill and not big and not outside and not walking and stage==0 and not arrived and k<0:
  hint.text="Bạn có thể bơi qua khe lá."
 if not valid:hint.text="Máy không lưu được tiến độ."
