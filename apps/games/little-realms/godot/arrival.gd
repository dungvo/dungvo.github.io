extends "res://journey.gd"
# One Journey, one web pack. Older saves are only imported by explicit choice.
var intro
var old=""
var saved_page=-1
var replay_only=false
const Passage=preload("res://root_walk.gd")
var crossing=false
var connected=false
var last_z=0.
var afterimage
var fade_picture
var fade_time=0.
var fade_frames=0
const PASSAGE_DURATION=1.12
const SLOT="user://lr-s01-r2.cfg"
var preview=false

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
 elif "--root-preview" in OS.get_cmdline_user_args():
  preview=true
 elif FileAccess.file_exists(SLOT) or FileAccess.file_exists("user://lr-s01.cfg"):
  blocked=logbook.load(SLOT if FileAccess.file_exists(SLOT) else "user://lr-s01.cfg")!=OK
  page=clampi(int(logbook.get_value("book","current",0)),0,11)
 if logbook.has_section_key("book","current") and not blocked and not logbook.get_value("opening","outside",false):saved_page=page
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
 if intro.resume_step==4 and saved_page<0 and not replay_only and logbook.get_value("opening","model",0)==1:intro.switch_model()
 if preview:
  intro.resume_step=4
  intro.act()
 if web:await RenderingServer.frame_post_draw
 print("JOURNEY_READY S01 ",intro.resume_step)

func checkpoint(n):
 if blocked:return
 logbook.set_value("opening","step",n)
 logbook.set_value("opening","model",intro.mode)
 logbook.set_value("opening","outside",true)
 if not store_slot():intro.storage_error=true

func store_slot():
 if preview:return true
 if blocked:return false
 if web:return web.writeJourney(logbook.encode_to_text())
 return logbook.save(SLOT)==OK

func persist():
 if testing:return super.persist()
 logbook.set_value("opening","outside",false)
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
 if dest==0 and logbook.get_value("opening","step",0)==4:
  if choice=="p00":dissolve()
  connected=true
  intro.process_mode=Node.PROCESS_MODE_DISABLED
  intro.hide()
  intro.hud_layer.hide()
  if choice!="p00":
   intro.opening=false
   intro.restore_point(4)
   if logbook.get_value("opening","model",0)==1:intro.switch_model()
  logbook.set_value("opening","model",intro.mode)
 else:
  intro.free()
  intro=null
 begin(dest)

func begin(dest):
 launch(dest)
 if layer.is_inside_tree():
  layer.show()
  print("JOURNEY_READY ",page," ",game.stage)
  return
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
 if connected and page==0 and game.hero.position.z> -3. and not game.walking:
  game.hint.text="Lùi về hốc cây • E đi tiếp"
  return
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

# Keep the actual last rendered frame while the paired entrance comes into view.
func dissolve(returning=false):
 if DisplayServer.get_name()=="headless":return
 var image=get_viewport().get_texture().get_image()
 if not image or image.is_empty():return
 if is_instance_valid(afterimage):afterimage.queue_free()
 afterimage=CanvasLayer.new()
 afterimage.layer=50
 add_child(afterimage)
 var picture=TextureRect.new()
 picture.texture=ImageTexture.create_from_image(image)
 picture.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 picture.mouse_filter=Control.MOUSE_FILTER_IGNORE
 afterimage.add_child(picture)
 picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var blend=ShaderMaterial.new()
 blend.shader=preload("res://root_light.gdshader")
 blend.set_shader_parameter("returning",returning)
 picture.material=blend
 fade_picture=picture
 fade_time=0.
 fade_frames=0

func fade_step(dt):
 if not is_instance_valid(fade_picture):return
 # Do not charge scene setup or the whole cost of a long frame to the dissolve.
 fade_frames+=1
 if fade_frames==1:return
 fade_time+=minf(dt,.12)
 var t=minf(1.,fade_time/PASSAGE_DURATION)
 fade_picture.material.set_shader_parameter("progress",t)
 if t>=1.:
  afterimage.queue_free()
  fade_picture=null
  print("S01_FADE_DONE ",fade_frames)

func launch(i):
 if connected and i==0 and game:
  intro.hero.reparent(intro,false)
 if connected and i!=0:
  connected=false
  intro.free()
  intro=null
 super.launch(i)
 if not connected:return
 if intro.in_hollow:
  # Enter at the matching edge, preserving the objective counter.
  game.hero.position=Vector3(intro.pos.x*2.5,0.,0.)
  game.yaw=0.
  game.refresh(true)
 game.hero.hide()
 intro.hero.reparent(game,false)
 intro.hero.scale=Vector3.ONE*2.5
 last_z=game.hero.position.z
 Passage.porch(game,intro)
 sync_scout(0.)

func sync_scout(dt):
 var v=game.vel
 intro.clock+=dt
 intro.stride+=v.length()*dt*TAU/1.55
 intro.update_pose(dt,Vector2(v.x,v.z)*dt)
 var offset=intro.hero.position.y-.115
 intro.hero.position=game.hero.position+Vector3.UP*(offset*2.5+.075*float(game.hero.position.z> -1.))
 intro.hero.scale=Vector3.ONE*2.5

func _process(dt):
 fade_step(dt)
 super._process(dt)
 if not connected or not game or locked or crossing:return
 sync_scout(dt)
 if game.paused or cover.visible:return
 var at=game.hero.position
 if last_z<Passage.PORCH and at.z>=Passage.PORCH and abs(at.x)<1.65 and game.vel.z>0.:
  crossing=true
  call_deferred("return_to_root")
 last_z=at.z

func return_to_root():
 crossing=false
 if not game or locked or not connected or game.paused or cover.visible:return
 dissolve(true)
 game.reset_input()
 # Save on the porch side, never on the return trigger itself.
 var lateral=clampf(game.hero.position.x/2.5,-.43,.43)
 game.hero.position=Vector3(lateral*2.5,0,0)
 game.yaw=0.
 game.save_game()
 intro.hero.reparent(intro,false)
 game.free()
 game=null
 connected=false
 layer.hide()
 scenic=false
 intro.process_mode=Node.PROCESS_MODE_INHERIT
 intro.show()
 intro.hud_layer.show()
 intro.moving_out=false
 intro.release_pad()
 intro.pos=Vector2(lateral,Passage.EXIT+.48)
 intro.hero.rotation.y=0.
 intro.in_hollow=true
 intro.cam.current=true
 intro.render_player(0.,Vector2.ZERO)
 intro.draw_state()
 checkpoint(4)
 print("S01_RETURN ",intro.pos)
