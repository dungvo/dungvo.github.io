extends Control
const Ink=preload("res://ink.gd")
const Map=preload("res://basin.gd")
const ORDER=[7,8,9,13,11,10,0,1,2,3,5,6,4,12,14,15,16]
const Plan=preload("res://estate.gd")
var estate=false
var pressed_pin=-1
var caption=Label.new()
var player
var list=[]
var msg=Label.new()
var frame=Control.new()
var paper=Control.new()
var fruit=[]

func build(c):
 player=c
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var dim=ColorRect.new()
 add_child(dim)
 dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 dim.color=Color("03191fb0")
 var panel=PanelContainer.new()
 add_child(panel)
 panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
 panel.grow_horizontal=Control.GROW_DIRECTION_BOTH
 panel.grow_vertical=Control.GROW_DIRECTION_BOTH
 panel.add_theme_stylebox_override("panel",Ink.panel("f9eecf","c99b57",30,21))
 panel.add_child(frame)
 frame.custom_minimum_size=Vector2(1112,628)
 frame.draw.connect(draw_cover)
 c.text_line(frame,msg,25,"15473c")
 msg.add_theme_font_override("font",Ink.font(true))
 msg.position=Vector2(58,1)
 frame.add_child(paper)
 paper.position=Vector2(12,50)
 paper.size=Vector2(511,503)
 paper.draw.connect(draw_map)
 paper.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
 paper.gui_input.connect(touch_pin)
 for i in ORDER.size():
  var button=Button.new()
  c.button(frame,button,"",choose.bind(ORDER[i]))
  button.position=Vector2(554+(i%2)*278,47+floori(i/2.)*57)
  button.custom_minimum_size=Vector2(270,56)
  button.add_theme_font_size_override("font_size",21)
  Ink.bind_btn(button,"list","",i)
  button.reset_size()
  list.append(button)
 for i in 4:
  var ticket=Button.new()
  c.button(frame,ticket,"",to_fruit.bind(i),true)
  ticket.position=Vector2(12+204*i,562)
  ticket.custom_minimum_size=Vector2(201,64)
  ticket.add_theme_font_size_override("font_size",22)
  Ink.bind_btn(ticket,"ticket","",i)
  ticket.reset_size()
  fruit.append(ticket)
 var back=Button.new()
 c.button(frame,back,"Đóng",c.toggle_map,true)
 back.position=Vector2(853,526)
 back.custom_minimum_size=Vector2(220,79)
 Ink.bind_btn(back,"primary","close")

 c.text_line(frame,caption,20,"265c4d")
 caption.position=Vector2(558,584)
 caption.text=""
 hide()

func to_fruit(i):
 player.toggle_map()
 player.set_pin(34+i)

func choose(id):
 player.toggle_map()
 player.set_pin(17+ORDER.find(id) if estate else id)

func display(home=false):
 estate=home
 pressed_pin=-1
 show()
 frame.queue_redraw()
 for i in list.size():
  list[i].set_meta("here",Map.tag(17+i if home else ORDER[i])==Map.zone(player.where()))
  list[i].queue_redraw()
 for i in fruit.size():
  fruit[i].visible=home
  var done=player.journey.earned(9) if i==3 else (player.outing.guard.won if i==2 else player.outing.light.won(i+6))
  fruit[i].text=str(i+18)+"   "+Plan.ROOMS[i+17]+("   •" if done else "")
 if home:
  msg.text="Nhà tôi   •   40 × 50 m"
  caption.position=Vector2(584,586)
  caption.text=""
  for i in list.size():
   list[i].text=str(i+1)+"   "+Plan.ROOMS[i]+("  •" if i in range(1,8) and player.things.has(Plan.FLAGS[i-1]) else "")
  paper.queue_redraw()
  print("HOME_PLAN")
  return
 caption.position=Vector2(558,584)
 caption.text=""
 var flags=player.seeds
 msg.text="Vườn sau mưa"
 msg.text+="  •  "+("Sen" if player.opened else ("Ngọc" if player.gem else "Tìm ngọc"))
 msg.text+="  •  Hạt %d/3"%((flags&1)+((flags>>1)&1)+((flags>>2)&1))
 for i in list.size():
  var k=ORDER[i]
  list[i].text=str(i+1)+"   "+Map.NAMES[k]
  if (k>=14 and player.tasks[k-14]==3) or (k==8 and player.gem) or (k in [9,10] and player.opened) or (k<7 and player.journey.earned(k)):list[i].text+="  •"
 paper.queue_redraw()

