extends "res://homestead.gd"
# The new wing and the garden use the same metre frame as the original house.
var rotor=Node3D.new()
var swim=[]
var pennant=Node3D.new()
var victory_arch=Node3D.new()
var water=ShaderMaterial.new()
var hanging=[]
var new_bud=Node3D.new()
var dry_tone
var prior_leaf=-1.
var xylem=Node3D.new()
var droplets=[]
var veins=[]

func build():
 water.shader=preload("res://lagoon.gdshader")
 super.build()
 area="east"
 children_room()
 area="court"
 courtyard()
 area="pool"
 pond()
 area="patch"
 patch()
 ant_post()
 sentry()
 area="sign"
 entrances()
 flush()

func children_room():
 b(3.9,3.34,-9.,6.,.18,6.32,CREAM)
 for j in 24:
  b(3.9,-.02,-11.875+j*.25,5.86,.04,.246,"c18c66" if j%2 else "ce9974")
 for s in [-1.,1.]:
  for j in 15:
   var d=.14+.238*j
   b(3.84,4.67-.36*d,-9.+d*s,6.86,.15,.34,"d85736" if j%3 else "eb7547",Vector3(s*.35,0,0))
  for j in 13:b(3.9+2.88*s,3.32+.099*j,-9.,.14,.11,6.86-.52*j,TEAL)
  b(3.9,3.3,-9.+s*3.52,6.96,.17,.24,DARK)
 b(3.9,4.75,-9.,7.,.2,.23,WOOD)
 # Panelled ceiling, square reveals and a slow timber fan.
 for x in [3.9,-11.8,-2.2]:
  for i in 7:b(x,3.21,-11.55+i*.85,5.71,.07,.815,"fff5da")
  for s in [-1.,1.]:
   b(x+s*2.56,3.13,-9.,.13,.11,5.37,"ce9253")
   b(x,3.13,-9.+s*2.61,5.14,.11,.13,"ce9253")
 add_child(rotor)
 rotor.position=Vector3(-11.8,2.77,-9.)
 jar(-11.8,3.,-9.,.057,.52,DARK)
 jar(0,0,0,.34,.16,BRASS,rotor)
 for j in 4:
  var a=j*PI*.5
  o(cos(a)*.68,0.,sin(a)*.68,1.07,.069,.25,WOOD,Vector3(0,-a,.05),rotor)
 # Bed, stitched quilt, moon, star garland and a toy train.
 table(2.04,-10.21,1.22,2.59,.33,WOOD)
 b(2.04,.51,-11.54,1.28,1.02,.14,TEAL)
 b(2.04,.434,-10.21,1.22,.25,2.54,WHITE)
 b(2.04,.57,-9.88,1.235,.17,1.83,"e77d62")
 o(2.04,.631,-11.12,.98,.26,.43,"ffe9bd")
 for i in 6:b(2.04,.66,-10.64+i*.29,1.2,.012,.046,"ffcd88")
 for i in 3:o(2.04,.48+i*.2,-10.69,.23,.26,.22,[DARK,WOOD,BRASS][i])
 o(3.88,.006,-8.34,2.48,.012,1.72,"26898b")
 o(3.88,.012,-8.34,2.11,.011,1.41,"7cd1c5")
 for i in 8:
  var a=i*TAU/8.
  o(3.88+.81*cos(a),.02,-8.34+.53*sin(a),.12,.009,.12,WHITE)
 b(6.22,1.04,-10.31,.72,2.08,2.79,"9e5d3c")
 for i in 5:
  b(6.12,.13+.46*i,-10.31,.8,.063,2.76,"d68856")
  for j in 11:
   b(5.85,.32+i*.46,-11.53+j*.24,.28,.32+.06*sin(i+j),.17,["397993","f5bc41","c55345","90ab56","f6d69c"][(i*2+j)%5])
 cupboard(5.84,-6.56,1.46,.63,.57)
 for j in 3:
  var x=5.28+j*.49
  b(x,.71,-6.65,.42,.2,.2,[CLAY,TEAL,BRASS][j])
  if j==0:jar(x-.11,.875,-6.65,.11,.18,DARK)
  for s in [-1.,1.]:o(x+.126*s,.645,-6.76,.135,.135,.07,DARK)
 for i in 11:
  var x=1.44+.481*i
  var y=2.49-.4*sin(i*.314)
  rod(Vector3(x,3.12,-11.68),Vector3(x,y,-11.68),.013,WOOD)
  for j in 3:b(x,y,-11.68,.073,.27,.042,BRASS if i%2 else "77bcab",Vector3(0,0,j*PI/3))
 var dx=Plan.DESK.x
 table(dx,Plan.DESK.y,1.84,.82,.745,"eab276")
 table(dx,Plan.SEAT.y,.47,.45,.45,"35868b")
 for s in [-1.,1.]:
  b(dx+.185*s,.49,-10.1,.064,.52,.06,TEAL)
 b(dx,.731,-10.1,.46,.17,.054,"4ca9a1")
 b(dx-.43,.756,-11.18,.46,.021,.3,TEAL)
 b(dx-.43,.768,-11.18,.407,.007,.275,WHITE)
 for i in 6:b(dx-.43,.773,-11.27+.036*i,.34,.001,.003,"a5ccc8")
 jar(4.56,.852,-11.47,.152,.214,"307591")
 for i in 8:
  var a=i*2.4
  jar(4.56+.045*cos(a),.97+.04*cos(i),-11.47+.045*sin(a),.02,.24,[BRASS,TEAL,CLAY][i%3])
 jar(3.22,.77,-11.52,.29,.044,CLAY)
 rod(Vector3(3.22,.775,-11.52),Vector3(3.18,1.32,-11.52),.042,CLAY)
 rod(Vector3(3.18,1.32,-11.52),Vector3(3.52,1.45,-11.42),.042,CLAY)
 o(3.52,1.403,-11.42,.32,.244,.32,"e76d39")
 o(3.52,1.334,-11.42,.235,.14,.235,"fffebb",Vector3.ZERO,self)
 for i in 4:
  b(4.42,.779+i*.069,-11.16,.34,.066,.29,[TEAL,BRASS,"ec925d",WHITE][i],Vector3(0,i*.13,0))

