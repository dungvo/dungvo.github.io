extends "res://thread.gd"
# One continuous chapter in the Journey estate. Chapter01.tscn also supports F5.
const Story=preload("res://chapter01_state.gd")
const Paper=preload("res://chapter01_paper.gd")
var story=Story.new()
var target=Vector2.ZERO
var marker=Label3D.new()
var crumbs=Label.new()
var follow=Button.new()
var inspect_panel=PanelContainer.new()
var inspect_mode=""
var focus_slider=HSlider.new()
var inspect_text=Label.new()
var confirm=Button.new()
var rotations=[1,3,2,1]
var tiles=[]
var tile_art=[]
var paper_grid=GridContainer.new()
var clue_sheet=Paper.new()
var map_view=Paper.new()
var compare_row=HBoxContainer.new()
var old_map=Paper.new()
var new_map=Paper.new()
var answers=HBoxContainer.new()
var night_answer=-1
var map_btn=Button.new()
var map_open_from_bag=false
var reset_puzzle=Button.new()
var dropped=Node3D.new()
var flashlight_node=OmniLight3D.new()
var wait_at_root=0.
var props={}
var family={}
var dog_actor=Node3D.new()
var reveal=Node3D.new()
var consume_water=Button.new()
var consume_biscuit=Button.new()
var memory_only=false
var save_slot=Story.FILE
var save_loaded=false
var save_blocked=false
var finishing=false
var replay_btn=Button.new()
var active=false
var story_note=""
var story_note_time=0.
var bag_open=false
var clue_picker=HBoxContainer.new()
var clue_choices=[]
var dialog_open=false
var wrist=Node3D.new()
var ending_delay=0.
var zoom_lens=Button.new()
var microscope_40=false
var reading_time=0.
var lamp_on=true
var light_button=Button.new()
var inner_curtain=ColorRect.new()
var help_puzzle=Button.new()
var focus_help=Button.new()
var energy_fraction=0.
var journal=Button.new()
const LINES={
 "mother":["Mẹ","Con cất đồ chơi của em giúp mẹ nhé.\nXong rồi ra hiên xem ba cần gì."],
 "toy_b":["Em","Anh xem này, em vẽ đẹp không?\n\n— Đẹp chứ! Cất đồ chơi đi, kẻo Bông tha mất đấy."],
 "father":["Ba","Hai quả ổi ở cành thấp chín rồi.\nCon lấy giỏ, hái giúp ba rồi mang vào bếp nhé."],
 "guava_b":["Ba","Đợi con kiến bò hết đã, con.\nBé thế mà nó cũng biết đường về nhà đấy."],
 "deliver":["Mẹ","Cảm ơn con. Ăn chút gì rồi học bài nhé."],
 "notebook":["Góc trang tập toán","Cậu phủi nhẹ. Chấm đen vẫn còn nguyên.\n\n— Mình đâu có vẽ cái này…\nHay là mang sang phòng nghiên cứu xem thử?"],
 "magnifier":["Dưới kính lúp","Một mái nhà và một đường gấp khúc…\nNét nhỏ quá. Thử dùng kính hiển vi xem sao."],
 "clue_a":["Ba hình vẽ","Bươm bướm, chiếc lá, bình tưới…\nGiống tập của em, sách thực vật và sổ của ba!\n\nChọn một nơi để tìm trước."],
 "clue_b":["Em","Anh định tô chung với em à?\n\n— Anh chỉ muốn nhìn một chỗ thôi.\nKhi nào tìm ra, anh kể em nghe."],
 "clue_c":["Trang lá khế","Mặt nước và một mái nhà nhỏ…\nGiống nhà chòi cạnh ao quá."],
 "clue_d":["Sổ tưới cây của ba","Hai cái rễ chữ V… Mình thấy ở đâu rồi nhỉ?\nCó bàn tay đặt giấy lên một phiến đá."],
 "dog":["Ngoài hiên","Bông, đi với tao nhé!\nThử tìm cái cây có hai rễ xòe ra như chữ V nào."],
 "retrieve":["Bên gốc khế","Cậu soi lại khe tối. Không có tiếng trả lời.\n\n— Chắc có người trêu mình thôi. Bông, về nào."],
 "dinner":["Bữa tối","Bông cuộn mình ngủ ngoài hiên. Cả nhà đã nghỉ.\nCậu vẫn nghĩ về khoảng trống ở góc tờ giấy."],
 "night":["Một lời hẹn?","Ba hình này lúc chiều đâu có ở đây.\nCó ai muốn mình quay lại sao?\n\nCậu nhớ ra chiếc đèn pin ở kệ hành lang."],
 "device":["Tấm thẻ cạnh vòng tay","Cậu đưa kính lúp lại gần. Ba hình nối tiếp nhau.\n\nĐeo vòng   →   Chạm nút   →   Đứng yên\n\n— Hay là… thử xem?"]
}
func _ready():
 memory_only="--chapter01-test" in OS.get_cmdline_user_args()
 big=true
 factor=Home.U
 super._ready()
 active=true
 add_child(marker)
 marker.font_size=36
 marker.pixel_size=.038
 marker.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 marker.modulate=Color("ffe19d")
 marker.outline_size=6
 marker.no_depth_test=false
 add_child(dropped)
 add_child(flashlight_node)
 flashlight_node.light_color=Color("fff2c6")
 flashlight_node.omni_range=120.
 flashlight_node.light_energy=.7
 flashlight_node.hide()
 build_story_ui()
 build_props()
 sync_target()
 sync_world()
 refresh(true)
 if story.completed:show_menu()
 elif story.index==0:show_lines("Một buổi sáng như mọi ngày","— Dậy ăn sáng đi con!\nBông đã cào cửa từ lúc nào. Cậu gấp chăn lại.\n\nWASD / mũi tên để đi, kéo để nhìn quanh.\nBấm E hoặc nút vàng khi đến gần đồ vật.\nChọn Dẫn đường nếu chưa biết lối.")
 print("CHAPTER01_READY ",story.index)

