extends Node
# One scene at a time. Legacy slots are inputs only.
const SCENES=[preload("res://dew.gd"),preload("res://mail.gd"),preload("res://leaf.gd"),preload("res://courier.gd"),preload("res://thread.gd"),preload("res://lantern.gd"),preload("res://rescue.gd")]
const SECTIONS=["trip","mail","leaf","courier","thread","village","rescue"]
const NAMES=["Ba dấu chân sau mưa","Người đưa thư mắc kẹt","Chiếc lá rách đôi","Băng qua sân gạch","Sợi chỉ bắc qua vực","Đèn làng Thanh Diệp","Giải cứu trên tán lá"]
const THINGS=["Đèn hiên","Dây đeo","Bản đồ","Hồi âm","Bện đai","Đèn làng","Lượn lá"]
const INTRO=["Theo dấu chân tìm đèn cho Mộc.","Đèn soi thấy túi thư mắc trên rễ.","Dây của Mộc buộc được cờ lên lá.","Theo bản đồ, tìm đường đến nhà Hạ.","Hạ cất cuộn chỉ dưới hiên. Hãy tới khe lá.","Hạ đang đợi dầu đèn. Hãy tìm Mộc bên bến.","Mộc  “Có tiếng gọi trên ngọn lá. Theo mình!”"]
const FILE="user://lr-journey-v1.cfg"
var logbook=ConfigFile.new()
var page=0
var game
var layer=CanvasLayer.new()
var cover=ColorRect.new()
var book=Button.new()
var entries=[]
var ledger=Label.new()
var tag=Label.new()
var heading=Label.new()
var clock=0.
var web
var locked=false
var testing=false
var blocked=false
var garden=Button.new()
var gate=-1
var grow_outside=false
var reopen=false
var home_start=false
var night_start=false
var ant_start=false
var from_garden=false

func _ready():
 testing="--test" in OS.get_cmdline_user_args()
 if OS.has_feature("web"):web=JavaScriptBridge.get_interface("window")
 if not testing:load_story()
 launch(page)
 build_book()
 if testing:call_deferred("verify")
 elif web:
  await RenderingServer.frame_post_draw
  print("JOURNEY_READY ",page," ",game.stage)

func progress_of(raw,i):
 var c=ConfigFile.new()
 if raw=="" or c.parse(raw)!=OK:return -1
 var step=c.get_value(SECTIONS[i],"step",-1)
 return step if step is int and step>=0 and step<=5 else -1

func load_story():
 var raw=web.readJourney("lr.journey.v1") if web else FileAccess.get_file_as_string(FILE) if FileAccess.file_exists(FILE) else ""
 if raw!="" and logbook.parse(raw)!=OK:
  blocked=true
  logbook.clear()
 var fresh=not logbook.has_section_key("book","current")
 page=clampi(int(logbook.get_value("book","current",0)),0,SCENES.size()-1)
 var origin=int(web.storyFrom()) if web else -1
 for i in 4:
  var legacy="user://lr-p0%d-r1.cfg"%i
  var old=web.readJourney("lr.p0%d.r1"%i) if web else FileAccess.get_file_as_string(legacy) if FileAccess.file_exists(legacy) else ""
  var n=progress_of(old,i)
  if n<0:continue
  var prev=progress_of(logbook.get_value("pages",str(i),""),i)
  if prev<0 or (i==origin and n>prev):
   capture(i,old,n)
   print("JOURNEY_IMPORT ",i," ",n)
  if fresh and n>0:page=maxi(page,i+int(n==5))
  if i==origin:page=i+int(n==5)
 if fresh and page==0 and not logbook.has_section("pages"):page=4
 from_garden=logbook.get_value("book","local",false)==true
 if web:
  var requested=int(web.storyEntry())
  if requested in [0,1,2,3,4,5,6]:
   page=requested
   from_garden=false
  night_start=int(web.nightEntry())==1
  ant_start=int(web.antEntry())==1
  home_start=ant_start or night_start or int(web.homeEntry())==1
  if home_start:
   page=4
   from_garden=false
  reopen=page==4 and requested==4

