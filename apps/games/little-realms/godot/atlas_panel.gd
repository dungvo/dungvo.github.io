extends Control
const Map=preload("res://basin.gd")
const ORDER=[7,8,9,13,11,10,0,1,2,3,5,6,4,12,14,15,16]
var player
var list=[]
var msg=Label.new()
var frame=Control.new()
var paper=Control.new()

func build(c):
 player=c
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var panel=PanelContainer.new()
 add_child(panel)
 panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
 panel.grow_horizontal=Control.GROW_DIRECTION_BOTH
 panel.grow_vertical=Control.GROW_DIRECTION_BOTH
 panel.add_theme_stylebox_override("panel",c.box("102d2cfd",21))
 panel.add_child(frame)
 frame.custom_minimum_size=Vector2(1112,628)
 c.text_line(frame,msg,24,"ffdf8e")
 msg.position=Vector2(12,0)
 frame.add_child(paper)
 paper.position=Vector2(12,50)
 paper.size=Vector2(511,503)
 paper.draw.connect(draw_map)
 for i in ORDER.size():
  var button=Button.new()
  c.button(frame,button,"",choose.bind(ORDER[i]))
  button.position=Vector2(554+(i%2)*278,44+floori(i/2.)*58)
  button.custom_minimum_size=Vector2(270,56)
  button.add_theme_font_size_override("font_size",21)
  list.append(button)
 var back=Button.new()
 c.button(frame,back,"Đóng",c.toggle_map,true)
 back.position=Vector2(878,505)
 var caption=Label.new()
 c.text_line(frame,caption,20,"bee8d3")
 caption.position=Vector2(557,588)
 caption.text="Chọn nơi để đi bộ  •  15–17 là các xứ tí hon"
 hide()

func choose(id):
 player.toggle_map()
 player.set_pin(id)

func display():
 show()
 var flags=player.seeds
 msg.text="VƯỜN SAU MƯA    •    "+Map.zone(Map.flat(player.hero.position))+"    /    "+("Người" if player.big else "Tí hon")
 msg.text+="    •    "+("Sen đã nở" if player.opened else ("Đã có ngọc" if player.gem else "Tìm ngọc dưới cống"))
 msg.text+="    •    Hạt %d/3"%((flags&1)+((flags>>1)&1)+((flags>>2)&1))
 for i in list.size():
  var k=ORDER[i]
  list[i].text=str(i+1)+"   "+Map.NAMES[k]
  if (k>=14 and player.tasks[k-14]==3) or (k==8 and player.gem) or (k in [9,10] and player.opened) or (k<7 and player.journey.earned(k)):list[i].text+="  •"
 paper.queue_redraw()

func mark(p):
 return (p-Vector2(Map.WEST,Map.NORTH))*1.52+Vector2(12,7)

func draw_map():
 var font=ThemeDB.fallback_font
 paper.draw_style_box(player.box("326b50",0),Rect2(0,0,507,505))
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
 for i in ORDER.size():
  var pos=mark(Map.PINS[ORDER[i]])
  paper.draw_circle(pos,17,Color("ffc254" if i>=14 else ("f2dc9c" if i>=6 else "8fe2d4")))
  paper.draw_string(font,pos+Vector2(-16,7),str(i+1),HORIZONTAL_ALIGNMENT_CENTER,32,20,Color("153632"))
 var start=mark(Map.flat(player.hero.position))
 var d=Vector2(-sin(player.yaw),-cos(player.yaw))
 paper.draw_circle(start,11,Color("712e22"))
 paper.draw_colored_polygon(PackedVector2Array([start+d*18.,start-d*8.+d.orthogonal()*9.,start-d*8.-d.orthogonal()*9.]),Color("ff6a41"))
 paper.draw_string(font,Vector2(8,533),"Mũi tên cam là bạn   •   Dấu tròn là nơi đã xong",HORIZONTAL_ALIGNMENT_LEFT,500,20,Color("d7ebc8"))