func bonsai(x,z,index):
 var s=1. if index<4 else 1.34
 b(x,.16,z,.61,.32,.48,"884533")
 b(x,.34,z,.84,.08,.63,"d89a69")
 b(x,.51,z,.91,.29,.64,"185758")
 b(x,.61,z,.93,.046,.66,"efb55e")
 o(x,.663,z,.83,.101,.59,"6b9639")
 var a=Vector3(x,.62,z)
 for k in 5:
  var signum=1 if k%2 else -1
  var tip=Vector3(x+sin(index+k*1.82)*.15*s,.87+k*.205*s,z)
  rod(a,tip,(.127-k*.017)*s,DARK)
  var end=tip+Vector3(signum*(.46-k*.068)*s,.164*s,cos(k)*.16)
  rod(tip,end,.06*s,WOOD)
  for j in 3:
   add("orb",end+Vector3(j*.14-.14,.035*sin(j),.103*cos(j))*s,Vector3(.64-.041*k,.269,.56)*s,["2f6743","4a883c","7aab38"][j])
  a=tip

func courtyard():
 for i in Plan.BONSAI.size():
  var v=Plan.BONSAI[i]
  bonsai(v[0],v[1],i)
 for s in [-1.,1.]:
  for k in 12:
   var x=-7.+s*(2.91+k*.43)
   b(x,3.09,-4.62,.157,.121,2.66,"914733",Vector3(-.063,0,0))
   if k%3==0:
    jar(x,2.74,-3.57,.017,.73,DARK)
    jar(x,2.44,-3.57,.28,.22,CLAY)
    for j in 6:
     var a=j*2.4
     o(x+.14*sin(a),2.36-.24*absf(sin(j*1.23)),-3.57+.122*cos(a),.119,.43,.152,"489446")
     bloom(x+.14*sin(a),2.52,-3.57+.122*cos(a),.8,"f78092" if k%2 else "ffbf53")
  b(-7+s*5.55,3.007,-3.5,5.28,.136,.193,DARK)
  b(-7+s*5.55,3.176,-4.65,5.28,.064,2.6,"e79555",Vector3(.089,0,0))
  for j in 5:
   var x=-7.+s*(2.55+.069*sin(j))
   flowerpot(x,0,-2.68+j*1.49,.73,WOOD)
   for i in 3:bloom(x+.16*cos(2.1*i),.61,-2.68+j*1.49+.16*sin(2.1*i),1.08,["fff6d7","ea5985","ffbd30"][(i+j)%3])
 # A gravel parking bay and curved bodywork with contrasting window pillars.
 var x=Plan.CAR.x
 var z=Plan.CAR.y
 b(x,.001,z,4.2,.006,6.39,"b99f76")
 for i in 13:b(x,.005,z-2.94+i*.49,4.17,.004,.46,"c9baa0" if i%2 else "cebe9b")
 o(x,.014,z,2.74,.012,5.35,"82765d")
 b(x,.554,z,1.86,.49,4.14,"297689")
 b(x,.829,z,1.814,.26,3.94,"459aa5")
 b(x,1.125,z-.16,1.703,.505,2.39,"1a414d")
 b(x,1.434,z-.2,1.68,.135,2.13,"fff2d4")
 for signum in [-1.,1.]:
  b(x,1.137,z-.17+signum*1.216,1.655,.071,.85,"437786",Vector3(.754*signum,0,0))
  b(x,.533,z+signum*2.09,1.85,.157,.11,DARK)
  b(x,.499,z+signum*2.157,.45,.134,.024,WHITE)
  b(x+signum*.886,1.14,z+.07,.093,.561,.109,INK)
  b(x+signum*.939,.62,z+.04,.023,.484,.027,INK)
  b(x+signum*1.01,1.035,z+.848,.29,.168,.22,WHITE)
  for j in [-1.,1.]:
   b(x+signum*.654,.779,z+2.064*j,.46,.181,.13,"fffebb" if j>0 else "f44c38")
   b(x+signum*.921,.829,z+.49*j,.062,.043,.173,WHITE)
   tire(x+.917*signum,.347,z+j*1.335,.69,.227)
 for j in 4:b(x,.65+j*.057,z+2.092,.714,.026,.042,INK)
 x=Plan.BIKE.x
 z=Plan.BIKE.y
 o(x,.014,z,.89,.018,2.32,"9e744f")
 for j in [-1.,1.]:tire(x,.268,z+j*.641,.535,.153)
 b(x,.31,z,.438,.15,.85,INK)
 o(x,.552,z-.34,.51,.531,1.13,"d94d33")
 o(x,.79,z-.36,.459,.185,1.03,DARK)
 b(x,.628,z+.401,.435,.886,.202,"eb6843",Vector3(.18,0,0))
 o(x,1.015,z+.414,.54,.329,.32,"d94d33")
 o(x,1.03,z+.566,.306,.216,.088,"fff3c5")
 o(x,.571,z+.636,.23,.123,.64,"eb6843")
 b(x,1.056,z+.33,.87,.067,.072,INK)
 for s in [-1.,1.]:
  rod(Vector3(x+s*.24,1.,z+.36),Vector3(x+s*.384,1.347,z+.37),.028,INK)
  o(x+s*.389,1.35,z+.37,.166,.132,.042,"9cbebe")
 for s in [-1.,1.]:
  rod(Vector3(-7+s*.15,2.996,20.83),Vector3(-7+s*2.62,2.49,20.83),.127,WOOD)
  for k in 9:b(-7+s*(k+.5)*.29,3.-k*.061,20.83,.34,.151,1.11,CLAY,Vector3(0,0,-s*.206))
  b(-7+s*2.,2.32,20.83,.24,.55,.22,DARK)

