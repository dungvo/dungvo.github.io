extends Control
# Stored values are quarter turns relative to each pipe's solved shape.
const Art=preload("res://ink.gd")
const ROUTES=[[3,4,5],[3,0,1,4,7,8,5],[3,6,7,4,1,2,5]]
const MIX=[[0,0,0,1,0,1,0,0,0],[3,1,0,2,1,3,0,3,1],[0,1,3,1,1,3,3,2,0]]
const DIRECTIONS=[Vector2(0,-1),Vector2(1,0),Vector2(0,1),Vector2(-1,0)]
const TILE=108.
signal closed
signal tuned
signal solved
var turns=[]
var ports=[]
var filled=[]
var valve=0
var guide_cell=-1
var time=0.
var last_press=-1000
var touch_source=false
var last_position=Vector2.ZERO

func start(n,angles):
 valve=n
 turns=MIX[n].duplicate() if angles.size()!=9 else angles.duplicate()
 ports=[]
 var path=ROUTES[n]
 for k in 9:
  var j=path.find(k)
  var a=3 if j<=0 else DIRECTIONS.find(coord(path[j-1])-coord(k))
  var b=1 if j<0 or j+1==path.size() else DIRECTIONS.find(coord(path[j+1])-coord(k))
  ports.append([a,b] if j>=0 else [])
 guide_cell=-1
 fill()
 show()
 queue_redraw()
 print("P09_BOARD ",valve)

func coord(k):
 return Vector2(k%3,floori(k/3.))

func has_port(k,dir):
 return (dir-turns[k]+4)%4 in ports[k]

func fill():
 filled=[]
 var cell=3
 var enter=3
 while not filled.has(cell) and has_port(cell,enter):
  filled.append(cell)
  var exit_dir=(ports[cell][0]+turns[cell])%4
  if exit_dir==enter:exit_dir=(ports[cell][1]+turns[cell])%4
  if cell==5 and exit_dir==1:return true
  var next=coord(cell)+DIRECTIONS[exit_dir]
  if next.x<0. or next.x>=3. or next.y<0. or next.y>=3.:break
  enter=(exit_dir+2)%4
  cell=int(next.y*3+next.x)
 return false

func clue():
 for k in ROUTES[valve]:
  var pair=ports[k]
  if not has_port(k,pair[0]) or not has_port(k,pair[1]):
   guide_cell=k
   queue_redraw()
   print("P09_HINT ",k+1)
   return

func turn(k):
 if not visible or k<0 or k>=9 or ports[k].is_empty():return
 turns[k]=(turns[k]+1)%4
 guide_cell=-1
 print("P09_TURN ",valve," ",k+1," ",turns[k])
 if fill():
  hide()
  solved.emit()
 else:
  tuned.emit()
  queue_redraw()

func origin():
 return Vector2(size.x*.5-162.,size.y*.5-119.)

func _gui_input(event):
 if event is InputEventScreenTouch and event.pressed or event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
  accept_event()
  # Some web exports deliver both the native touch and a synthetic mouse click.
  # Keep rapid turns from the same source. Suppress only its mirrored press.
  var ms=Time.get_ticks_msec()
  var touch=event is InputEventScreenTouch
  if touch!=touch_source and ms-last_press<325 and event.position.distance_to(last_position)<9.:return
  last_press=ms
  touch_source=touch
  last_position=event.position
  var p=event.position-origin()
  if Rect2(0,0,324,324).has_point(p):turn(floori(p.x/TILE)+3*floori(p.y/TILE))
  elif Rect2(-206,111,162,102).has_point(p):clue()
  elif Rect2(368,111,162,102).has_point(p):closed.emit()

func _process(dt):
 if visible:
  time+=dt
  queue_redraw()

func _draw():
 var base=origin()
 var x=base.x
 var y=base.y
 draw_rect(Rect2(Vector2.ZERO,size),Color("03172763"))
 Art.tile(self,Rect2(x-228,y-68,780,461),"082a31f7",28,"b59054",3,11)
 Art.label(self,"VAN  %02d    /    CHẠM ĐỂ XOAY ỐNG"%[valve+1],x-188,y-32,700,27,"ffda86",true,true)
 for s in [-1,1]:
  var px=x+162+s*264
  var hue="68efd4" if s==-1 else "fbd179"
  Art.label(self,"NƯỚC VÀO" if s==-1 else "TỚI CÀNH",px-90,y+35,180,21,hue,true,true)
  Art.glyph(self,"leaf" if s==1 else "star",Vector2(px,y+76),42,hue)
  Art.tile(self,Rect2(px-81,y+119,162,86),"15494b" if s==1 else "f9d790",21,hue)
  Art.label(self,"Gợi ý" if s==-1 else "Để sau",px-73,y+162,146,26,"144041" if s==-1 else "fdf3cf",true,true)
  draw_line(Vector2(x+162+s*162,y+162),Vector2(x+162+s*182,y+162),Color(hue),17.,true)
  draw_line(Vector2(x+162+s*172-6,y+148),Vector2(x+162+s*172+9,y+162),Color(hue),7.,true)
  draw_line(Vector2(x+162+s*172-6,y+176),Vector2(x+162+s*172+9,y+162),Color(hue),7.,true)
 for i in 9:
  var p=base+TILE*(coord(i)+Vector2.ONE*.5)
  var on=i in filled
  var empty=ports[i].is_empty()
  var highlight=i==guide_cell
  Art.tile(self,Rect2(p-Vector2.ONE*51,Vector2.ONE*102),"0c333a" if empty else ("196459" if on else "27505a"),19,"ffcd61" if highlight else ("45747a" if not empty else "153941"),5 if highlight else 2)
  if empty:
   Art.glyph(self,"leaf",p,36,"265358","205057")
   continue
  var water="7dffe0" if on else "ebd5a3"
  for width in [32,19]:
   var color="092732" if width==32 else water
   for j in ports[i]:draw_line(p,p+DIRECTIONS[(j+turns[i])%4]*54.,Color(color),width,true)
   Art.circ(self,p.x,p.y,width*.5,color)
  if on:
   for port in ports[i]:
    var dot=p+DIRECTIONS[(port+turns[i])%4]*fposmod(time*42.,54.)
    Art.circ(self,dot.x,dot.y,4.,"ffffff")
  Art.circ(self,p.x,p.y,19.,"0c3135")
  Art.ring(self,p.x,p.y,19.,water,2)
  Art.label(self,str(i+1),p.x-18,p.y,36,22,"fff3d2",true,true)
 var tip="Xoay ô %d thêm một nấc rồi thử lại."%(guide_cell+1) if guide_cell>=0 else "Dẫn nước từ trái sang phải   •   Chạm ô hoặc bấm phím số"
 Art.label(self,tip,x-210,y+357,744,22,"fbe9c2",false,true)