func bridge_state():
 var raw=logbook.get_value("pages","4","")
 var cfg=ConfigFile.new()
 if raw!="":cfg.parse(raw)
 return cfg

func snapshot():
 return logbook.get_value("pages",str(page),"")

func earned(i):
 return logbook.get_value("medals",str(i),false)==true

func capture(i,raw,n):
 logbook.set_value("pages",str(i),raw)
 if n==5:
  logbook.set_value("medals",str(i),true)
  if i==3:
   var c=ConfigFile.new()
   c.parse(raw)
   var mask=int(logbook.get_value("book","sun",0))|int(c.get_value("courier","seeds",0))
   logbook.set_value("book","sun",mask&7)

func sun():
 var bits=int(logbook.get_value("book","sun",0))
 return maxi(0,(bits&1)+((bits>>1)&1)+((bits>>2)&1)-int(logbook.get_value("book","spent",0)))

func persist():
 logbook.set_value("book","current",page)
 logbook.set_value("book","local",from_garden)
 if testing:return true
 if blocked:return false
 if web:return web.writeJourney(logbook.encode_to_text())
 return logbook.save(FILE)==OK

func record(cfg):
 capture(page,cfg.encode_to_text(),game.stage)
 return persist()

func launch(i):
 if game:
  game.free()
 page=i
 game=SCENES[i].new()
 game.journey=self
 add_child(game)
 game.menu.pressed.disconnect(game.resume)
 game.menu.pressed.connect(menu_pressed)
 # Keep the same equipment visible on the traveller as the scenery changes.
 if page in [1,2,3] and earned(0):
  game.grove.oval(Vector3(-.37,1.04,.27),Vector3(.21,.3,.21),"ffcd4f",0.,game.hero)
  for height in [.88,1.19]:
   game.grove.oval(Vector3(-.37,height,.27),Vector3(.24,.07,.24),"79462e",0.,game.hero)
 if page>=2 and earned(1):
  game.grove.add_form("box",Vector3(0,1.26,.237),Vector3(.091,.86,.06),"b9552c",Vector3(0,0,-.71),game.hero)
 if page>=3 and earned(2):
  game.grove.add_form("box",Vector3(.34,1.03,.22),Vector3(.23,.37,.12),"fff0bb",Vector3(0,0,-.25),game.hero)
 if page==4:
  if home_start:
   home_start=false
   if night_start:
    game.outing.light.evening=true
    night_start=false
   game.arrive_home()
   if ant_start:
    game.outing.guard.at_post()
    ant_start=false
  elif gate>=0:
   game.at_site(gate,gate==2 and grow_outside)
   if gate!=2 and grow_outside:game.resize_here()
  elif reopen and game.stage==5:game.continue_here()
  gate=-1
  reopen=false
  from_garden=false
 game.valid=persist()
 clock=4.5 if game.stage==0 else 0.
 book.text="Hành trình  •  P0%d"%page if page!=4 else "Hành trình"
 tag.text=INTRO[page] if page!=4 else ""
 if page==4:clock=0.
 locked=false
 print("JOURNEY_SCENE ",page," ",game.stage," ",badges())

func badges():
 var marks=""
 for i in SCENES.size():marks+="1" if earned(i) else "0"
 return marks

func prepare_menu(done):
 var again_btn=game.menu.get_parent().get_node_or_null("Again")
 if again_btn:again_btn.visible=done
 if not done:return
 game.menu.text="Tiếp  ›  "+NAMES[page+1] if page<SCENES.size()-1 else "Xem hành trình"
 if not game.menu.get_parent().has_node("Again"):
  var again=Button.new()
  game.button(game.menu.get_parent(),again,"Chơi lại phần này",replay)
  again.name="Again"
 if page==4:game.menu.get_parent().get_node("Again").text="Quay về bờ cũ" if game.worn else "Khám phá tiếp"
 elif from_garden:game.menu.text="Ra vườn  •  "+("Đi tìm "+NAMES[page+1] if page<6 else "Đi tiếp")
 print("JOURNEY_END ",page," ",badges())