func tire(x,y,z,d,w):
 for dim in [[d,w,"202835"],[d*.617,w+.027,"bcc9c9"],[d*.285,w+.039,"435056"]]:
  b_circle(x,y,z,dim[0],dim[1],dim[2])
func b_circle(x,y,z,d,w,c):
 add("jar",Vector3(x,y,z),Vector3(d,w,d),c,Vector3(0,0,PI/2))

func orchard_tree(x,z,kind):
 if kind<3:
  super.orchard_tree(x,z,kind)
  return
 var h=[0.,0.,0.,5.2,3.43,4.1,3.17,5.87,3.63][kind]
 var a=Vector3(x,0,z)
 o(x,.004,z,h*.93,.008,h*.81,"669140")
 o(x,.012,z,1.98,.008,1.75,"876538")
 jar(x,h*.29,z,.32 if kind!=7 else .47,h*.58,"915935" if kind!=8 else "91a036")
 if kind==8:
  for i in 10:
   var angle=i*2.4
   var ray=Vector3(sin(angle),0,cos(angle))
   var mid=a+ray*1.04+Vector3.UP*(h+.07+.79*cos(i))
   rod(a+Vector3.UP*h*.55,mid,.055,"709332")
   for j in 2:
    var tilt=-.51-.78*cos(i) if j==0 else .51-.22*cos(i)
    add("orb",mid+ray*(j-.5)*.89,Vector3(.59,.094,1.54),["348949","51ad43","8cb934"][i%3],Vector3(tilt,angle,0))
  rod(a+Vector3.UP*2.09,a+Vector3(0,1.95,.63),.078,"648632")
  for j in 4:
   for i in 6:
    add("orb",a+Vector3(.15*sin(i),1.82-.115*j,.62+.15*cos(i)),Vector3(.091,.27,.09),"ffd541" if j<2 else "b7c837",Vector3(.85,i,0))
  o(x,1.21,z+.61,.164,.315,.166,"a64662")
  return
 var hues=[[],[],[],["336545","457a46","739642"],["5a9639","68a43e","8dbc39"],["346747","479445","71b241"],["428249","6aa139","87b840"],["256345","338055","618f35"]][kind]
 for k in 6:
  var t=k*2.4
  var ray=Vector3(sin(t),0,cos(t))
  var top=a+Vector3.UP*(h+.32*sin(k*2.))+ray*h*.235
  var elbow=a+Vector3.UP*h*.51+ray*.72
  rod(a+Vector3.UP*h*.35,elbow,.163,"845132")
  rod(elbow,top,.099,"825330")
  add("orb",top,Vector3(.59,.52,.57)*h,hues[k%3])
  add("orb",top+Vector3.UP*.75,Vector3(.42,.4,.39)*h,hues[(k+1)%3])
  for i in 3:
   var at=top+Vector3(sin(t+i*.7),-.98,cos(t+i*.7))*h*.202
   if kind==7:
    if i!=0:continue
    at=a+ray*.38+Vector3.UP*(1.46+.307*k)
    rod(at+Vector3.UP*.34,at+Vector3.UP*.57-ray*.22,.063,"607f30")
    add("orb",at,Vector3(.45,.79,.46),"b3b232" if k%2 else "87a022",Vector3(.2,t,0))
    for j in 8:add("orb",at+ray*.19+Vector3(.078*cos(j),.193*sin(j),0),Vector3.ONE*.075,"c0bf4c")
   elif kind==4:
    for j in 5:
     var u=j*TAU/5.
     add("orb",at+.074*Vector3(cos(u),0,sin(u)),Vector3(.127,.337,.072),"ffd345" if j%2 else "efd247",Vector3(0,-u,0))
   elif kind==5:
    add("orb",at,Vector3(.167,.232,.167),"e93942")
    add("orb",at-Vector3.UP*.078,Vector3(.226,.134,.207),"c72047")
   else:
    add("orb",at,Vector3(.213,.221,.215),"a0548e" if kind==3 else "b5cf4c")
    add("orb",at+Vector3(.049,.123,0),Vector3(.15,.045,.084),"7eb037",Vector3(0,t,.34))
 for k in 8:
  o(x+.86*cos(k),.119,z+.75*sin(k),.62,.35,.51,hues[k%3])

