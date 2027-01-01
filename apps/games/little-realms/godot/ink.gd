extends RefCounted
# Small vector illustrations shared by the touch controls and the field book.
# Geometry is in a 48-unit square. Only Controls already in the HUD receive input.
const DEEP="102d30"
const JADE="174746"
const GOLD="ffcf63"
const PAPER="fff2ce"
const MINT="9ee7c3"
static var surfaces={}
static var weight

static func font(bold=false):
 if not bold:return ThemeDB.fallback_font
 if weight==null:
  weight=FontVariation.new()
  weight.base_font=ThemeDB.fallback_font
  weight.variation_embolden=.65
 return weight

static func tile(c,r,fill,radius=16,edge="",thick=2,shade=0):
 var key=str(fill,"/",radius,"/",edge,"/",thick,"/",shade)
 if not surfaces.has(key):
  var s=StyleBoxFlat.new()
  s.set_content_margin_all(0)
  s.set_corner_radius_all(radius)
  s.bg_color=Color(fill)
  if edge!="":
   s.set_border_width_all(thick)
   s.border_color=Color(edge)
  if shade>0:
   s.shadow_size=shade
   s.shadow_color=Color("081e295d")
   s.shadow_offset=Vector2(0,shade*.46)
  surfaces[key]=s
 c.draw_style_box(surfaces[key],r)

static func panel(fill,rim,radius=26,padding=22):
 var s=StyleBoxFlat.new()
 s.bg_color=Color(fill)
 s.set_corner_radius_all(radius)
 s.set_content_margin_all(padding)
 s.set_border_width_all(3)
 s.border_color=Color(rim)
 s.shadow_size=14
 s.shadow_offset=Vector2(0,7)
 s.shadow_color=Color("081e2963")
 return s

static func label(c,t,x,y,w,px,col,heavy=false,center=false):
 if t=="":return
 var f=font(heavy)
 var n=int(px)
 var full=f.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x
 if full>w:n=maxi(14,floori(n*w/full))
 var pos=Vector2(round(x),round(y+(f.get_ascent(n)-f.get_descent(n))*.5))
 c.draw_string(f,pos,t,HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT,w,n,Color(col))

static func circ(c,x,y,r,col):
 c.draw_circle(Vector2(x,y),r,Color(col),true,-1,true)

static func ring(c,x,y,r,col,width=2.):
 c.draw_arc(Vector2(x,y),r,0,TAU,56,Color(col),width,true)

static func strip(c,coords,col,width=3.):
 var a=PackedVector2Array()
 for i in range(0,coords.size(),2):a.append(Vector2(coords[i],coords[i+1]))
 c.draw_polyline(a,Color(col),width,true)

static func poly(c,coords,col):
 var a=PackedVector2Array()
 for i in range(0,coords.size(),2):a.append(Vector2(coords[i],coords[i+1]))
 c.draw_colored_polygon(a,Color(col))

static func glint(c,x,y,r,col):
 poly(c,[x,y-r,x+r*.29,y-r*.28,x+r*.85,y,x+r*.29,y+r*.28,x,y+r,x-r*.29,y+r*.28,x-r*.85,y,x-r*.29,y-r*.28],col)