func draw_cover():
 Ink.glyph(frame,"home" if estate else "map",Vector2(27,17),38,"185444","bd6b34")
 Ink.label(frame,"Chạm số trên sơ đồ hoặc chọn tên",561,15,520,24,"205548",true)
 Ink.tile(frame,Rect2(535,0,5,547),"cba566",2)
 for i in 6:
  var y=45+i*90
  for x in [522,552]:
   Ink.circ(frame,x,y,7,"91603f")
  Ink.tile(frame,Rect2(517,y-5,40,10),"f4c36e",5,"a26739",2)
 if not estate:
  Ink.glyph(frame,"pin",Vector2(33,591),37,"fff4dd","d95534")
  Ink.label(frame,"Bạn ở mũi tên đỏ    •    Dấu tích là nơi đã xong",61,592,657,23,"255747")

func anchor(i):
 if not estate:return mark(Map.PINS[ORDER[i]])
 var v=pos(Plan.SPOTS[i])
 # Separate the bathroom, drain and study symbols in the floor plan.
 var correction={4:Vector2(-14,2),5:Vector2(3,-13),6:Vector2(-5,-10),11:Vector2(0,6),16:Vector2(7,7),18:Vector2(2,6)}
 return v+correction.get(i,Vector2.ZERO)

func touch_pin(e):
 if not visible:return
 if not (e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT)):return
 var at=-1
 var gap=34.
 for i in (Plan.SPOTS.size() if estate else ORDER.size()):
  var dist=anchor(i).distance_to(e.position)
  if dist<gap:
   at=i
   gap=dist
 paper.accept_event()
 if e.pressed:
  pressed_pin=at
  return
 var valid=at>=0 and pressed_pin==at
 pressed_pin=-1
 if valid:call_deferred("follow_pin",at,estate)

func follow_pin(at,home):
 # Consume both the mouse and touch release before re-enabling the joystick.
 if not visible or home!=estate:return
 print("FIELD_PIN ",estate," ",at+1)
 if at>=17:to_fruit(at-17)
 else:choose(ORDER[at])

func badge(i):
 var pt=anchor(i)
 var special=i>=(17 if estate else 14)
 var size=16. if estate else 19.
 Ink.circ(paper,pt.x,pt.y+3,size+2,"142d367b")
 Ink.circ(paper,pt.x,pt.y,size,"ffc057" if special else ("16665d" if (estate and i>=12) or (not estate and i<6) else "fff2cb"))
 Ink.ring(paper,pt.x,pt.y,size,"633d23" if special else "174e41",2.)
 var light=not special and ((estate and i>=12) or (not estate and i<6))
 Ink.label(paper,str(i+1),pt.x-size,pt.y,size*2,20,"fffbe6" if light else "143e35",true,true)

func cursor(a):
 if a.x<0 or a.y<0 or a.x>510 or a.y>503:return
 var v=Vector2(-sin(player.yaw),-cos(player.yaw))
 var spot=a
 for i in (Plan.SPOTS.size() if estate else ORDER.size()):
  if spot.distance_to(anchor(i))<22:
   spot=anchor(i)+Vector2(-24 if a.x>244 else 24,17 if a.y<400 else -17)
   break
 Ink.circ(paper,spot.x,spot.y,14,"fff6dc")
 Ink.ring(paper,spot.x,spot.y,14,"ab4527",2.)
 paper.draw_colored_polygon(PackedVector2Array([spot+v*13.,spot-v*9.+v.orthogonal()*9.,spot-v*5.,spot-v*9.-v.orthogonal()*9.]),Color("e74930"))