func patch():
 for x in [11.6,15.8]:
  for i in 2:
   for j in 6:
    var a=Vector3(x-.49+i*.98,.34,-19.14+j*.86)
    var end=a+Vector3(.12*cos(i+j),1.14+.22*cos(i+j*3),0)
    rod(a,end,.063,"985633")
    for k in 5:
     var u=k*2.4
     var at=end+Vector3(.42*cos(u),-.23+cos(k)*.25,.42*sin(u))
     rod(end-Vector3.UP*.35,at,.022,"c56745")
     for m in 6:
      var t=u+TAU*m/6.
      add("orb",at+Vector3(.13*sin(t),.012,.13*cos(t)),Vector3(.094,.034,.353),"489348" if k%2 else "81b547",Vector3(.094,t,0))
    for k in 3:add("orb",a+Vector3(.11*k,.037,.085*cos(k)),Vector3(.115,.153,.51),"bc8050",Vector3(.21,k*.5,0))
 for i in 42:
  var v=Vector2(-15.+i*.74,-20.4+sin(i*.7)*.18)
  if absf(v.x+7.)>1.14:o(v.x,.001,v.y,1.63,.012,1.09,"ae804c" if i%2 else "be925d")
 for i in 3:
  var q=Plan.SPOTS[12+i]
  if i==0:continue
  for j in 15:
   var t=j*2.39
   var v=q+Vector2(sin(t),cos(t))*(.21+.013*j)
   o(v.x,.001,v.y,.35,.008,.34,"a47546" if j%2 else "b1875a")

func water_disc(v,y,d):
 var n=o(v.x,y,v.y,d,.049,d,"339fb1",Vector3.ZERO,self)
 n.material_override=water
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func pond():
 var lake=Plan.LAKE
 water_disc(lake,.066,6.77)
 for j in 10:
  var q=Plan.brook(j)
  water_disc(q,.067,1.94)
  for signum in [-1.,1.]:o(q.x+.89*signum,.086,q.y,.47,.39,.73,"9c9176" if j%2 else "667d71")
 for j in 44:
  var t=j*TAU/44.
  var q=lake+Vector2(sin(t),cos(t))*3.32
  if j<2 or j>41 or j in [17,18,19,20]:continue
  o(q.x,.089,q.y,.72,.34+.162*sin(j*3.24),.68,"7c8070" if j%2 else "a89d7b")
  if j%3==0:
   for k in 5:
    var height=.62+.27*sin(j+k)
    var a=Vector3(q.x+.15*sin(k),.06,q.y+.19*cos(k))
    rod(a,a+Vector3.UP*height,.025,"718d3e")
    add("orb",a+Vector3.UP*height,Vector3(.071,.29,.071),"833f2a")
 for i in 21:
  var t=i*2.4
  var q=lake+Vector2(sin(t),cos(t))*(.85+.082*i)
  o(q.x,.114,q.y,.712,.036,.623,"6aab41" if i%3 else "90be3b")
  if i%3==0:
   for j in 9:
    var a=j*TAU/9.
    o(q.x+.113*cos(a),.229,q.y+.113*sin(a),.101,.279,.151,"ff8aa2" if j%2 else "ffced1",Vector3(.81,-a-PI*.5,0))
   jar(q.x,.243,q.y,.115,.102,BRASS)
 for i in 4:
  var fish=Node3D.new()
  add_child(fish)
  swim.append(fish)
  o(0,0,0,.142,.128,.445,"ff8946" if i%2 else "f6cca1",Vector3.ZERO,fish)
  o(0,.01,.195,.197,.042,.14,WHITE,Vector3.ZERO,fish)
 for i in 6:
  var p=Vector3(13.1+.43*sin(i),.24+i*.204,2.28-.22*i)
  add("orb",p,Vector3(2.35-.165*i,.65,1.45),"697863" if i%2 else "838d75")
  if i<5:rod(p+Vector3(.21,.125,.55),p+Vector3(.21,-.23,.88),.36,"a3ece4")