static func glyph(c,id,p,d,tint=PAPER,aux=GOLD):
 c.draw_set_transform(p,0,Vector2.ONE*d/48.)
 match id:
  "hook":
   var curve=[13,-17,-9,5,-11,12,-7,17,0,17,6,10]
   strip(c,curve,"343946",8)
   strip(c,curve,"a4c5c8",5)
   strip(c,[12,-17,-9,4],"f1ffff",2)
   ring(c,14,-17,5,"63402c",4)
   ring(c,14,-17,5,"ffd36d",2)
   for index in 4:
    var at=index*2.5
    strip(c,[at-4,-6-at,at+3,1-at],"ae542c",3.5)
    strip(c,[at-4,-6-at,at+2,-at],"ffb641",1.6)
   poly(c,[1,8,9,4,8,14],"536678")
  "petal":
   poly(c,[-15,17,-17,2,-12,-12,-4,-19,2,-16,8,-20,16,-14,18,-4,13,6,1,14],"a03644")
   poly(c,[-14,15,-14,1,-10,-12,-4,-16,2,-12,9,-17,14,-12,15,-4,10,5],"fb7868")
   poly(c,[-12,12,-8,-8,-4,-13,0,-8],"ffc1a0")
   strip(c,[-19,21,-8,8,6,-5],"a73e44",2)
   glint(c,16,12,6,"ffb534")
  "empty":
   ring(c,0,0,16,"b98a5f",2)
   strip(c,[-8,0,8,0],"b98a5f",3)
   strip(c,[0,-8,0,8],"b98a5f",3)
  "spool":
   tile(c,Rect2(-13,-15,26,30),"bd3843",5)
   for index in 5:strip(c,[-12,index*5-8,12,index*5-12],"ff9071",2)
   for top in [-18,12]:tile(c,Rect2(-17,top,34,7),"d48c48",3,"894525",2)
   strip(c,[11,4,18,7,20,16],"ad3749",2)
  "chest":
   tile(c,Rect2(-20,-15,40,32),"82432b",7)
   tile(c,Rect2(-18,-13,36,11),"d47a3c",5)
   tile(c,Rect2(-17,1,34,12),"b76332",3)
   for left in [-14,9]:tile(c,Rect2(left,-14,5,30),"f6ae40",2)
   tile(c,Rect2(-5,-4,10,11),"ffdc70",2)
   circ(c,0,1,2,"623830")
  "strap":
   ring(c,0,0,15,"5f3627",9)
   ring(c,0,0,15,"ae6133",6)
   tile(c,Rect2(-9,8,18,12),"ffbc4c",3,"864223",2)
   tile(c,Rect2(-5,12,10,4),"714222",1)
  "gem":
   poly(c,[-20,-5,-10,-16,10,-16,20,-5,0,19],"175e73")
   poly(c,[-17,-5,-9,-14,9,-14,17,-5,0,14],"25afbd")
   poly(c,[-17,-5,0,-14,17,-5],"a2ffff")
   poly(c,[-7,-4,7,-4,0,14],"59e4eb")
   glint(c,10,-12,7,"ffffff")
  "ant","crimson","onyx","honey":
   var shell={"ant":"d96241","crimson":"e95b3d","onyx":"415471","honey":"ffab31"}[id]
   for s in [-1.,1.]:
    strip(c,[5*s,-6,10*s,-16,16*s,-17],"332332",2.6)
    circ(c,16*s,-17,3.3,"332332")
   circ(c,0,4,17.9,"432c37")
   circ(c,0,3.7,16.4,shell)
   circ(c,-4,-6,3.4,"ffffff56")
   for s in [-1.,1.]:
    circ(c,7*s,3,5.1,"fff8d8")
    circ(c,6.4*s,3.6,3.5,"1a263a")
    circ(c,6.4*s-.9,2,1.25,"ffffff")
   c.draw_arc(Vector2(0,7),5,.36,2.79,12,Color("372631"),2.3,true)
  "walker":
   circ(c,0,3,17,"532d2a")
   for s in [-1.,1.]:circ(c,s*15,6,3,"f6ab69")
   circ(c,0,5,13.7,"ffcf8e")
   for s in [-1.,1.]:
    circ(c,s*5.7,5,1.95,"312735")
    circ(c,s*9,9,1.85,"e58858")
   c.draw_arc(Vector2(0,8),4,.5,2.64,10,Color("73362b"),1.7,true)
   poly(c,[-17,-5,-14,-15,-6,-19,7,-18,15,-12,18,-4],"824433")
   poly(c,[-15,-7,-11,-15,-3,-17,9,-15,13,-7],"ba6342")
   strip(c,[-17,-7,16,-7],"ffbf42",3.8)
   tile(c,Rect2(-21,-6,42,5),"663727",2)
   poly(c,[8,-10,11,-19,20,-22,16,-13],"77d47a")
   strip(c,[8,-8,17,-19],"37593c",1.4)
   poly(c,[-13,15,1,18,13,15,9,21,-5,23],"ed5436")
  "moon":
   poly(c,[-2,-19,-6,-11,-5,0,2,8,13,9,19,6,16,13,9,18,-1,20,-11,16,-18,7,-19,-3,-15,-13,-8,-18],aux)
   glint(c,10,-10,9,tint)
  "sun":
   circ(c,0,0,11,aux)
   for i in 8:
    var v=Vector2.from_angle(TAU*i/8.)
    c.draw_line(v*14,v*21,Color(tint),3.6,true)
  "home":
   poly(c,[-16,-3,0,-16,16,-3,16,16,5,16,5,3,-5,3,-5,16,-16,16],tint)
   strip(c,[-21,-1,0,-20,21,-1],aux,5)
   circ(c,0,-5,3,DEEP)
  "camera":
   tile(c,Rect2(-21,-12,42,28),tint,6)
   poly(c,[-11,-10,-8,-18,7,-18,11,-10],tint)
   circ(c,0,2,10,DEEP)
   circ(c,0,2,6,aux)
   circ(c,2,0,2.3,"ffffff")
   circ(c,15,-6,2,DEEP)
  "pause":
   for x in [-12,4]:tile(c,Rect2(x,-15,8,30),tint,3)
  "map":
   for i in 3:
    var a=-19+13*i
    var b=-13 if i%2==0 else -18
    var v=-5 if i%2==0 else 5
    poly(c,[a,b,a+12,b+v,a+12,b+31+v,a,b+31],[tint,"8cd9b2",tint][i])
   circ(c,6,-7,8,"e5573c")
   poly(c,[-1,-4,6,7,13,-4],"e5573c")
   circ(c,6,-7,3,tint)
  "bag":
   ring(c,0,-12,7,aux,4)
   tile(c,Rect2(-17,-12,34,31),"d8843e",7,"ffde91",2)
   tile(c,Rect2(-18,-14,36,16),aux,6)
   strip(c,[-15,2,15,2],"7b4128",2.5)
   tile(c,Rect2(-5,-1,10,10),tint,2)
  "book":
   for s in [-1,1]:
    poly(c,[2*s,-12,9*s,-16,20*s,-16,20*s,13,11*s,13,2*s,17],tint)
    strip(c,[2*s,20,10*s,17,23*s,17,23*s,-12],aux,2)
   poly(c,[7,-15,13,-15,13,1,10,-2,7,1],"e66a46")
  "view","restore":
   for i in [-1.,1.]:
    for j in [-1.,1.]:strip(c,[i*9,j*16,i*19,j*16,i*19,j*6],tint,3.8)
   ring(c,0,0,7,aux,3)
   if id=="restore":strip(c,[-15,18,15,-18],tint,3)
  "shrink","grow":
   for i in [-1.,1.]:
    for j in [-1.,1.]:
     var a=4 if id=="shrink" else 17
     var b=14 if id=="shrink" else 7
     strip(c,[a*i,b*j,a*i,a*j,b*i,a*j],tint,3.8)
     strip(c,[4*i,4*j,19*i,19*j],tint,3.5)
  "shield":
   poly(c,[0,-21,18,-14,15,6,9,15,0,21,-9,15,-15,6,-18,-14],tint)
   poly(c,[0,-16,13,-11,11,5,6,12,0,16,-6,12,-11,5,-13,-11],"25858b")
   poly(c,[0,-15,12,-10,10,4,6,11,0,15],"6ed7c0")
   glint(c,0,0,8,tint)
  "heart":
   poly(c,[-20,-6,-18,-13,-11,-17,-5,-16,0,-11,5,-16,11,-17,18,-13,20,-6,17,3,0,19,-17,3],tint)
   strip(c,[-14,-6,-12,-10,-8,-11],"ffffffb8",3)
  "shoot":
   ring(c,0,0,14,tint,3.5)
   circ(c,0,0,4,tint)
   for i in 4:
    var d2=Vector2.from_angle(i*PI*.5)
    c.draw_line(d2*10,d2*21,Color(tint),3.,true)
  "exit":
   strip(c,[0,-16,-16,-16,-16,16,0,16],tint,4)
   strip(c,[-5,0,18,0],aux,4)
   strip(c,[8,-10,19,0,8,10],aux,4)
  "lock":
   ring(c,0,-7,10,tint,4)
   tile(c,Rect2(-16,-3,32,23),tint,5)
   circ(c,0,6,3,DEEP)
   strip(c,[0,6,0,13],DEEP,3)
  "run":
   for a in [-7,7]:strip(c,[a-9,-14,a+4,0,a-9,14],aux,6)
  "pin":
   circ(c,0,-5,14,aux)
   poly(c,[-13,0,0,21,13,0],aux)
   circ(c,0,-5,6,DEEP)
  "star":
   glint(c,-3,3,19,aux)
   glint(c,13,-12,7,tint)
  "check":strip(c,[-16,0,-5,11,17,-11],tint,5)
  "close":
   strip(c,[-12,-12,12,12],tint,4)
   strip(c,[12,-12,-12,12],tint,4)
  "sword":
   poly(c,[-9,2,10,-17,19,-19,17,-10,-2,9],tint)
   strip(c,[-13,-2,2,13],aux,4)
   strip(c,[-6,6,-17,17],tint,5)
  "leaf":
   poly(c,[-13,13,-15,4,-12,-7,-3,-14,18,-19,16,-3,10,9,1,14],aux)
   strip(c,[-19,19,10,-10],tint,3.2)
  _:
   strip(c,[-15,0,16,0],tint,4)
   strip(c,[4,-12,17,0,4,12],tint,4)
 c.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)

