extends Control
const Trails=preload("res://trails.gd")
const GOLD=Color("ffda87")
const MINT=Color("8ce2bc")
const INK=Color("102d31")
var game
var chosen=0
var label=Label.new()
var title=Label.new()
var hint=Label.new()
var fast
var go
var buttons=[]
var card=Control.new()

func setup(g):
 game=g
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var veil=ColorRect.new()
 veil.color=Color("061619cf")
 add_child(veil)
 veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 add_child(card)
 card.set_anchors_preset(Control.PRESET_CENTER)
 card.offset_left=-556
 card.offset_top=-315
 card.offset_right=556
 card.offset_bottom=315
 card.draw.connect(paint)
 for data in [[title,Vector2(39,23),30,GOLD],[label,Vector2(574,362),26,GOLD],[hint,Vector2(574,405),19,Color("def2e4")]]:
  card.add_child(data[0])
  data[0].position=data[1]
  data[0].add_theme_font_size_override("font_size",data[2])
  data[0].add_theme_color_override("font_color",data[3])
 hint.size=Vector2(496,82)
 hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 for i in 10:
  var btn=game.button(card,"",choose.bind(i))
  btn.position=Vector2(573+(i%2)*251,22+floori(i/2.)*66)
  btn.add_theme_font_size_override("font_size",18)
  btn.custom_minimum_size=Vector2(244,58)
  buttons.append(btn)
 go=game.button(card,"Đi bộ",walk)
 go.position=Vector2(574,488)
 fast=game.button(card,"Đi nhanh",warp)
 fast.position=Vector2(708,488)
 var home=game.button(card,"Về đồi",game.return_hill)
 home.position=Vector2(873,488)
 var close=game.button(card,"Đóng",game.toggle_map)
 close.position=Vector2(987,488)
 var rest=game.button(card,"Nghỉ tới tối",game.rest.bind(20))
 rest.position=Vector2(574,557)
 var dawn=game.button(card,"Nghỉ tới sáng",game.rest.bind(7))
 dawn.position=Vector2(770,557)
 card.gui_input.connect(on_map_touch)
 hide()

func coord(p):
 return Vector2(282,297)+p*1.33

func on_map_touch(e):
 if (e is InputEventMouseButton or e is InputEventScreenTouch) and e.pressed:
  for i in 10:
   if e.position.distance_to(coord(Trails.PLACES[i]))<30:
    choose(i)
    return

func choose(i):
 chosen=i
 title.text="ĐẠI ĐỒNG CỎ    /    %d trên 10" % game.count_found()
 for j in 10:
  var prefix="✓" if game.found(j) else str(j+1)
  buttons[j].text=prefix+"  "+Trails.NAMES[j]
  buttons[j].modulate=Color.WHITE if j==i else Color("b2c8be")
 label.text=Trails.NAMES[i]+"   ·   "+str(maxi(1,roundi(Trails.flat(game.hero.position).distance_to(Trails.PLACES[i])*1.7)))+" cm"
 hint.text=Trails.NOTES[i]+("" if game.found(i) else "  Lần đầu hãy đi bộ để mở đi nhanh.")
 fast.disabled=not game.found(i)
 card.queue_redraw()

func walk():
 game.navigate(chosen)

func warp():
 if game.found(chosen):game.teleport(Trails.PLACES[chosen])

func paint():
 var box=StyleBoxFlat.new()
 box.bg_color=INK
 box.set_corner_radius_all(28)
 card.draw_style_box(box,Rect2(0,0,1112,630))
 var font=ThemeDB.fallback_font
 for r in [61,125,190,247]:
  card.draw_arc(coord(Vector2.ZERO),r,0,TAU,90,Color("28504a"),1.5,true)
 var points=Trails.PLACES
 for i in 9:
  card.draw_line(coord(points[i]),coord(points[(i+1)%9]),Color("699583"),4,true)
  if i%2==0:card.draw_line(coord(points[i]),coord(points[9]),Color("699583"),3,true)
 card.draw_line(coord(points[0]),coord(Trails.HILL),Color("699583"),3,true)
 card.draw_string(font,coord(Trails.HILL)+Vector2(17,6),"Đồi ngắm cảnh",0,-1,17,MINT)
 var here=Trails.flat(game.hero.position)
 var pin=coord(here.clamp(Vector2(-183,-159),Vector2(183,210)))
 card.draw_dashed_line(pin,coord(points[chosen]),GOLD,2,8)
 for i in 10:
  var c=coord(points[i])
  if i==chosen:card.draw_arc(c,27,0,TAU,48,GOLD,3,true)
  card.draw_circle(c,21,MINT if game.found(i) else Color("52786c"))
  card.draw_string(font,c+Vector2(-19,7),str(i+1),HORIZONTAL_ALIGNMENT_CENTER,38,20,INK if game.found(i) else Color.WHITE)
 card.draw_circle(pin,8,Color("ff8658"))
 card.draw_circle(pin,4,Color.WHITE)
 card.draw_string(font,Vector2(40,608),"● Bạn đang ở đây" if pin==coord(here) else "● Bạn ở ngoài vùng bản đồ",0,-1,16,Color("ffa67e"))