func entrances():
 var v=Plan.SPOTS[13]
 o(v.x,.253,v.y-.986,1.38,.716,.974,"aa5832")
 o(v.x,.053,v.y-.503,.179,.147,.065,"562c25")
 var p=Plan.SPOTS[14]
 o(p.x,.069,p.y-.205,.21,.192,.209,"b6d642")
 o(p.x,.068,p.y-.127,.152,.149,.088,"fff4aa")
 o(p.x,.067,p.y-.118,.142,.136,.086,"ff8577")
 o(p.x,.035,p.y-.087,.05,.065,.036,"6a3134")
 o(p.x+.022,.169,p.y-.207,.126,.018,.041,"4f9437",Vector3(0,.16,.48))
 var d=Plan.SPOTS[16]
 b(d.x,.013,d.y-.189,.221,.007,.208,INK)
 for i in 6:b(d.x-.097+.039*i,.018,d.y-.195,.011,.008,.19,"92b5b5")
 for s in [-1.,1.]:b(d.x,.018,d.y-.189+s*.096,.218,.008,.014,BRASS)
 # Five lengthwise ridges and a spiked husk. The trail starts at the open end.
 var a=Plan.SPOTS[17]
 for i in 5:
  var phi=i*TAU/5.
  var dx=.032*sin(phi)
  var dy=.032*cos(phi)
  o(a.x+dx,.061+dy,a.y-.179,.044,.057,.19,"f4b737" if i%2 else "ffcd41",Vector3(0,0,-phi))
  o(a.x+dx*1.55,.061+dy*1.55,a.y-.176,.009,.014,.172,"d0cc46",Vector3(0,0,-phi))
 o(a.x,.061,a.y-.18,.074,.074,.188,"fff39b")
 o(a.x,.036,a.y-.091,.035,.046,.024,"523354")
 var jack=Plan.SPOTS[18]
 o(jack.x,.167,jack.y-.38,.406,.357,.54,"798337")
 for i in 20:
  var u=i*TAU/20.
  for k in 10:
   var h=.38+.25*k
   o(jack.x+.194*sin(u)*sin(h),.167+.173*cos(u)*sin(h),jack.y-.38+.263*cos(h),.032,.034,.035,"aac445" if (i+k)%2 else "b8b546")
 o(jack.x,.115,jack.y-.132,.194,.172,.058,"ffe59c")
 o(jack.x,.091,jack.y-.116,.153,.134,.062,"ffac3b")
 o(jack.x,.049,jack.y-.097,.072,.09,.052,"593940")
 # Grass, stones and small flowers frame the route at the scale of a 17 mm traveller.
 for id in [17,18]:
  var pt=Plan.SPOTS[id]
  var ground=.0068 if id==17 else -.003
  # A real door frame at foot height where the cut in the skin reaches the soil.
  var front=pt.y-(.069 if id==17 else .067)
  var width=.015 if id==17 else .021
  o(pt.x,ground+.015,front,width*2.,.043,.016,"432342")
  b(pt.x,ground+.007,front,width*1.57,.018,.014,"432342")
  for j in 9:
   var u=PI*j/8.
   o(pt.x+width*cos(u),ground+.015+.021*sin(u),front+.003,.008,.009,.006,"ffb041" if j%2 else "ffdf79")
  for s in [-1.,1.]:
   jar(pt.x+s*width,ground+.0075,front,.006,.016,"af4935")
   var lamp=Vector3(pt.x+s*.023,ground+.010,pt.y-.039)
   rod(lamp-Vector3.UP*.011,lamp,.0017,"94524c")
   o(lamp.x,lamp.y,lamp.z,.0039,.005,.004,"fffebb",Vector3.ZERO,self)
  for j in 4:
   o(pt.x+.002*sin(j*2.),ground,pt.y-.014*j,.021,.002,.011,"c58952" if j%2 else "ae6945")
  for side in [-1.,1.]:
   for i in 15:
    var x=pt.x+side*(.036+.008*sin(i*2.)+.0031*i)
    var z=pt.y+.03-.012*i
    var h=.018+.012*sin(i*2.33)
    if i%4==0:
     var pos=Vector3(x,ground+h,z)
     rod(pos-Vector3.UP*h,pos,.0012,"3c7651")
     add("orb",pos,Vector3(.005,.005,.005),"ffa82d")
     for k in 5:
      var ang=k*TAU/5.
      add("orb",pos+Vector3(.004*cos(ang),0,.004*sin(ang)),Vector3(.006,.002,.004),"fff9d2" if i%8 else "ff998b",Vector3(-.13,-ang,.28))
    else:
     for k in 3:
      var tilt=.47*(k-1)
      o(x+tilt*.006,ground+h*.36,z,.0028,h,.0036,"54ab66" if k%2 else "87b835",Vector3(.36*i,0,tilt))
    o(pt.x+side*(.018+.002*sin(i*2.9)),ground,z,.006,.0027,.0045,"a86947" if i%2 else "eeb375")
 for i in [13,14,15,16,17,18]:
  var q=Plan.SPOTS[i]
  var x=q.x+.046
  var z=q.y-.046
  jar(x,.022,z,.003,.044,WOOD)
  o(x,.042,z,.012,.015,.012,"fffebb",Vector3.ZERO,self)
  b(x+.01,.032,z,.021,.01,.001,CLAY)
 # Handrails and rungs follow each climbing segment. These are also paths back.
 for path in Plan.CLIMB:
  var pt=Vector3(path[0].x,.017,path[0].y-.04)
  for i in [1,3]:
   if i==3 and path[1]==path[3]:continue
   var endpoint=Vector3(path[i].x,path[i+1]+.002,path[i].y+(.17 if i==1 and path[1]!=path[3] else .28))
   var edge=endpoint+Vector3(0,.007,.177 if i==3 else (.075 if path[1]!=path[3] else .177))
   var front=Vector3(edge.x,pt.y,edge.z+.13)
   if i==3:front.z=pt.z-.025
   for j in [-1.,1.]:
    var offset=Vector3(j*.007,0,0)
    rod(pt+offset,front+offset,.0022,"ffba45")
    rod(front+offset,edge+offset,.0023,"ffbd55")
    rod(edge+offset,endpoint+offset,.0023,"ffc85e")
   for j in 29:
    var rung=front.lerp(edge,j/29.)
    add("box",rung,Vector3(.018,.0018,.003),"ffc56c")
   pt=endpoint
 var desk=Plan.DESK
 b(desk.x,.751,desk.y+.054,.032,.012,.052,"276865")
 b(desk.x,.768,desk.y+.054,.002,.033,.003,WHITE)
 b(desk.x,.781,desk.y+.054,.009,.003,.004,BRASS)