# Keep Godot buttons in charge of focus, input and actions. Replace their paint only.
static func bind_btn(b,kind,icon="",index=-1):
 if b.has_meta("paint"):return
 b.set_meta("paint",kind)
 b.clip_text=true
 for state in ["normal","hover","pressed","disabled","hover_pressed","focus"]:
  b.add_theme_stylebox_override(state,StyleBoxEmpty.new())
  b.add_theme_color_override("font_color" if state=="normal" else "font_"+state+"_color",Color.TRANSPARENT)
 b.draw.connect(paint.bind(b,kind,icon,index))

static func action_icon(t):
 if t.contains("Thu nhỏ"):return "shrink"
 if t.contains("Lớn lên"):return "grow"
 if t=="Bắn hạt":return "shoot"
 if t=="Giáp kín":return "lock"
 if t.begins_with("Dừng"):return "pause"
 if t.contains("Cứu") or t.contains("Tặng"):return "heart"
 if t.begins_with("Đâm"):return "sword"
 if t.contains("Thắp") or t.contains("nhịp"):return "star"
 if t.begins_with("Về") or t.begins_with("Trở"):return "exit"
 return "go"

static func paint(b,kind,ico,index):
 var t=b.text
 var w=b.size.x
 var h=b.size.y
 if w<18 or h<18:return
 var down=b.is_pressed() or b.button_pressed
 var active=not b.disabled and (b.is_hovered() or down)
 var y=roundf(h*.5)+(3 if down else 0)
 var main=kind in ["action","primary"]
 var bg="216159f9" if active else "103633f1"
 var light="fff9de" if not b.disabled else "c3d2cc"
 var symbol=ico
 if kind=="top" or kind=="kin":
  if symbol=="moon" and t.contains("ngày"):symbol="sun"
  var rad=minf(h*.47,36)
  var cx=w*.5
  circ(b,cx,y+3,rad+1,"091f29af")
  circ(b,cx,y,rad,bg)
  ring(b,cx,y,rad-2,"fff4a2" if active else "c2e5cabb",2)
  glyph(b,symbol,Vector2(cx,y),rad*1.14,light)
  return
 if kind=="clan":
  var base=["9c362c","254160","9a511f"][index]
  var rim=["ff9870","8cd5ea","ffdb65"][index]
  var a=t.split("\n")
  tile(b,Rect2(3,y-45,w-6,94),"231e24bc",19,"",0,7)
  tile(b,Rect2(2,y-49,w-4,91),base if not active else JADE,19,rim,3)
  var icon=["sword","heart","shield"][index]
  circ(b,38,y-4,23,"18232e68")
  glyph(b,icon,Vector2(38,y-4),34,PAPER,rim)
  label(b,a[0],71,y-20,w-84,27,"fff9db",true)
  if a.size()>1:label(b,a[1],71,y+12,w-83,21,"fff0cc")
  return
 if kind=="list":
  var done=t.ends_with("•")
  var focused=b.get_meta("here",false)
  var key=b.get_meta("pin",index+1)
  var shown=t.get_slice("   ",1).trim_suffix("  •").strip_edges()
  var fill="1b6559" if active or focused else ("e6dbb8" if index%4<2 else "f7edcf")
  tile(b,Rect2(2,y-25,w-5,50),fill,12)
  circ(b,27,y,18,"fcce6d" if active or focused else ("27856d" if done else "24564e"))
  label(b,str(key),8,y,38,20,DEEP if active or focused else "fffbe8",true,true)
  label(b,shown,54,y,w-82,23,PAPER if active or focused else "173d36",focused)
  if done:glyph(b,"check",Vector2(w-18,y),22,"fff3af" if focused or active else "24855f")
  return
 if kind=="chapter":
  var here=b.get_meta("here",false)
  var stamp=b.get_meta("stamp",false)
  var fg="fffae6" if here or active else DEEP
  tile(b,Rect2(1,1,w-2,h-2),JADE if active or here else ("ecdfbd" if index%2 else "faf1d2"),13)
  circ(b,34,y,20,GOLD if here else ("42856b" if stamp else "cfbe95"))
  label(b,str(index+1),14,y,40,23,DEEP if not stamp or here else PAPER,true,true)
  label(b,b.get_meta("chapter",""),71,y,w-338,25,fg,true)
  label(b,b.get_meta("detail",""),w-251,y,195,21,fg,false,true)
  glyph(b,"check" if stamp else "go",Vector2(w-27,y),26,GOLD if here or active else "43806c")
  return
 if kind=="ticket":
  var finished=t.ends_with("•")
  var code=["star","leaf","ant","sun"][index]
  tile(b,Rect2(1,1,w-3,h-2),JADE if not active else "237463",15,"58ac88",2)
  glyph(b,code,Vector2(32,y),39,PAPER,GOLD)
  label(b,t.trim_suffix("   •").replace("   ","  "),59,y,w-75,23,PAPER,true)
  if finished:glyph(b,"check",Vector2(w-16,13),20,GOLD)
  return
 if kind=="action":symbol=action_icon(t)
 if kind=="map" and t!="Bản đồ":symbol="book"
 if kind=="home" and t!="Nhà tôi":symbol="exit"
 if kind=="size":symbol="shrink" if t=="Thu nhỏ" else ("grow" if t=="Lớn lên" else "exit")
 if kind=="ride" and t=="Xuống":symbol="exit"
 if kind=="pace" and t=="Đi bộ":symbol="leaf"
 var ready=kind=="guard" and t=="Đỡ ngay!"
 var used=kind=="guard" and t=="Đang đỡ"
 var narrow=kind in ["pace","trail","journal","ride"]
 var height=minf(h-4,83 if main else (57 if narrow else 69))
 var rad=roundi(height*.46)
 var r=Rect2(4,y-height*.5-2,w-8,height)
 var line="f3dda198" if not narrow else "d2e8ceb0"
 if main and not b.disabled:
  bg="ffe799" if active else "ffcf60"
  line="fff3b3"
  light="402b20"
 elif ready or used:
  bg="b73335" if ready else "15887d"
  line="ffe49c"
 elif b.disabled:
  bg="223840d6"
  line="bed6ba8b"
 elif active:line=GOLD
 if ready:tile(b,r.grow(4),"ffb32e8f",rad+4,"fff5b5",3,10)
 tile(b,Rect2(r.position+Vector2.DOWN*(1 if down else 5),r.size),"ad5d27" if main and not b.disabled else "061c2097",rad,"",0,4)
 tile(b,r,bg,rad,line,3 if main else 2)
 if main and not b.disabled:
  tile(b,Rect2(r.position+Vector2(8,4),Vector2(r.size.x-16,height*.41)),"fffbdc39",rad)
 var has=symbol!=""
 var scale=height*.62
 var lead=height*.57+3
 if has:
  if main and not b.disabled:
   circ(b,lead,y-2,height*.365,"553823")
   glyph(b,symbol,Vector2(lead,y-2),height*.49,"ffefab","ffefab")
  else:
   glyph(b,symbol,Vector2(lead,y-2),scale,light,MINT if kind in ["size","pace"] else GOLD)
 if kind=="action" and b.disabled and t=="Giáp kín":light="fff1c9"
 var x=height+5 if has else 18
 label(b,t,x,y-2,w-x-(24 if main else 17),28 if main else (22 if narrow else 24),light,true,true)