func restore():
 var cfg=ConfigFile.new()
 if not memory_only and FileAccess.file_exists(save_slot):
  save_loaded=cfg.load(save_slot)==OK and story.decode(cfg)
  save_blocked=not save_loaded
  valid=not save_blocked
 var here=cfg.get_value("chapter","position",Map.xyz(Vector2(3.05,-9.65)*Home.U)) if save_loaded else Map.xyz(Vector2(3.05,-9.65)*Home.U)
 lamp_on=bool(cfg.get_value("chapter","lamp_on",true)) if save_loaded else true
 big=not story.completed
 factor=Home.U if big else Home.TINY
 if not here is Vector3 or not here.is_finite():here=Map.xyz(Vector2(3.05,-9.65)*Home.U)
 var p=Map.relocate(Map.flat(here),big,false)
 if p==null:p=Vector2(3.05,-9.65)*Home.U
 hero.position=Map.grounded(p,big,false)
 if not Map.little(p):hero.position.y+=outing.floor_delta()
 yaw=float(cfg.get_value("chapter","yaw",0.)) if save_loaded else 0.
 pitch=clampf(float(cfg.get_value("chapter","pitch",.436)), -.96,1.2)
 hero.rotation.y=yaw
func save_game():
 if memory_only or anim!="" or finishing or not active or save_blocked:return
 var cfg=ConfigFile.new()
 story.encode(cfg)
 cfg.set_value("chapter","position",hero.position)
 cfg.set_value("chapter","yaw",yaw)
 cfg.set_value("chapter","pitch",pitch)
 cfg.set_value("chapter","lamp_on",lamp_on)
 var temp=save_slot+".tmp"
 valid=cfg.save(temp)==OK
 if valid:valid=DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(save_slot))==OK
 save_time=elapsed
func world_at(p):
 return Map.grounded(p*Home.U,true)
func part(parent, kind, size, position, color):
 var n=MeshInstance3D.new()
 if kind=="sphere":
  var m=SphereMesh.new()
  m.radial_segments=12
  m.rings=6
  n.mesh=m
  n.scale=size
 else:
  var m=BoxMesh.new()
  m.size=size
  n.mesh=m
 n.position=position
 var material=StandardMaterial3D.new()
 material.albedo_color=Color(color)
 n.material_override=material
 parent.add_child(n)
 return n
func prop(id,p,color,size,offset=Vector3.ZERO,kind="box"):
 var n=Node3D.new()
 add_child(n)
 n.position=world_at(p)+offset*Home.U
 part(n,kind,size*Home.U,Vector3.ZERO,color)
 props[id]=n
 return n