func animate(items,time):
 super.animate(items,time)
 rotor.rotation.y=time*2.
 for i in swim.size():
  var t=i*2.33+time*(.39+i*.057)
  swim[i].position=Vector3(Plan.LAKE.x+(1.1+.37*i)*sin(t),.085,Plan.LAKE.y+(1.1+.37*i)*cos(t))
  swim[i].rotation.y=t-PI*.5

# A survey marker above a fort sewn from a pair of cassava leaves.
func ant_post():
 var v=Plan.SPOTS[19]
 var x=v.x
 var z=v.y
 rod(Vector3(x-.48,0,z-.75),Vector3(x-.48,1.55,z-.75),.027,"70402f")
 o(x-.48,1.56,z-.75,.085,.091,.085,"ffc246")
 # A narrow ochre trail like the path through the orchard, framed by cassava blossoms.
 var local_rng=RandomNumberGenerator.new()
 local_rng.seed=2006
 for i in 47:
  var f=-5.19+i*.169
  var a=.048*sin(i*.41)
  o(x+a,-.017,z+f,1.14,.046,.727,"ba7c48" if i%3 else "b17742")
  for direction in [-1.,1.]:
   var d=x+direction*(.47+local_rng.randf()*.114)
   o(d,.006,z+f,.21,.051,.154,"704a38" if i%2 else "aa6940")
   if i%2==0:
    var h=.14+local_rng.randf()*.42
    for u in 3:
     var v2=u*2.09+f
     o(d+.079*cos(v2),.094,z+f+.079*sin(v2),.102,.064,.314,"7fba3f" if u%2 else "4c8630",Vector3(-.66,PI*.5-v2,0))
    rod(Vector3(d,.008,z+f),Vector3(d,h,z+f),.012,"467031")
    for m in 6:
     var p=m*TAU/6.
     o(d+.046*cos(p),h,z+f+.046*sin(p),.06,.04,.099,["ffc244","f86238","fdf6d2","ff8495"][int(i/2.)%4],Vector3(-.53,PI*.5-p,0))
    o(d,h+.017,z+f,.063,.052,.063,"ffad28")
  for j in 3:
   var u=local_rng.randf_range(-.45,.45)
   if absf(u)>.063:o(x+u,.009,z+f,.077,.012,.043,"f1c381" if j%2 else "956546")
 for i in 50:
  var a=i*2.3999
  var p=.072+i*.004
  var px=x+p*cos(a)
  var py=z-.07+p*sin(a)
  if absf(px-x)<.039:continue
  for m in 3:
   var rot=m*2.094+a
   o(px+.007*sin(rot),.017,py+.007*cos(rot),.014,.006,.042,"568a3f" if m==0 else "8bb947",Vector3(-.71,rot,0))
 add_child(pennant)
 pennant.position=Vector3(x-.48,1.387,z-.75)
 pennant.scale=Vector3.ONE*2.21
 b(.095,0,0,.187,.104,.01,"d73230",Vector3.ZERO,pennant)
 b(.182,0,0,.013,.104,.012,"ffdf75",Vector3.ZERO,pennant)
 for i in 3:o(.064+.031*i,0,.007,.035,.032,.015,"ffdf75",Vector3.ZERO,pennant)
 add_child(victory_arch)
 victory_arch.position=Vector3(x,.017,z+.055)
 victory_arch.hide()
 for sign_x in [-1.,1.]:
  var px=x+sign_x*.032
  jar(px,.021,z-.065,.023,.046,"b55526")
  jar(px,.029,z-.065,.025,.005,"ffd480")
  o(px,.046,z-.065,.037,.021,.033,"ba322d")
  o(px,.053,z-.065,.012,.012,.012,"ffdf75")
  for i in 11:
   var l=z-.072+.0077*i
   var s=.011+.006*sin(i*3.1)
   o(x+(.03+.007*cos(i))*sign_x,s*.37,l,.017,s,.006,"73b54e" if i%2 else "419454",Vector3(0,.51,sign_x*.48))
  for i in 5:
   var a=sign_x*(.03+.021*i)
   b(a,.033+.012*sin(i),-.093,.016,.013,.016,"ffdf75",Vector3(0,0,.6),victory_arch)
   var h=.015+.018*absf(sin(i*.73))
   rod(Vector3(x+a,0,z-.074),Vector3(x+a,h,z-.075),.002,"376247")
   o(x+a,h,z-.074,.012,.011,.012,"ff9985" if i%2 else "ffc555")
 for k in 10:
  var a=k*PI/9.
  b(x+.025*cos(a),.012+.024*sin(a),z-.064,.009,.013,.014,"ffcc71" if k%2 else "e99c44",Vector3(0,0,a))
 b(x,.023,z-.082,.063,.036,.013,"52332e")
 o(x,.034,z-.084,.071,.026,.046,"599232")
 for i in 6:
  b(x,.008,z-.009*i,.038,.0012,.005,"c6854c" if i%2 else "e7ad65")

