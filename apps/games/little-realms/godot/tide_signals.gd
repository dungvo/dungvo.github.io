extends Control
# Native Buttons coalesce pointer emulation. Keyboard and touch use the same handler.
const Art=preload("res://ink.gd")
const SIGNS=["sun","leaf","moon"]
const HUES=["ffd263","81efb2","aabaff"]
const NAMES=["Nắng","Lá","Trăng"]
var g
var keys=[]
var hint_btn=Button.new()
var close_btn=Button.new()
var reveal=false
var mistake=false
var phase=0.

func attach(owner_game):
 g=owner_game
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 mouse_filter=Control.MOUSE_FILTER_STOP
 for i in 3:
  var b=Button.new()
  g.button(self,b,NAMES[i],send.bind(i+1))
  b.custom_minimum_size=Vector2(192,102)
  Art.bind_btn(b,"plain",SIGNS[i])
  keys.append(b)
 g.button(self,hint_btn,"Gợi ý",clue)
 g.button(self,close_btn,"Để sau",close_chart)
 for b in [hint_btn,close_btn]:
  b.custom_minimum_size=Vector2(190,70)
  Art.bind_btn(b,"plain","star" if b==hint_btn else "exit")
 resized.connect(arrange)
 arrange()
 hide()

func arrange():
 var p=size*.5
 for i in keys.size():keys[i].position=p+Vector2((i-1)*214-96,51)
 hint_btn.position=p+Vector2(-310,174)
 close_btn.position=p+Vector2(120,174)

func open_chart():
 reveal=false
 mistake=false
 phase=0.
 show()
 arrange()
 queue_redraw()
 print("TIDE_SIGNAL ",g.relay," ",g.echo.size())

func close_chart():
 g.tuning=false
 hide()
 g.save_game()
 g.refresh(false)
 print("TIDE_CLOSE")

func send(id):
 if visible and not g.paused:g.send(id)

func clue():
 reveal=true
 queue_redraw()
 print("TIDE_CLUE ",g.expected()[g.echo.size()])

func _process(dt):
 if visible:
  phase+=dt
  queue_redraw()

func _draw():
 if not visible:return
 var p=size*.5
 var x=p.x
 var y=p.y
 draw_rect(Rect2(Vector2.ZERO,size),Color("021a2ccc"))
 Art.tile(self,Rect2(p-Vector2(383,281),Vector2(766,562)),"103741",36,"f6cb78",3,12)
 Art.tile(self,Rect2(p-Vector2(369,267),Vector2(738,534)),"103741",28,"52898a",1)
 var n=g.relay
 var code=g.pattern()
 var total=code.size()
 var read=["Chạm các đèn từ trái sang phải.","Ảnh trong nước! Đọc từ phải sang trái.","Đèn của Miên. Gửi lại từ trái sang phải."][n]
 Art.label(self,"DẪN TRIỀU     /     "+g.stop_name().to_upper(),x-316,y-232,632,21,"ffd17d",true,true)
 Art.label(self,read,x-335,y-184,670,29,"fff2cd",true,true)
 for side in [-1,1]:
  Art.glint(self,x+side*308,y-231,11,"ffcd76")
 for i in total:
  var sx=x+(i-(total-1)*.5)*100.
  var mark=code[i]-1
  var spot=total-i-1 if n==1 else i
  Art.circ(self,sx,y-101,39,"205363")
  if reveal and spot==g.echo.size():Art.ring(self,sx,y-101,42,"ffda78",4)
  Art.glyph(self,SIGNS[mark],Vector2(sx,y-101),53,"fff8d7",HUES[mark])
  var filled=i<g.echo.size()
  Art.circ(self,sx,y-4,24,"0a2530")
  Art.ring(self,sx,y-4,25,"6beaca" if filled else ("ffdb87" if i==g.echo.size() else "518586"),3)
  if filled:
   var m=g.echo[i]-1
   Art.glyph(self,SIGNS[m],Vector2(sx,y-4),35,"ffffe5",HUES[m])
 for i in 3:
  var b=keys[i]
  var focus=reveal and g.expected()[g.echo.size()]==i+1
  if focus:
   Art.tile(self,Rect2(b.position-Vector2.ONE*5,b.custom_minimum_size+Vector2.ONE*10),"ffd270",26)
  Art.label(self,str(i+1),b.position.x,y+33,192,17,"b4d6d7",true,true)
 var note="Thử lại nhịp này" if mistake else "Đã gửi %d / %d"%[g.echo.size(),total]
 if reveal:note="Chọn "+NAMES[g.expected()[g.echo.size()]-1]
 Art.label(self,note,x-115,y+209,230,22,"ffe8a2" if reveal else ("ffab8c" if mistake else "b2ffe7"),true,true)
