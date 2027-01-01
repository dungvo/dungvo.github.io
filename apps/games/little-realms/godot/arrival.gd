extends "res://journey.gd"
# One Journey, one web pack. Older saves are only imported by explicit choice.
var intro
var old=""
var saved_page=-1
var replay_only=false
const SLOT="user://lr-s01.cfg"

func _ready():
 testing="--test" in OS.get_cmdline_user_args()
 if testing:
  launch(0)
  build_book()
  call_deferred("verify")
  return
 if OS.has_feature("web"):
  web=JavaScriptBridge.get_interface("window")
  replay_only=int(web.replayIntro())==1
  old=web.resumeOld()
  load_story()
  if int(web.hasRoute())==1:
   begin(page)
   return
 elif FileAccess.file_exists(SLOT):
  blocked=logbook.load(SLOT)!=OK
  page=clampi(int(logbook.get_value("book","current",0)),0,11)
 if logbook.has_section_key("book","current") and not blocked:saved_page=page
 intro=preload("res://first_light.gd").new()
 intro.resume_page=saved_page
 intro.can_import=old!="" and saved_page<0
 intro.resume_step=clampi(int(logbook.get_value("opening","step",0)),0,4)
 if replay_only:
  saved_page=-1
  intro.resume_page=-1
  intro.resume_step=0
  intro.can_import=false
 intro.progress.connect(checkpoint)
 intro.depart.connect(leave_study,CONNECT_DEFERRED)
 add_child(intro)
 if web:await RenderingServer.frame_post_draw
 print("JOURNEY_READY S01 ",intro.resume_step)

func checkpoint(n):
 if blocked:return
 logbook.set_value("opening","step",n)
 if not store_slot():intro.storage_error=true

func store_slot():
 if blocked:return false
 if web:return web.writeJourney(logbook.encode_to_text())
 return logbook.save(SLOT)==OK

func persist():
 if testing:return super.persist()
 logbook.set_value("book","current",page)
 logbook.set_value("book","local",from_garden)
 return store_slot()

func leave_study(choice):
 if not is_instance_valid(intro):return
 var dest=0
 if choice=="old":
  var cfg=ConfigFile.new()
  if cfg.parse(old)!=OK or not cfg.has_section_key("book","current"):
   intro.import_failed()
   return
  logbook=cfg
  dest=clampi(int(logbook.get_value("book","current",0)),0,11)
  from_garden=logbook.get_value("book","local",false)==true
 elif choice=="continue" and saved_page>=0:dest=saved_page
 else:
  from_garden=false
  logbook.set_value("opening","step",4)
 intro.free()
 intro=null
 begin(dest)

func begin(dest):
 launch(dest)
 build_book()
 var again=Button.new()
 game.button(cover,again,"Mở đầu",restart_intro)
 again.position=Vector2(22,10)
 again.custom_minimum_size=Vector2(128,46)
 again.visible=web!=null
 if web:await RenderingServer.frame_post_draw
 print("JOURNEY_READY ",page," ",game.stage)

func restart_intro():
 if web:
  game.save_game()
  web.startOver()

func _input(event):
 if not game:return
 super._input(event)

func opening_hint():
 if game.paused or scenic or cover.visible:return
 if page==0 and game.stage==0 and not game.walking:
  game.hint.text="Đi theo vòng sáng • E dẫn đường"
 if page!=4 or game.atlas.visible or game.anim!="" or game.walking:return
 var trip=game.outing
 if trip.kind==1 and trip.climbing.is_empty() and trip.completed(1):
  game.hint.text="Đã lấy kim • E để rời bàn"
 elif trip.kind==1 and trip.climbing.is_empty():
  game.hint.text="E / Space • "+game.action.text
 elif trip.kind==0 and game.pin<0 and game.home_place()==0 and game.big and trip.destination()==1 and game.hint_time<=0.:
  game.hint.text="Tìm kim • Q hoặc nút vàng"
 elif trip.kind==0 and trip.near()==1 and trip.completed(1) and game.hint_time<=0.:
  game.hint.text="Đã có kim • Q tới Thành Kiến"

func _unhandled_input(event):
 if not game or cover.visible or game.paused or page not in [0,4]:return
 if page==4 and (game.atlas.visible or game.outing.kind==8):return
 if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_E:
  game.guide()
  get_viewport().set_input_as_handled()

func _exit_tree():
 if not game:
  for widget in [layer,cover,book,viewfinder,route_art,ledger,tag,heading,garden]:
   if is_instance_valid(widget) and not widget.get_parent():widget.free()