# One identified branch on the star apple at the northwest corner.
# Both the house map and P09 instance this tree using orchard coordinates in metres.
func sentry():
 var base=Vector3(Plan.FRUIT[0][0],0,Plan.FRUIT[0][1])
 # Low side branches frame the leaf sample at adult eye height.
 for j in 2:
  var branch=base+Vector3(1.84 if j else -1.02,2.72 if j else 2.42,.46)
  var elbow=branch.lerp(base+Vector3(0,1.88,0),.46)
  rod(base+Vector3.UP*1.69,elbow,.099,"6d3c21")
  rod(elbow,branch,.074,"885030")
  for k in 15:
   var a=2.4*k+j
   var p=branch+Vector3(.68*cos(a),.21+.22*sin(k*2.1),.49*sin(a))
   add("orb",p,Vector3(.77,.43,.68),["407c3a","498c43","609d3c","88b63e"][k%4])
  for k in 3:
   var v=branch+Vector3(.47*(k-1),.0,.24*cos(k))
   var w=v-Vector3.UP*(.32+.29*sin(1.7*k+j))
   rod(v,w,.019,"637231")
   o(w.x,w.y-.09,w.z,.26,.256,.27,"96447d" if k%2==0 else "bb7391")
   o(w.x,w.y+.022,w.z,.154,.062,.165,"98bd3e")
   for s in [-1.,1.]:o(w.x+.117*s,w.y+.039,w.z,.302,.097,.143,"75ae34",Vector3(0.,.06,.31*s))
 for i in 37:
  var a=i*2.4
  var p=base+Vector3(1.17*cos(a),.06,.92*sin(a))
  # Leave the survey path and its camera clear at 1/100.
  if absf(p.x-Plan.SPOTS[20].x)<.42 and p.z>Plan.SPOTS[20].y-1.04:continue
  for j in 3:
   add("orb",p+Vector3(.056*j,.014,(j-1)*.064),Vector3(.066,.24+.047*(i%5),.09),"579637" if j%2 else "a2be31",Vector3(.29*j,a,.67*(j-1)))
  if i%3==0:
   o(p.x,p.y+.16,p.z,.12,.12,.12,"ffb04a" if i%2 else "f69382")
 var tip=base+Vector3(1.65,1.82,.62)
 var fork=base+Vector3(.48,2.19,.34)
 rod(base+Vector3.UP*1.77,fork,.15,"75412e")
 rod(fork,tip,.089,"915432")
 add_child(xylem)
 xylem.hide()
 veins=[base+Vector3(.08,.11,.165),base+Vector3(.08,1.73,.165),fork+Vector3(0.,0.,.096),tip+Vector3(0.,0.,.074),tip+Vector3(.04,.63,.081)]
 for j in 4:rod(veins[j],veins[j+1],.019,"259eac",xylem)
 for j in 15:
  droplets.append(o(0,0,0,.059,.059,.059,"83f4fa" if j%3 else "fffebb",Vector3.ZERO,xylem))
 for i in 6:
  var a=fork.lerp(tip,.1+.17*i)
  var b0=a+Vector3(.12,.17 if i%2 else -.09,.33 if i%2 else -.17)
  rod(a,b0,.039,"80512e")
  var leaf=Node3D.new()
  add_child(leaf)
  leaf.position=b0
  leaf.rotation.y=-.34 if i%2 else .21
  var mid=Vector3(.24,0,.036)
  o(.225,0.,0.,.49,.195,.081,"c87025",Vector3.ZERO,leaf)
  rod(Vector3(.004,0,.015),mid,.012,"6c4826",leaf)
  rod(mid,Vector3(.463,-.019,.017),.009,"754821",leaf)
  for s in [-1.,1.]:
   rod(mid,Vector3(.31,.076*s,.025),.009,"ffe299",leaf)
  hanging.append(leaf)
 dry_tone=paint("c87025")
 new_bud.position=tip+Vector3(.04,.02,.015)
 add_child(new_bud)
 rod(Vector3.ZERO,Vector3(0,.53,0),.04,"739e34",new_bud)
 for i in 5:
  var a=TAU*i/5.
  o(.176*cos(a),.37+.032*i,.176*sin(a),.52,.093,.224,"b5ea36" if i%2 else "7ece43",Vector3(0,-a,.59),new_bud)
 for i in 5:
  var a=TAU*i/5.
  o(.094*cos(a),.61,.094*sin(a),.23,.131,.155,"fff1be",Vector3(0,-a,.36),new_bud)
 o(0,.67,0,.154,.183,.155,"ffbf33",Vector3.ZERO,new_bud)
 # A garden marker with a gold disc below the sick limb.
 var p=Vector3(Plan.SPOTS[20].x+.54,0,Plan.SPOTS[20].y-.42)
 rod(p,p+Vector3.UP*.62,.04,"905735")
 add("orb",p+Vector3.UP*.68,Vector3(.28,.28,.064),"faa942")
 add("orb",p+Vector3(.028,.729,.039),Vector3(.14,.19,.05),"32604a",Vector3(0,0,-.5))
 canopy(0.)