func mark(p):
 return (p-Vector2(Map.WEST,Map.NORTH))*1.52+Vector2(12,7)

func draw_map():
 if estate:
  draw_home()
  return
 var font=ThemeDB.fallback_font
 Ink.tile(paper,Rect2(0,0,507,505),"70a775",20,"296053",3)
 paper.draw_rect(Rect2(mark(Vector2(Map.WEST,-43)),Vector2(300,61)),Color("288e9d"))
 paper.draw_rect(Rect2(mark(Map.WALL.position),Map.WALL.size*1.52),Color("945c43"))
 for shape in [Map.PIPE,Map.CROSS,Map.PORT]:
  paper.draw_rect(Rect2(mark(shape.position),shape.size*1.52),Color("103c49"))
 for id in [0,1,2,3,5,6,7,10,12,13]:
  var pos=mark(Map.PINS[id])
  paper.draw_circle(pos,28,Color("407e5777"))
  for j in 5:paper.draw_circle(pos+Vector2.from_angle(j*1.256)*22,5,Color("66a76c"))
 if player.opened:paper.draw_line(mark(Vector2(Map.LOTUS,0)),mark(Vector2(Map.LOTUS,-47)),Color("c3e758"),9.)
 if player.built:paper.draw_line(mark(Vector2.ZERO),mark(Map.FERRY),Color("ffbf53"),3.)
 for i in Map.LOOT.size():
  paper.draw_circle(mark(Map.LOOT[i]),31,Color(["76589d","9a7931","42689b"][i]))
 for i in ORDER.size():badge(i)
 cursor(mark(Map.flat(player.hero.position)))

func pos(v):
 return (v-Plan.LAND.position)*10.+Vector2(53.,0.)

func draw_home():
 Plan.prepare()
 var font=ThemeDB.fallback_font
 Ink.tile(paper,Rect2(0,0,507,502),"cfe0a0",19,"567854",2)
 paper.draw_rect(Rect2(53,0,400,500),Color("80b579"))
 for j in 24:
  var d=Vector2(69+(j*77)%360,32+(j*47)%449)
  Ink.glyph(paper,"leaf",d,19,"6eab56","97c572")
 Ink.label(paper,"B",4,26,44,22,"285848",true,true)
 Ink.poly(paper,[26,42,37,74,26,65,15,74],"d6543a")
 paper.draw_rect(Rect2(53,0,400,500),Color("dbb877"),false,5)
 for tr in Plan.trees:
  var center=pos(Vector2(tr[0],tr[1]))
  paper.draw_circle(center,14.,Color("295d47"))
  paper.draw_circle(center-Vector2(2,2),10.,Color("9bc455" if tr[2]==1 else "689e43"))
  Ink.circ(paper,center.x-4,center.y-6,6,"97c967")
  if tr[2]==1:paper.draw_circle(center,3.,Color("ffaf42"))
 paper.draw_rect(Rect2(pos(Vector2(-9.,-21)),Vector2(40,420)),Color("c79764"))
 paper.draw_rect(Rect2(pos(Plan.HOUSE.position),Plan.HOUSE.size*10),Color("faf0d6"))
 paper.draw_rect(Rect2(pos(Plan.NURSERY.position),Plan.NURSERY.size*10),Color("fce2bd"))
 paper.draw_circle(pos(Plan.LAKE),34.,Color("49c7c5"))
 for j in 9:paper.draw_line(pos(Plan.brook(j)),pos(Plan.brook(j+1)),Color("49c7c5"),12.)
 for r in Plan.walls:paper.draw_rect(Rect2(pos(r.position),r.size*10),Color("744431"))
 paper.draw_rect(Rect2(pos(Plan.SHADE.position),Plan.SHADE.size*10),Color("255461"))
 paper.draw_rect(Rect2(pos(Vector2(-4.45,-5.1)),Vector2(89,91)),Color("306648"))
 paper.draw_rect(Rect2(pos(Vector2(-4.45,-1.2)),Vector2(89,14)),Color("86dfec"))
 for i in Plan.SPOTS.size():badge(i)
 cursor(pos(player.where()/Plan.U))