func build_props():
 # Original primitive props on existing furniture/ground; not production character art.
 prop("bag",Vector2(4.28,-10.15),"97684c",Vector3(.36,.40,.23),Vector3(0,.64,0))
 prop("water",Vector2(4.28,-11.25),"64a8bb",Vector3(.11,.21,.11),Vector3(0,.86,0))
 prop("biscuit",Vector2(4.03,-11.25),"ce985b",Vector3(.14,.055,.14),Vector3(0,.79,0))
 prop("toy_a",Vector2(5.18,-7.45),"da8156",Vector3(.23,.16,.19),Vector3(0,.08,0))
 prop("toy_b",Vector2(4.7,-7.48),"73b8ae",Vector3(.18,.22,.18),Vector3(0,.11,0))
 prop("basket",Vector2(-6.85,-4.55),"bc8a4d",Vector3(.4,.32,.32),Vector3(0,.18,0))
 prop("guava_a",Vector2(-11.28,-23.0),"a1ce53",Vector3(.12,.14,.12),Vector3(0,1.1,0),"sphere")
 prop("guava_b",Vector2(-10.9,-23.1),"aad363",Vector3(.12,.14,.12),Vector3(0,1.15,0),"sphere")
 prop("notebook",Vector2(3.46,-11.18),"f4dfac",Vector3(.38,.025,.26),Vector3(0,.79,0))
 prop("magnifier",Vector2(-1.86,-17.0),"be8c46",Vector3(.18,.04,.26),Vector3(0,.93,0))
 prop("day_map",Vector2(-.85,-20.55),"fff0bf",Vector3(.34,.025,.27),Vector3(0,.14,0))
 prop("stone",Vector2(-.85,-20.55),"9b9c8b",Vector3(.54,.18,.46),Vector3(0,.065,0))
 prop("flashlight",Vector2(-6.68,-13),"d9ac4d",Vector3(.08,.08,.23),Vector3(0,.08,0))
 prop("device",Vector2(-.85,-20.55),"6bc5b8",Vector3(.10,.045,.10),Vector3(0,.18,0))
 var bank={}
 for id in BANK.get_item_list():bank[BANK.get_item_name(id)]=BANK.get_item_mesh(id)
 for data in [["Mẹ",Vector2(-.97,-9.65),1.0],["Ba",Vector2(-7.55,-4.35),1.05],["Em",Vector2(5.30,-8.0),.65]]:
  var actor=preload("res://explorer.gd").new()
  add_child(actor)
  actor.assemble(bank)
  actor.position=world_at(data[1])
  actor.scale=Vector3.ONE*Home.U*data[2]
  actor.rotation.y=PI
  var name_tag=Label3D.new()
  name_tag.text=data[0]
  name_tag.font_size=42
  name_tag.pixel_size=.013
  name_tag.position=Vector3.UP*2.05
  name_tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
  actor.add_child(name_tag)
  family[data[0]]=actor
 add_child(dog_actor)
 dog_actor.position=world_at(Vector2(-6.5,-3.9))
 part(dog_actor,"sphere",Vector3(16,10,9),Vector3(0,8,0),"c39767")
 part(dog_actor,"sphere",Vector3(9,10,9),Vector3(0,12,-10),"ddb27b")
 for side in [-1,1]:
  part(dog_actor,"sphere",Vector3(3,6,3),Vector3(side*4,14,-10),"855a3c")
  for z in [-6,6]:part(dog_actor,"box",Vector3(2.5,7,2.5),Vector3(side*4,3.5,z),"bd895b")
 part(dog_actor,"box",Vector3(2,3,9),Vector3(0,11,10),"c39767")
 hero.parts[-1][4].add_child(wrist)
 part(wrist,"box",Vector3(.139,.064,.143),Vector3(0,-.19,0),"bd904b")
 part(wrist,"sphere",Vector3(.063,.062,.055),Vector3(-.066,-.19,0),"92f4d1")
 add_child(reveal)
 reveal.position=world_at(Vector2(-.65,-20.6))+Vector3.UP*6.
 part(reveal,"sphere",Vector3(1,1,1),Vector3.ZERO,"ffe2a0")
 var light=OmniLight3D.new()
 light.omni_range=10.
 light.light_color=Color("ffdf8b")
 reveal.add_child(light)
func sync_target():
 if story.completed:
  marker.hide()
  return
 var point=story.current()[4]*Home.U
 var nearest=Map.relocate(point,true,false)
 target=nearest if nearest!=null else point
 marker.position=Map.grounded(target,true)+Vector3.UP*78.
 marker.text="▼"
 marker.show()
