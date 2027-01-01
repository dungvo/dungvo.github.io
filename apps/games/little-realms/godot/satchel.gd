extends Control

const Art=preload("res://ink.gd")
const SLOTS=[Rect2(27,114,182,144),Rect2(221,114,182,144),Rect2(27,298,88,88),Rect2(123,298,88,88),Rect2(219,298,88,88),Rect2(315,298,88,88)]
var selected=0
var cards=[]
var capacity=0
var sunlight=0
var buttons=[]

func _ready():
 custom_minimum_size=Vector2(864,410)
 for index in SLOTS.size():
  var slot=Button.new()
  slot.flat=true
  slot.position=SLOTS[index].position
  slot.size=SLOTS[index].size
  slot.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
  slot.pressed.connect(select.bind(index))
  slot.focus_entered.connect(select.bind(index))
  for state in ["normal","hover","pressed","focus"]:slot.add_theme_stylebox_override(state,StyleBoxEmpty.new())
  add_child(slot)
  buttons.append(slot)
 hide()

func select(index):
 if selected==index:return
 selected=index
 queue_redraw()
 print("PACK_SELECT ",index," ",cards[index][0])

func fill(game):
 var carrying=game.taken and not game.built
 capacity=1+int(not game.stored)+int(carrying)
 sunlight=game.journey.sun()
 var strap="Đai trượt" if game.braid else ("Dây đeo của Mộc" if game.journey.earned(1) else "Sợi dự phòng")
 var gear_state="Đang đeo" if game.worn else ("Đã bện" if game.braid else "Chưa bện")
 var depot_note="Tới kho hiên để lấy lại cánh hoa." if game.stored else "Gửi cánh hoa tại kho hiên để dành chỗ cho cuộn chỉ."
 var rewards=game.outing.rewards()
 if game.things.has("orange"):rewards="Cam chín  •  "+rewards
 cards=[
  ["hook","Kim móc","Dụng cụ","Mang theo kim móc đến hai cuống lá để căng cầu chỉ."],
  ["empty","Ô trống","Còn chỗ","Đến hiên lấy cuộn chỉ để bắc cầu." if not game.built else "Chỉ đã dùng để bắc cầu."],
  ["chest","Kho hiên","Cánh hoa" if game.stored else "Kho trống",depot_note],
  ["strap",strap,gear_state,"Đã học bện đai. Tháo cầu vẫn giữ kỹ năng." if game.learned else "Căng cầu rồi thu nhỏ ở cuống lá để học bện đai."],
  ["gem","Ngọc nước","Đã lắp" if game.opened else "Đang giữ" if game.gem else "Chưa tìm thấy","Lối sen đã mở." if game.opened else "Đưa ngọc đến guồng để mở lối sen." if game.gem else "Tìm viên ngọc trong nhánh nước dưới cống."],
  ["book","Kỷ vật","Hành trình",rewards]
 ]
 if carrying:cards[1]=["spool","Cuộn chỉ","Vật liệu","Lớn lên ở cuống lá đầu tiên để căng cầu."]
 elif not game.stored:cards[1]=["petal","Cánh hoa","Vật liệu",depot_note]
 if not visible:selected=1 if game.depot.visible else 0
 for index in cards.size():buttons[index].tooltip_text=cards[index][1]
 show()
 queue_redraw()

func _draw():
 if cards.is_empty():return
 Art.tile(self,Rect2(0,0,864,65),"153f39",19)
 Art.glyph(self,"bag",Vector2(40,32),46)
 Art.label(self,"Ba lô",76,31,116,33,"fff6dd",true)
 Art.tile(self,Rect2(190,14,103,37),"30665a",18)
 Art.label(self,str(capacity," / 2 ô"),190,32,103,21,"fff5cf",true,true)
 Art.glyph(self,"sun",Vector2(632,32),40)
 Art.label(self,"Hạt nắng   %d / 3"%sunlight,664,32,183,22,"ffe2a2",true)
 Art.tile(self,Rect2(0,83,430,325),"733d2b",30,"502b25",3,4)
 Art.tile(self,Rect2(6,87,418,309),"ab5d38",27,"dc9155",3)
 for index in 26:
  var left=22+index*15
  Art.strip(self,[left,101,left+7,101],"f9c887",2.)
 Art.label(self,"KHO VÀ TRANG BỊ",27,279,370,17,"ffe6b2",true)
 for index in SLOTS.size():
  var rect=SLOTS[index]
  var center=rect.get_center()
  var active=selected==index
  var item=cards[index]
  Art.tile(self,rect,"fff4cf" if active else "f0c991",17,"ffda55" if active else "754328",4,3)
  if active:Art.tile(self,rect.grow(-5),"fff3c9",12,"c98739",2)
  var pos=center-Vector2(0,15 if index<2 else 0)
  Art.glyph(self,item[0],pos,84 if index<2 else 59,"235552","ffa735")
  if index<2:Art.label(self,item[1],rect.position.x+5,rect.end.y-25,rect.size.x-10,23,"533423",true,true)
  if active:
   Art.circ(self,rect.end.x-9,rect.position.y+9,14,"236659")
   Art.glyph(self,"check",Vector2(rect.end.x-9,rect.position.y+9),20)
 var card=cards[selected]
 Art.tile(self,Rect2(448,83,416,325),"fae5b8",25,"e6bc75",2)
 Art.circ(self,517,153,51,"fff6d8")
 Art.glyph(self,card[0],Vector2(517,153),83,"1b534c","f4aa2a")
 Art.label(self,card[1],584,134,257,30,"183e37",true)
 Art.label(self,card[2],584,174,257,22,"91502b",true)
 Art.strip(self,[474,219,838,219],"dfb678",2)
 var lines=card[3].replace("\n"," • ").split(" ")
 var font=Art.font()
 var text_size=22
 var rows=[]
 while text_size>=14:
  rows.clear()
  var row=""
  for word in lines:
   var candidate=(row+" "+word).strip_edges()
   if font.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,text_size).x>364:
    rows.append(row)
    row=word
   else:row=candidate
  rows.append(row)
  if rows.size()*(text_size+5)<=149:break
  text_size-=1
 for index in rows.size():
  Art.label(self,rows[index],475,249+index*(text_size+5),364,text_size,"29463b")