func menu_pressed():
 if game.stage==5:forward()
 else:game.resume()

func forward():
 if locked or game.stage!=5:return
 if from_garden and page!=4:outside()
 elif page==SCENES.size()-1:toggle_book()
 else:switch_to(page+1)

func replay():
 if locked:return
 game.resume()
 clock=3.
 print("JOURNEY_AGAIN ",page)

func outside(grow=false):
 if locked or page==4:return
 if page==1 and game.move_kind!="" or page==2 and game.motion_kind!="" or page==6 and game.anim!="":return
 gate=page
 grow_outside=grow or (page==2 and not game.tiny)
 switch_to(4)

func visit(i):
 from_garden=true
 switch_to(i)

func switch_to(i):
 if locked:return
 locked=true
 game.reset_input()
 game.save_game()
 game.process_mode=Node.PROCESS_MODE_DISABLED
 cover.hide()
 call_deferred("launch",i)

func build_book():
 add_child(layer)
 layer.layer=8
 game.button(layer,book,book.text,toggle_book)
 game.button(layer,garden,"Ra vườn",outside)
 garden.custom_minimum_size=Vector2(150,72)
 book.custom_minimum_size=Vector2(234,72)
 game.text_line(layer,tag,24,"fff0c8")
 tag.mouse_filter=Control.MOUSE_FILTER_IGNORE
 tag.add_theme_stylebox_override("normal",game.box("102d2cef",14))
 layer.add_child(cover)
 cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 cover.color=Color("071e23c9")
 cover.hide()
 var panel=PanelContainer.new()
 cover.add_child(panel)
 panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
 panel.grow_horizontal=Control.GROW_DIRECTION_BOTH
 panel.grow_vertical=Control.GROW_DIRECTION_BOTH
 panel.add_theme_stylebox_override("panel",game.box("123935",25))
 var col=VBoxContainer.new()
 panel.add_child(col)
 col.add_theme_constant_override("separation",3)
 game.text_line(col,heading,29,"ffdc8b")
 game.text_line(col,ledger,22,"bce6cb")
 for i in SCENES.size():
  var line=Button.new()
  game.button(col,line,"",choose.bind(i))
  line.alignment=HORIZONTAL_ALIGNMENT_LEFT
  line.custom_minimum_size=Vector2(800,61)
  entries.append(line)
 game.button(col,Button.new(),"Trở lại  •  "+ "Hành trình của tôi",toggle_book,true)

func choose(i):
 if i==page:toggle_book()
 else:
  from_garden=false
  switch_to(i)

func toggle_book():
 if locked:return
 if cover.visible:
  cover.hide()
  game.process_mode=Node.PROCESS_MODE_INHERIT
  return
 game.reset_input()
 game.save_game()
 game.process_mode=Node.PROCESS_MODE_DISABLED
 heading.text="HÀNH TRÌNH THANH DIỆP     •     "+str(badges().count("1"))+"/"+str(SCENES.size())
 ledger.text="Chọn một chặng để đi tiếp   •   Hạt nắng mang về  %d/3"%sun() if game.valid else "Máy chưa lưu được hành trình."
 for i in SCENES.size():
  var n=progress_of(logbook.get_value("pages",str(i),""),i)
  var info="Chưa đi" if n<0 else "Mốc %d/5"%n
  if earned(i):info=THINGS[i]+("  •  %d/5"%n if n<5 else "  •  Đã xong")
  var row=entries[i]
  row.text="   P0%d     %s    ·    %s"%[i,NAMES[i],info]
  row.add_theme_stylebox_override("normal",game.box("276e59" if i==page else "102c2c"))
  row.add_theme_color_override("font_color",Color("ffdc8b" if earned(i) else "fff9e2"))
 cover.show()
 print("JOURNEY_BOOK ",page," ",badges())

