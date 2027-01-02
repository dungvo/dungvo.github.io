extends Control
# Original in-engine ink illustrations. All four fragments and both copies
# of the map use the same drawing functions; night adds ink only to D.
const PAPER=Color("f4e3b8")
const INK=Color("5b4635")
const LEAF=Color("73875d")
const WATER=Color("719f9c")
const NIGHT=Color("754765")
const TILE=160.
var fragment=-1
var turns=0
var clarity=1.
var night=false
var picked=false
var lens=false

func _ready():
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 resized.connect(queue_redraw)

func setup(part_id,rotation=0,focus=1.,updated=false,through_lens=false):
 fragment=part_id
 turns=rotation
 clarity=clampf(focus,0.,1.)
 night=updated
 lens=through_lens
 queue_redraw()

func stroke(points, color=INK, width=2.):
 draw_polyline(PackedVector2Array(points),color,width,true)

func rect_outline(r,c=INK,w=2.):
 draw_rect(r,c,false,w)

func text_at(p,s,sz=12,c=INK):
 draw_string(ThemeDB.fallback_font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)

func path(points):
 stroke(points,Color("ceae7a"),13.)
 stroke(points,INK,1.5)
 for i in range(points.size()-1):
  var a:Vector2=points[i]
  var b:Vector2=points[i+1]
  for dist in range(8,int(a.distance_to(b)),10):
   var p=a.move_toward(b,dist)
   draw_circle(p,1.,INK)

func tree(at,r=12.):
 draw_circle(at,r+2.,INK)
 draw_circle(at,r,LEAF)
 draw_circle(at+Vector2(-3,-4),r*.60,Color("a4ae75"))
 stroke([at+Vector2(0,6),at+Vector2(0,15)],INK,2.)

func house(at,w=52.,h=36.):
 draw_rect(Rect2(at+Vector2(-w/2,0),Vector2(w,h)),Color("e5bc82"))
 rect_outline(Rect2(at+Vector2(-w/2,0),Vector2(w,h)))
 var roof=PackedVector2Array([at+Vector2(-w/2-6,1),at+Vector2(0,-h*.64),at+Vector2(w/2+6,1)])
 draw_colored_polygon(roof,Color("a76748"))
 stroke([roof[0],roof[1],roof[2],roof[0]])
 draw_rect(Rect2(at+Vector2(-6,h-15),Vector2(12,15)),INK)
 rect_outline(Rect2(at+Vector2(-w*.36,7),Vector2(10,10)))

func pond(at):
 var p=PackedVector2Array()
 for i in 32:
  var a=TAU*i/32.
  var r=1.+.1*sin(a*3.)
  p.append(at+Vector2(cos(a)*34.,sin(a)*23.)*r)
 draw_colored_polygon(p,WATER)
 p.append(p[0])
 stroke(p,INK,2.)
 for offset in [-9.,1.,10.]:
  stroke([at+Vector2(-17,offset),at+Vector2(-5,offset-2),at+Vector2(9,offset),at+Vector2(17,offset-1)],Color("d2ded0"),1.)

func roots(at):
 tree(at,23.)
 stroke([at+Vector2(0,11),at+Vector2(-20,31),at+Vector2(-33,37)],INK,5.)
 stroke([at+Vector2(0,11),at+Vector2(20,31),at+Vector2(34,39)],INK,5.)
 draw_circle(at+Vector2(0,25),8.,INK)
 draw_circle(at+Vector2(0,45),8.,Color("b0a086"))
 rect_outline(Rect2(at+Vector2(-13,41),Vector2(26,10)),INK,1.)

func icon_book(at,which):
 rect_outline(Rect2(at,Vector2(25,22)),INK,1.5)
 stroke([at+Vector2(5,2),at+Vector2(5,20)],INK,1.)
 var p=at+Vector2(15,11)
 if which==0:
  draw_circle(p+Vector2(-3,-1),4.,Color("b98a4c"))
  draw_circle(p+Vector2(3,-1),4.,Color("b98a4c"))
  stroke([p+Vector2(0,-5),p+Vector2(0,6)],INK,1.)
 elif which==1:
  draw_colored_polygon(PackedVector2Array([p+Vector2(-6,4),p+Vector2(-4,-5),p+Vector2(7,-6),p+Vector2(4,2)]),LEAF)
  stroke([p+Vector2(-6,4),p+Vector2(7,-6)],INK,1.)
 else:
  rect_outline(Rect2(p+Vector2(-4,-4),Vector2(9,9)),INK,1.)
  stroke([p+Vector2(5,0),p+Vector2(8,-5),p+Vector2(11,-5)],INK,1.5)