func canopy(t):
 if is_equal_approx(t,prior_leaf):return
 prior_leaf=t
 for i in hanging.size():
  hanging[i].rotation.z=lerpf(-1.17+.17*sin(i*3.),.19+.28*sin(i*4.),smoothstep(0.,.78,t))
 dry_tone.albedo_color=Color("c95016").lerp(Color("67b834"),t)
 new_bud.visible=t>.86
 new_bud.scale=Vector3.ONE*maxf(.001,smoothstep(.86,1.,t))

func scan(active,t):
 xylem.visible=active
 if not active:return
 for i in droplets.size():
  var at=fposmod(i*4./droplets.size()+t*.98,4.)
  var k=floori(at)
  droplets[i].position=veins[k].lerp(veins[k+1],at-k)

# Pin the wax-sealed envelope to the right porch column and leave three lights on.
func light_for_grandfather():
 var lamp=Node3D.new()
 lamp.name="PorchLetter"
 add_child(lamp)
 lamp.position=Vector3(-4.75,1.09,-4.43)
 b(0,0,0,.72,.51,.08,TEAL,Vector3.ZERO,lamp)
 b(0,0,.06,.62,.392,.065,CREAM,Vector3.ZERO,lamp)
 for s in [-1.,1.]:
  rod(Vector3(.3*s,.19,.1),Vector3(0,0,.1),.014,WOOD,lamp)
 o(0,-.02,.129,.115,.115,.043,CLAY,Vector3.ZERO,lamp)
 b(0,.39,.034,.68,.238,.1,DARK,Vector3.ZERO,lamp)
 for i in 3:o(.198*(i-1),.39,.11,.13,.13,.096,"fffebb",Vector3.ZERO,lamp)