func _input(e):
 if e is InputEventKey and e.pressed and not e.echo:
  if page!=4 and not cover.visible and (e.keycode==KEY_R or (e.keycode==KEY_C and page!=2)):
   outside(e.keycode==KEY_C)
   get_viewport().set_input_as_handled()
   return
  if e.keycode==KEY_J or (cover.visible and e.keycode in [KEY_ESCAPE,KEY_ENTER]):
   toggle_book()
   get_viewport().set_input_as_handled()

func _process(dt):
 if not game or locked:return
 var view=get_viewport().get_visible_rect().size
 var open=game.paused
 book.position=Vector2(view.x-book.size.x-49.,24) if open else Vector2((view.x-book.size.x)*.5,view.y-118)
 book.visible=not cover.visible and not (page==4 and game.atlas.visible)
 garden.visible=page!=4 and not cover.visible
 garden.position=Vector2(view.x-201.,view.y-116.) if open else Vector2(view.x-530.,24.)
 tag.visible=clock>0. and not open and not cover.visible
 if tag.visible:
  tag.position=Vector2((view.x-tag.size.x)*.5,view.y-199)
  clock-=dt

# Test with fresh in-memory slots, real scenes and the same actions as the player.
func settle():
 for i in 9600:
  game.advance(.016,Vector2.ZERO)
  if game.walking:continue
  if page==1 and game.move_kind!="":continue
  if page==2 and game.motion_kind!="":continue
  if page in [4,6] and game.anim!="":continue
  break
 game.refresh(true)

func verify():
 for i in 4:
  assert(page==i)
  game.set_process(false)
  if page==0:
   for j in 5:
    game.guide()
    settle()
  elif page==1:
   assert(game.history)
   for j in 6:
    game.guide()
    settle()
    game.interact()
    settle()
  elif page==2:
   assert(game.has_strap)
   for j in 20:
    if game.paused:break
    game.interact()
    settle()
  else:
   assert(game.known)
   for j in 20:
    if game.paused:break
    if game.choosing() and game.stage==3:game.direct()
    else:game.guide()
    settle()
  assert(game.stage==5 and earned(page) and game.paused)
  game.menu.pressed.emit()
  await get_tree().process_frame
  await get_tree().process_frame
 assert(page==4 and badges()=="1111000")
 game.set_process(false)
 for i in 5:
  game.guide()
  settle()
 assert(game.pouch and game.depot.visible and not game.taken)
 game.store_petal()
 game.resume()
 for i in 6:
  game.guide()
  settle()
 assert(game.worn and game.built and game.stored and game.learned)
 var text=logbook.encode_to_text()
 logbook.clear()
 var result=logbook.parse(text)
 assert(result==OK)
 launch(4)
 game.set_process(false)
 assert(game.stage==4 and game.worn and game.built and game.stored)
 for i in 2:
  game.guide()
  settle()
  assert(game.arrived and not game.paused)
  game.guide()
  settle()
  game.guide()
  assert(game.paused and badges()==("1111100" if i==0 else "1111111"))
  toggle_book()
  assert(cover.visible)
  toggle_book()
  if i==0:
   var previous=logbook.get_value("pages","4","")
   game.menu.pressed.emit()
   await get_tree().process_frame
   await get_tree().process_frame
   assert(page==5 and game.knows and game.equipped and game.span)
   exercise_village()
   var saved_lamp=logbook.get_value("pages","5","")
   game.menu.pressed.emit()
   await get_tree().process_frame
   await get_tree().process_frame
   assert(page==6 and game.lit and game.trust==3 and game.knot and game.worn and game.span)
   exercise_canopy()
   assert(logbook.get_value("pages","5","")==saved_lamp)
   assert(logbook.get_value("pages","4","")==previous)
   launch(4)
   game.set_process(false)
  replay()
  settle()
  game.guide()
  settle()
  game.guide()
  settle()
  assert(not game.arrived and game.stage==4)
  game.bag()
  game.unmake()
  assert(game.stage==3 and not game.built and game.learned and not game.worn)
  for j in 3:
   game.guide()
   settle()
  assert(game.stage==4 and game.worn)
 launch(0)
 assert(game.stage==5 and game.menu.visible)
 replay()
 assert(game.stage==0 and earned(0))
 print("PASS JOURNEY 0-4, keepsakes, storage, equipped reload, zip, return, dismantle, rebuild and replay")
 get_tree().quit()