func build_story_ui():
 hud.add_child(crumbs)
 crumbs.position=Vector2(42,175)
 crumbs.add_theme_font_size_override("font_size",21)
 crumbs.add_theme_color_override("font_color",Color("fff1cd"))
 crumbs.add_theme_stylebox_override("normal",box("173a39df",12))
 button(hud,follow,"Dẫn đường",walk_story)
 follow.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
 follow.position-=Vector2(518,126)
 follow.custom_minimum_size=Vector2(190,76)
 FieldUI.Art.bind_btn(follow,"trail","pin")
 hud.add_child(clue_picker)
 clue_picker.position=Vector2(42,229)
 for i in 3:
  var pick=Button.new()
  button(clue_picker,pick,["Tập vẽ","Sách lá","Sổ tưới"][i],pick_clue.bind(Story.CLUE_IDS[i]))
  pick.custom_minimum_size=Vector2(144,60)
  FieldUI.Art.bind_btn(pick,"trail")
  clue_choices.append(pick)
 hud.add_child(inner_curtain)
 inner_curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 inner_curtain.color=Color("041f29ad")
 inner_curtain.hide()
 var center=CenterContainer.new()
 inner_curtain.add_child(center)
 center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 center.add_child(inspect_panel)
 inspect_panel.add_theme_stylebox_override("panel",box("153c39fc",24))
 var column=VBoxContainer.new()
 inspect_panel.add_child(column)
 column.custom_minimum_size=Vector2(570,0)
 inspect_text.custom_minimum_size.x=550
 inspect_text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 text_line(column,inspect_text,24,"fff3d0")
 button(column,zoom_lens,"10×  →  40×",magnify)
 zoom_lens.custom_minimum_size.y=50
 column.add_child(focus_slider)
 focus_slider.min_value=0
 focus_slider.max_value=100
 focus_slider.step=1
 focus_slider.value_changed.connect(focus_changed)
 focus_slider.custom_minimum_size.y=42
 column.add_child(clue_sheet)
 clue_sheet.custom_minimum_size=Vector2(280,230)
 column.add_child(paper_grid)
 paper_grid.columns=2
 paper_grid.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
 for i in 4:
  var tile=Button.new()
  button(paper_grid,tile,"",rotate_tile.bind(i))
  tile.custom_minimum_size=Vector2(172,172)
  tile.tooltip_text="Xoay mảnh %s 90°"%["A","B","C","D"][i]
  var art=Paper.new()
  tile.add_child(art)
  art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  tile_art.append(art)
  tiles.append(tile)
 button(column,reset_puzzle,"Đặt lại 4 mảnh",reset_map)
 reset_puzzle.custom_minimum_size.y=42
 column.add_child(map_view)
 map_view.custom_minimum_size=Vector2(310,310)
 column.add_child(compare_row)
 for i in 2:
  var side=VBoxContainer.new()
  side.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  compare_row.add_child(side)
  var caption=Label.new()
  caption.text=["Bản sao ban ngày","Bản giấy vừa mở"][i]
  caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  caption.add_theme_font_size_override("font_size",20)
  side.add_child(caption)
  var paper=old_map if i==0 else new_map
  paper.custom_minimum_size=Vector2(265,265)
  side.add_child(paper)
 column.add_child(answers)
 for i in 3:
  var choice=Button.new()
  button(answers,choice,["Mái nhà","Trăng • đèn • mũi tên","Bờ ao"][i],choose_night.bind(i))
  choice.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  choice.add_theme_font_size_override("font_size",17)
  choice.custom_minimum_size.y=54
 button(column,help_puzzle,"Giúp nối các mảnh",solve_map)
 button(column,focus_help,"Giúp lấy nét",assist_focus)
 for assist in [focus_help,help_puzzle]:
  assist.custom_minimum_size.y=45
  assist.hide()
 button(column,confirm,"Sao chép",finish_inspect,true)
 var close=Button.new()
 button(column,close,"Quay lại",close_inspect)
 inspect_panel.hide()
 button(menu.get_parent(),journal,"Nhật ký và kỹ năng",show_journal)
 journal.hide()
 button(menu.get_parent(),light_button,"Tắt đèn pin",switch_light)
 light_button.hide()
 button(menu.get_parent(),map_btn,"Mở bản đồ giấy",open_map_from_bag)
 map_btn.hide()
 button(menu.get_parent(),consume_water,"Uống nước (+20)",consume.bind("water",20))
 button(menu.get_parent(),consume_biscuit,"Ăn bánh (+15)",consume.bind("biscuit",15))
 consume_water.hide()
 consume_biscuit.hide()
 button(menu.get_parent(),replay_btn,"Chơi lại Chapter 01",restart_chapter)
 replay_btn.hide()
 for b in [journal,light_button,consume_water,consume_biscuit,map_btn]:
  FieldUI.Art.bind_btn(b,"plain")
  b.custom_minimum_size.y=50
