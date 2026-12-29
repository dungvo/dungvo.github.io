extends Control
const Art=preload("res://ink.gd")
const SIGNS=["sun","leaf","moon"]
const HUES=["ffd263","81efb2","aabaff"]
var g
var dials=[]
var clue=Button.new()
var back=Button.new()
var reveal=false

func attach(owner_game):
 g=owner_game
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 mouse_filter=Control.MOUSE_FILTER_STOP
 for i in 3:
  var b=Button.new()
  g.button(self,b,"Xoay "+str(i+1),g.rotate_dial.bind(i))
  b.custom_minimum_size=Vector2(195,87)
  Art.bind_btn(b,"plain","sun")
  dials.append(b)
 g.button(self,clue,"Gợi ý",show_hint)
 g.button(self,back,"Để sau",close)
 for b in [clue,back]:
  b.custom_minimum_size=Vector2(196,72)
  Art.bind_btn(b,"plain","star" if b==clue else "exit")
 resized.connect(arrange)
 hide()

func arrange():
 var p=size*.5
 for i in 3:dials[i].position=p+Vector2(220*(i-1)-98,71)
 clue.position=p+Vector2(-318,177)
 back.position=p+Vector2(122,177)

func open():
 reveal=false
 show()
 arrange()
 queue_redraw()
 print("GLASS_LOCK ",g.wheels)

func close():
 g.locked=false
 hide()
 g.save_game()
 g.refresh(false)
 print("GLASS_CLOSE")

func show_hint():
 reveal=true
 queue_redraw()
 print("GLASS_HINT ",g.wheels)

func _draw():
 if not visible:return
 var p=size*.5
 var x=p.x
 var y=p.y
 draw_rect(Rect2(Vector2.ZERO,size),Color("061b28c2"))
 Art.tile(self,Rect2(p-Vector2(382,288),Vector2(764,576)),"123941",36,"f3b563",4,14)
 Art.tile(self,Rect2(p-Vector2(365,271),Vector2(730,542)),"193f47",26,"558184",2)
 Art.label(self,"HÒM THƯ  /  BA VÒNG ĐỒNG",x-320,y-230,640,23,"ffda83",true,true)
 Art.label(self,"Soi gương và xếp ba dấu theo thứ tự ngược lại.",x-351,y-180,702,26,"fff4da",true,true)
 var count=0
 for i in 3:
  var q=x+(i-1)*220
  var j=g.wheels[i]-1
  var correct=g.wheels[i]==g.code()[i]
  if correct:count+=1
  Art.label(self,str(i+1),q-93,y-111,40,20,"a4d6c8",true,true)
  Art.tile(self,Rect2(q-52,y-141,104,61),"0a2f35",12,"487171",2)
  Art.glyph(self,SIGNS[g.Yard.ORDER[i]-1],Vector2(q,y-111),48,"ffe9ba",HUES[g.Yard.ORDER[i]-1])
  Art.circ(self,q,y-9,57,"092e33")
  Art.ring(self,q,y-9,56,"8fffdc" if correct else "e2ae60",6.)
  Art.glyph(self,SIGNS[j],Vector2(q,y-9),65,"fff7cd",HUES[j])
  if reveal and not correct:Art.label(self,g.Yard.SYMBOLS[g.code()[i]-1],q-80,y+52,160,21,"fff7d8",true,true)
 Art.label(self,"Khớp   %d / 3"%count,x-114,y+211,228,24,"94ffdf",true,true)