func village_act(other=false):
 if other:game.other()
 else:game.guide()
 settle()
 assert(not game.walking)

func exercise_village():
 for scenario in 4:
  game.set_process(false)
  if scenario==3:
   logbook.set_value("book","sun",1)
   assert(sun()==1)
  if scenario==2:
   village_act(true)
   village_act()
   assert(game.oil and game.stage==0)
   launch(5)
   game.set_process(false)
   assert(game.oil)
  village_act()
  village_act()
  if scenario!=2:
   assert(game.stage==1)
   village_act(scenario==1)
   for turn in 8:
    if game.oil:break
    village_act()
  assert(game.stage==4 and game.oil and not game.lit)
  var entry=game.account()
  launch(5)
  game.set_process(false)
  assert(game.account()==entry and game.oil)
  village_act()
  village_act()
  assert(game.lit and not game.oil)
  launch(5)
  game.set_process(false)
  assert(game.lit and game.grove.light.light_energy>0. and not game.oil)
  assert(sun()==0)
  for turn in 2:
   if game.trust()==3:break
   village_act(true)
   village_act()
  assert(game.trust()==3)
  village_act()
  village_act()
  assert(game.stage==5 and badges()=="1111110")
  print("PASS P05 route ",scenario," ",entry)
  if scenario<3:replay()
 print("PASS P05 store, blossom press, bottle, carried seed, reload and light")

func reload_rescue():
 var data=logbook.encode_to_text()
 logbook.clear()
 var result=logbook.parse(data)
 assert(result==OK)
 launch(6)
 game.set_process(false)

func exercise_canopy():
 for id in [1,2]:
  game.set_process(false)
  if id==2:
   replay()
   assert(game.learned and not game.rescued)
  village_act()
  assert(game.near_goal())
  village_act()
  assert(game.stage==1)
  village_act(id==2)
  assert(game.route==id and game.near_goal())
  if id==2:
   village_act()
   reload_rescue()
   assert(game.scraps==1)
   village_act()
   village_act()
   village_act()
  game.guide()
  assert(game.anim==("rope" if id==1 else "leaf"))
  game.advance(.14,Vector2.ZERO)
  game.save_game()
  reload_rescue()
  assert(not game.rescued and game.stage==2)
  village_act()
  assert(game.rescued and game.stage==3)
  village_act()
  if id==1:
   assert(not game.learned)
   village_act()
  assert(game.learned and game.anim=="")
  game.vane=4.
  game.guide()
  game.advance(.02,Vector2.ZERO)
  assert(game.anim=="wind")
  for k in 480:game.advance(.01,Vector2.ZERO)
  assert(game.anim=="glide")
  game.save_game()
  reload_rescue()
  assert(game.learned and game.near_goal() and game.stage==3 and game.rescued)
  game.guide()
  for frame in 1200:
   if game.stage==4:break
   var x=0.
   if id==2:
    for ring in game.TreeTop.RINGS:
     if game.hero.position.z>ring.z:
      x=clampf(ring.x-game.hero.position.x,-1.,1.)
      break
   game.advance(.016,Vector2(x,0))
  assert(game.stage==4 and (id==1 or game.rings()==3))
  reload_rescue()
  assert(game.stage==4 and game.moc.position.distance_to(game.hero.position)<3. and game.van.position.distance_to(game.hero.position)<3.)
  village_act()
  village_act()
  assert(game.paused and game.stage==5 and badges()=="1111111")
  reload_rescue()
  assert(game.stage==5 and game.route==id and game.learned)
  print("PASS P06 route ",id," with ",game.rings()," rings and badges ",badges())