func show_lines(speaker,words):
 reset_input()
 paused=true
 dialog_open=true
 letter.text=speaker+"\n"+words
 menu.text="Bắt đầu" if story.index==0 else "Tiếp tục"
 menu.get_parent().get_node("Rescue").hide()
 modal.show()
 modal.reset_size()
 refresh(true)
func show_journal():
 if not bag_open:return
 var info="Đã sao chép %d/4 hình"%story.clues.size()
 if story.snapshot_day:info="Đã thử đặt bản đồ lên đá. Không có hồi âm."
 if story.night_mark_seen:info="Dấu trăng, đèn và mũi tên dẫn về gốc khế."
 var skills="Quan sát" if story.index<13 else "Quan sát → Soi kính"
 if story.index>=18:skills+=" → Đọc bản đồ"
 if story.completed:skills+=" → Thu nhỏ"
 var objective="Tìm nguồn sáng trong Chương 02" if story.completed else story.current()[2]
 letter.text="Nhật ký  ·  "+story.clock_text()+"\n"+info+"\n\n"+skills+"\nLeo rễ, lượn lá và bơi còn khóa.\n\n"+objective
 for b in [map_btn,light_button,consume_water,consume_biscuit,journal]:b.hide()
 modal.reset_size()
func switch_light():
 if not bag_open or not story.items.has("flashlight"):return
 lamp_on=not lamp_on
 flashlight_node.visible=lamp_on
 light_button.text="Tắt đèn pin" if lamp_on else "Bật đèn pin"
 save_game()
func pick_clue(id):
 if paused or not story.select_clue(id):return
 reset_input()
 sync_target()
 refresh(true)
 save_game()
func magnify():
 microscope_40=not microscope_40
 zoom_lens.text="40×  ·  Thu về 10×" if microscope_40 else "10×  ·  Phóng lên 40×"
 focus_changed(focus_slider.value)
func assist_focus():
 if inspect_mode=="clue_a" and not microscope_40:magnify()
 focus_slider.value=55
func solve_map():
 if inspect_mode!="map":return
 rotations=[0,0,0,0]
 update_tiles()
func walk_story():
 if paused or story.completed or anim!="" or wait_at_root>0.:return
 if walking:
  reset_input()
  return
 route=Map.route(where(),target,true,false)
 walking=not route.is_empty()
 if not walking:say("Chưa tìm được lối đi; thử đi theo cửa.")
func guide():
 if not active or paused or anim!="" or story.completed:return
 if walking:
  reset_input()
  return
 if where().distance_to(target)>Home.U*1.05:
  say("Đến gần vật cần tương tác.")
  return
 var id=story.current()[0]
 if id=="shrink":
  resize_here()
 elif id in ["clue_a","clue_b","clue_c","clue_d","map","night"]:
  open_inspect(id)
 elif id=="day_root":
  if wait_at_root<=0.:
   wait_at_root=3.
   props.day_map.show()
   say("Đặt giấy lên đá. Lùi lại và đợi…")
 elif id!="retrieve" or wait_at_root<=0.:
  progress(id)
func progress(id):
 var response=story.current()[3]
 if story.complete(id):
  say(response)
  story_note=response
  story_note_time=4.
  sync_target()
  sync_world()
  save_game()
  if LINES.has(id):show_lines(LINES[id][0],LINES[id][1])
  print("CHAPTER01_STEP ",id," ",story.index)
func set_inspect_layout(id):
 reading_time=0.
 help_puzzle.hide()
 focus_help.hide()
 microscope_40=false
 zoom_lens.visible=id=="clue_a"
 zoom_lens.text="10×  ·  Phóng lên 40×"
 focus_slider.visible=id.begins_with("clue_")
 clue_sheet.visible=focus_slider.visible
 paper_grid.visible=id=="map"
 reset_puzzle.visible=id=="map"
 map_view.visible=id=="map_view"
 compare_row.visible=id=="night"
 answers.visible=id=="night"
 confirm.visible=id!="map_view"
 if id=="night":
  confirm.text="Ghi nhận lời hẹn"
  confirm.disabled=true
  night_answer=-1
  old_map.setup(-1,0,1.,false)
  new_map.setup(-1,0,1.,true)
  new_map.picked=false
  inspect_text.text="So sánh hai bản giấy. Hình nào vừa xuất hiện?"
 elif id=="map_view":
  map_view.setup(-1,0,1.,story.index>=23)
  inspect_text.text="Bản đồ giấy · Nhà, hiên, ao, nhà chòi, gốc khế"