func night_ink():
 # The previously blank space above the roots now carries three pictograms.
 draw_circle(Vector2(28,26),9.,NIGHT)
 draw_circle(Vector2(32,23),8.,PAPER)
 rect_outline(Rect2(49,18,13,17),NIGHT,2.)
 stroke([Vector2(49,18),Vector2(55,12),Vector2(62,18)],NIGHT,2.)
 draw_circle(Vector2(55,27),3.,NIGHT)
 stroke([Vector2(72,26),Vector2(104,26),Vector2(104,44)],NIGHT,2.4)
 stroke([Vector2(98,38),Vector2(104,45),Vector2(110,38)],NIGHT,2.4)

func ink_tile(id,updated):
 draw_rect(Rect2(0,0,TILE,TILE),PAPER)
 # Subtle paper fibres; deterministic and shared between copies.
 for i in 30:
  var p=Vector2(fposmod(i*47.3,154.)+3.,fposmod(i*73.1,154.)+3.)
  stroke([p,p+Vector2(2.5,1.)],Color("daceaa"),.8)
 match id:
  0:
   path([Vector2(83,76),Vector2(128,83),Vector2(160,83)])
   path([Vector2(83,76),Vector2(77,121),Vector2(77,160)])
   house(Vector2(64,42),72.,44.)
   tree(Vector2(21,110),10.)
   text_at(Vector2(36,108),"NHÀ",13)
   for k in 3:icon_book(Vector2(15+k*37,129),k)
  1:
   path([Vector2(0,83),Vector2(51,83),Vector2(88,100),Vector2(88,160)])
   house(Vector2(84,35),66.,35.)
   stroke([Vector2(49,76),Vector2(119,76)],INK,3.)
   text_at(Vector2(62,62),"HIÊN",12)
   tree(Vector2(130,132),12.)
   tree(Vector2(24,40),11.)
  2:
   path([Vector2(77,0),Vector2(77,27),Vector2(25,55),Vector2(24,103),Vector2(72,130),Vector2(160,130)])
   pond(Vector2(83,70))
   house(Vector2(115,105),30.,19.)
   text_at(Vector2(70,74),"AO",12)
   text_at(Vector2(96,148),"CHÒI",11)
  3:
   path([Vector2(0,130),Vector2(45,130),Vector2(83,116)])
   path([Vector2(88,0),Vector2(88,50),Vector2(83,116)])
   roots(Vector2(83,68))
   text_at(Vector2(57,151),"GỐC KHẾ",12)
   # hand setting a sheet beside the stone, not a translated instruction
   rect_outline(Rect2(118,110,16,10),INK,1.5)
   stroke([Vector2(139,92),Vector2(125,103),Vector2(125,110)],INK,2.)
   stroke([Vector2(121,105),Vector2(125,110),Vector2(130,105)],INK,2.)
   if updated:night_ink()

func _draw():
 if size.x<1. or size.y<1.:return
 var full=fragment<0
 var base=TILE*2. if full else TILE
 var zoom=minf((size.x-6.)/base,(size.y-6.)/base)
 var top=(size-Vector2.ONE*base*zoom)*.5
 draw_rect(Rect2(top+Vector2(3,4),Vector2.ONE*base*zoom),Color("00000030"))
 if full:
  for i in 4:
   draw_set_transform(top+Vector2(i%2,floori(i/2.))*TILE*zoom,0.,Vector2.ONE*zoom)
   ink_tile(i,night)
  draw_set_transform(Vector2.ZERO)
 else:
  # Rotate around the centre; shift the origin to the upper-left.
  draw_set_transform(top+Vector2.ONE*TILE*.5*zoom+Vector2(-TILE*.5,-TILE*.5).rotated(turns*PI*.5)*zoom,turns*PI*.5,Vector2.ONE*zoom)
  ink_tile(fragment,false)
  draw_set_transform(Vector2.ZERO)
 if clarity<.98:
  draw_rect(Rect2(top,Vector2.ONE*base*zoom),Color(PAPER,1.-clarity*.92))
 if lens:
  var r=base*zoom*.50
  draw_arc(size*.5,r,0.,TAU,64,Color("47706a"),5.,true)
  draw_arc(size*.5,r-5.,0.,TAU,64,Color("f7f5ca90"),2.,true)
 draw_rect(Rect2(top,Vector2.ONE*base*zoom),NIGHT if picked else INK,false,3. if picked else 1.5)