func open_inspect(id):
 reset_input()
 paused=true
 inspect_mode=id
 set_inspect_layout(id)
 if id=="map":
  reset_map()
 elif id.begins_with("clue_"):
  focus_slider.value=0
  focus_changed(0)
 inner_curtain.show()
 refresh(true)
 inspect_panel.show()
 inspect_panel.reset_size()
func focus_changed(v):
 if not inspect_mode.begins_with("clue_"):return
 var small=inspect_mode=="clue_a" and not microscope_40
 var sharp=v>=45 and v<=65 and not small
 var source={"clue_a":"Kính hiển vi · trang tập toán · 40×","clue_b":"Kính lúp · mép tranh bướm","clue_c":"Kính lúp · trang lá khế","clue_d":"Kính lúp · bìa sổ chăm cây"}
 var clue_id=["clue_a","clue_b","clue_c","clue_d"].find(inspect_mode)
 clue_sheet.setup(clue_id,0,1. if sharp else clampf(1.-absf(v-55.)/48.,.02,.18 if small else .48),false,true)
 inspect_text.text=source.get(inspect_mode,"")+"
"+("Nét mực đã rõ. Sao lại hình vào sổ." if sharp else "Các nét mực vẫn mờ. Chỉnh nét chậm rãi.")
 if small:inspect_text.text="Kính hiển vi · 10×\nPhóng lên 40× rồi kéo thanh chỉnh nét."
 confirm.text="Sao chép hình"
 confirm.disabled=not sharp
func reset_map():
 rotations=[1,3,2,1]
 update_tiles()
func rotate_tile(i):
 rotations[i]=(rotations[i]+1)%4
 update_tiles()
func update_tiles():
 for i in 4:
  tile_art[i].setup(i,rotations[i])
 inspect_text.text="Ghép bốn bản sao. Xoay từng mảnh để nối các lối đi."
 confirm.text="Ghép bản đồ"
 confirm.disabled=rotations!=[0,0,0,0]
func choose_night(i):
 if inspect_mode!="night":return
 night_answer=i
 new_map.picked=i==1
 new_map.queue_redraw()
 confirm.disabled=i!=1
 inspect_text.text="Khoan… hình mặt trăng, đèn và mũi tên! Chúng không có trong bản sao." if i==1 else "Hình đó đã có từ ban ngày. Nhìn kỹ khoảng trống cạnh gốc khế."
func open_map_from_bag():
 if not bag_open or not story.items.has("map_paper"):return
 map_open_from_bag=true
 modal.hide()
 open_inspect("map_view")
func finish_inspect():
 if confirm.disabled or inspect_mode in ["","map_view"]:return
 var id=inspect_mode
 close_inspect()
 progress(id)
 if id=="map":
  open_inspect("map_view")
func close_inspect():
 inspect_mode=""
 inner_curtain.hide()
 inspect_panel.hide()
 paused=false
 if map_open_from_bag:
  map_open_from_bag=false
  bag()
func resize_here():
 if not active or paused or anim!="" or story.completed:return
 if story.current()[0]!="shrink" or where().distance_to(target)>Home.U*1.05:
  say("Chưa có thiết bị đổi kích thước.")
  return
 if not Map.allows(where(),false,false):
  say("Lùi ra khoảng trống.")
  return
 # Reuse P04's same-scene exponential transition; save BEFORE starting.
 sync_dropped()
 start("shrink")
func transition(dt):
 var was=anim
 finishing=was=="shrink"
 super.transition(dt)
 finishing=false
 if was=="shrink" and anim=="" and not big:
  progress("shrink")
  ending_delay=3.5
func sync_dropped():
 if dropped.get_child_count()>0:return
 var at=Map.xyz(where())
 dropped.position=at+Vector3(12,0,0)
 for data in [[Vector3(0,7,0),Vector3(13,14,6),"8c6245"],[Vector3(10,2,0),Vector3(8,4,4),"e3a44e"],[Vector3(0,1,8),Vector3(10,1,7),"fff4cf"],[Vector3(-7,1,5),Vector3(5,1,7),"be8c46"]]:
  var obj=MeshInstance3D.new()
  var mesh=BoxMesh.new()
  mesh.size=data[1]
  obj.mesh=mesh
  var mat=StandardMaterial3D.new()
  mat.albedo_color=Color(data[2])
  obj.material_override=mat
  dropped.add_child(obj)
  obj.position=data[0]
func sync_world():
 outing.light.evening=story.index>=22
 if not props.is_empty():
  var picked={"bag":1,"water":3,"biscuit":3,"toy_a":5,"toy_b":6,"basket":8,"guava_a":9,"guava_b":10,"notebook":12,"magnifier":13,"flashlight":24}
  for id in picked:props[id].visible=story.index<picked[id]
  props.day_map.visible=story.index==20 or wait_at_root>0.
  props.device.visible=story.index==24
  for id in family:family[id].visible=story.index<22
  if story.index>=21:dog_actor.position=world_at(Vector2(-6.5,-3.9))
  reveal.visible=story.completed

 if story.completed:sync_dropped()
 wrist.visible=story.items.has("wrist_device")
 flashlight_node.visible=lamp_on and (story.items.has("flashlight") or story.completed)
func _process(dt):
 if paused and inspect_mode!="":
  reading_time+=dt
  help_puzzle.visible=inspect_mode=="map" and reading_time>=60. and confirm.disabled
  reset_puzzle.visible=inspect_mode=="map" and not help_puzzle.visible
  focus_help.visible=inspect_mode.begins_with("clue_") and reading_time>=20. and confirm.disabled
 super._process(dt)
func advance(dt,motion):
 if story.completed:
  if ending_delay>0.:
   ending_delay=maxf(0.,ending_delay-dt)
   if ending_delay==0.:show_menu()
  return
 if big and (running or Input.is_key_pressed(KEY_SHIFT)) and (walking or motion.length()>.1):
  energy_fraction+=dt*.5
  if energy_fraction>=1.:
   story.energy=maxi(0,story.energy-1)
   energy_fraction-=1.
   if story.energy<15:running=false
 super.advance(dt,motion)
 if story.index>=19 and story.index<21:
  var dog_flat=Map.flat(dog_actor.position)
  var goal=where()
  if dog_flat.distance_to(goal)>38.:
   var next=dog_flat.move_toward(goal,65.*dt)
   if Home.swept(dog_flat/Home.U,next/Home.U,true) and Map.allows(next,true,false):
    dog_actor.rotation.y=atan2(dog_flat.x-next.x,dog_flat.y-next.y)
    dog_actor.position=Map.grounded(next,true)

 if wait_at_root>0.:
  if where().distance_to(target)>Home.U*1.05:
   wait_at_root=0.
   props.day_map.hide()
  else:
   wait_at_root=maxf(0.,wait_at_root-dt)
   if wait_at_root==0.:progress("day_root")
 story_note_time=maxf(0.,story_note_time-dt)
func refresh(snap,dt=0.):
 super.refresh(snap,dt)
 if not active:return
 for b in [home_button,map_button,size_button,tide_btn,outing.mount_button,outing.quest_button,outing.light.festival_btn,outing.light.run_btn,outing.light.replay_btn,outing.light.time_btn]:
  b.hide()
 var near_goal=where().distance_to(target)<=Home.U*1.05
 var free=not paused and anim=="" and not story.completed and wait_at_root<=0.
 follow.visible=free and (walking or not near_goal)
 clue_picker.visible=free and story.index>=14 and story.index<=16
 if clue_picker.visible:
  for k in 3:
   clue_choices[k].visible=Story.CLUE_IDS[k] not in story.clues
   clue_choices[k].disabled=story.current()[0]==Story.CLUE_IDS[k]
 marker.visible=free and not near_goal
 rest.visible=not paused and anim==""
 cam_btn.visible=not paused and anim==""
 pace_button.visible=free
 backpack.visible=not paused and anim==""
 backpack.disabled=anim!=""

 backpack.text="Túi đồ"
 status.text="CHƯƠNG 01   ·   "+story.clock_text()
 if story.completed:
  title.text="Bí ẩn dưới gốc cây"
  hint.text="Chapter 02 đang chờ."
  action.hide()
 else:
  title.text=story.current()[2]
  hint.text="E / Space · tương tác" if near_goal else "Đi tới dấu vàng hoặc chọn Dẫn đường"
  action.text="Dừng" if walking else story.current()[2]
  action.visible=free and near_goal and not walking
  action.disabled=not free or not near_goal
  if wait_at_root>0.:hint.text="Bông đang đánh hơi…  %d"%ceili(wait_at_root)
  if anim=="shrink":hint.text="Cỏ đang cao lên…"
  follow.text="Dừng" if walking else "Dẫn đường"
  if story_note_time>0. and not walking and anim=="" and wait_at_root==0.:hint.text=story_note
 crumbs.visible=not paused and anim=="" and not story.completed
 crumbs.text="Năng lượng %d  ·  Manh mối %d/4"%[story.energy,story.clues.size()]
 if not valid:crumbs.text+="  ·  Chưa lưu được"
 flashlight_node.position=dropped.position+Vector3(10,4,0) if story.completed else hero.position+Vector3.UP*48.
func show_menu():
 if not active or paused:return
 journal.hide()
 light_button.hide()
 map_btn.hide()
 consume_water.hide()
 consume_biscuit.hide()
 reset_input()
 paused=true
 letter.text="CHAPTER 01 — Bí ẩn dưới gốc cây\n\nƠ… đèn pin của mình sao lớn thế?\nAi đã để lại những dấu hiệu ấy?\n\nChương 02 — Thế giới bên dưới chân mình" if story.completed else "CHAPTER 01\n\nWASD / mũi tên: đi · kéo: nhìn\nE / Space: tương tác gần · B: túi đồ\nDẫn đường: đi bộ tới vật"
 menu.text="Xem lại cảnh cuối" if story.completed else "Tiếp tục"
 replay_btn.visible=story.completed
 menu.get_parent().get_node("Rescue").hide()
 modal.show()
 refresh(true)
func resume():
 dialog_open=false
 journal.hide()
 light_button.hide()
 map_btn.hide()
 consume_water.hide()
 consume_biscuit.hide()
 replay_btn.hide()
 paused=false
 modal.hide()
 bag_open=false
 refresh(true)
func restart_chapter():
 if not story.completed:return
 story=Story.new()
 lamp_on=true
 ending_delay=0.
 running=false
 energy_fraction=0.
 reset_input()
 wait_at_root=0.
 story_note_time=0.
 for child in dropped.get_children():child.free()
 big=true
 factor=Home.U
 hero.position=world_at(Vector2(3.05,-9.65))
 yaw=0.
 pitch=.436
 hero.rotation.y=yaw
 sync_target()
 sync_world()
 resume()
 save_game()
func bag():
 if not active or paused or anim!="":return
 reset_input()
 paused=true
 bag_open=true
 replay_btn.hide()
 var list=[]
 var names={"backpack":"Ba lô","water":"Nước","biscuit":"Bánh","basket":"Giỏ","guava":"Ổi","notebook":"Tập toán","magnifier":"Kính lúp","map_paper":"Bản đồ","flashlight":"Đèn pin","wrist_device":"Vòng tay","instruction_card":"Thẻ hướng dẫn"}
 for id in story.items:list.append("%s × %s"%[names.get(id,id),story.items[id]])
 letter.text="TÚI ĐỒ\n\n"+("   ·   ".join(list.slice(0,3))+"\n"+"   ·   ".join(list.slice(3,6))+"\n"+"   ·   ".join(list.slice(6)) if not list.is_empty() else "Chưa có vật phẩm")+"\n\nManh mối: %d/4"%story.clues.size()
 journal.show()
 light_button.visible=story.items.has("flashlight")
 light_button.text="Tắt đèn pin" if lamp_on else "Bật đèn pin"
 map_btn.visible=story.items.has("map_paper")
 consume_water.visible=story.items.get("water",0)>0
 consume_biscuit.visible=story.items.get("biscuit",0)>0
 menu.text="Đóng"
 menu.get_parent().get_node("Rescue").hide()
 modal.show()
 refresh(true)
func consume(id,amount):
 if not bag_open or story.items.get(id,0)<1:return
 story.items[id]-=1
 if story.items[id]==0:story.items.erase(id)
 story.energy=mini(100,story.energy+amount)
 save_game()
 paused=false
 bag()
func _unhandled_input(ev):
 if ev is InputEventKey and ev.pressed and not ev.echo:
  if inspect_mode!="":
   if ev.keycode==KEY_ESCAPE:close_inspect()
   return
  if paused:
   if ev.keycode in [KEY_E,KEY_ENTER,KEY_SPACE,KEY_ESCAPE,KEY_B]:resume()
   return
  if ev.keycode==KEY_G:
   walk_story()
   return
  if ev.keycode==KEY_E:
   guide()
   return
  if ev.keycode in [KEY_Y,KEY_N,KEY_L,KEY_T,KEY_Q,KEY_X,KEY_H,KEY_M,KEY_1,KEY_2,KEY_3]:return
 super._unhandled_input(ev)
func _notification(what):
 if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_CLOSE_REQUEST]:
  if active:save_game()
