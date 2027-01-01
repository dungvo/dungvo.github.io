"""Build the editable Little Realms scout and its GLB. Blender 4.3, factory startup.
Run blender -b --factory-startup -P scout.py [-- preview] in a fresh session.
Coordinates below are right, towards viewer, up. One rig unit is 1/5 of a scout.
"""
import bpy, bmesh, math, random, sys
from pathlib import Path
from math import sin,cos,tau,pi,exp,sqrt
from mathutils import Vector as V
root=Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
rng=random.Random(71)
def rgb(hexcode):
 return tuple(((int(hexcode[i:i+2],16)/255+.055)/1.055)**2.4 for i in (0,2,4))
def dye(c,k=1):
 return tuple(x*k for x in (rgb(c) if isinstance(c,str) else c))
def mix(a,b,f):
 return tuple(x+(y-x)*f for x,y in zip(dye(a),dye(b)))
def point(p):return V((p[0],-p[1],p[2]))
mat=bpy.data.materials.new('Pigment')
mat.use_nodes=True
bs=mat.node_tree.nodes.get('Principled BSDF')
attr=mat.node_tree.nodes.new('ShaderNodeVertexColor')
attr.layer_name='Paint'
mat.node_tree.links.new(attr.outputs[0],bs.inputs['Base Color'])
bs.inputs['Roughness'].default_value=.68
verts=[]; faces=[]; colors=[]; objects={}
def finish(name,pivot):
 origin=point(pivot)
 mesh=bpy.data.meshes.new(name)
 mesh.from_pydata([point(p)-origin for p in verts],[],faces)
 mesh.update()
 bm=bmesh.new();bm.from_mesh(mesh)
 bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
 bm.to_mesh(mesh);bm.free()
 color=mesh.color_attributes.new(name='Paint',type='BYTE_COLOR',domain='POINT')
 for a,c in zip(color.data,colors):a.color=(*c,1)
 for f in mesh.polygons:f.use_smooth=True
 obj=bpy.data.objects.new(name,mesh);obj.location=origin
 scene.collection.objects.link(obj);mesh.materials.append(mat)
 objects[name]=obj
 verts.clear();faces.clear();colors.clear()
def band(rows):
 n=len(rows[0]); i=len(verts)
 for j,row in enumerate(rows):
  for p,c in row:verts.append(p);colors.append(dye(c))
  if j:
   for k in range(n):
    a=i+(j-1)*n+k;b=i+(j-1)*n+(k+1)%n
    faces.append((a,b,b+n,a+n))
 faces.append(tuple(reversed(range(i,i+n))))
 last=len(verts)-n
 faces.append(tuple(range(last,last+n)))
def loft(sections,c,n=16,warp=None):
 rows=[]
 for j,(x,y,z,w,d) in enumerate(sections):
  row=[]
  for i in range(n):
   a=tau*i/n
   p=(x+w*sin(a),y+d*cos(a),z)
   row.append(warp(p,a,j) if warp else (p,dye(c,.84+.16*j/(len(sections)-1))))
  rows.append(row)
 band(rows)
def ball(x,y,z,w,d,h,c,n=12,m=7):
 loft([(x,y,z+h*sin(t),w*cos(t),d*cos(t)) for t in [pi*((j+.045)/(m+.09)-.5) for j in range(m+1)]],c,n)
def sweep(points,radii,c,n=7,flat=1,ref=(0,1,0)):
 path=[V(p) for p in points]; rows=[]
 for i,p in enumerate(path):
  t=(path[min(i+1,len(path)-1)]-path[max(0,i-1)]).normalized()
  u=t.cross(V(ref))
  if u.length<.001:u=t.cross(V((1,0,0)))
  u.normalize();v=t.cross(u)
  row=[]
  for k in range(n):
   a=tau*k/n
   row.append((p+(u*cos(a)+v*sin(a)*flat)*radii[i],dye(c,.87+.13*cos(a*2))))
  rows.append(row)
 band(rows)
def line(pts,r,c,n=6):sweep(pts,[r]*len(pts),c,n)
def arc(x,y,z,rx,rz,start,end,r,c):
 line([(x+rx*cos(t),y,z+rz*sin(t)) for t in [start+(end-start)*i/18 for i in range(19)]],r,c)
skin='ffb484'; blush='ed714e'; hair='823014'; gold='e9a83c'; leather='814324'
cream='fce1b2'; teal='247383'; thread='dda359'; boot='733a22'
# Sculpted cheeks, eye recesses, nose bridge and chin in a single profile.
def sculpt(p,a,j):
 x,y,z=p
 front=max(0,cos(a))**3
 def fall(cx,cz,wx,wz):return exp(-((abs(x)-cx)/wx)**2-((z-cz)/wz)**2)*front
 cheek=fall(.36,3.78,.26,.195)
 eyes=fall(.255,3.98,.19,.135)
 nose=fall(0,3.855,.088,.091)
 y+=.086*cheek-.044*eyes+.102*nose+.038*fall(0,3.70,.29,.16)
 c=mix(skin,blush,min(.84,.93*cheek+.68*nose))
 c=mix(c,'ae5138',min(.61,.42*eyes+.30*fall(.23,4.15,.31,.115)))
 return (x,y,z),dye(c,.78+.22*front)
profile=[(3.405,.08,.127,.25),(3.435,.217,.255,.16),(3.49,.325,.35,.11),(3.57,.43,.424,.075),(3.66,.504,.474,.048),(3.735,.548,.507,.023),(3.79,.558,.529,.014),(3.83,.561,.539,.009),(3.86,.565,.544,.006),(3.9,.566,.552,0),(3.94,.569,.555,0),(4.01,.578,.553,0),(4.08,.592,.552,0),(4.16,.603,.543,0),(4.25,.608,.526,0),(4.41,.571,.49,0),(4.57,.442,.376,0),(4.69,.245,.198,0),(4.73,.067,.054,0)]
loft([(0,off,z,w,d) for z,w,d,off in profile],skin,48,sculpt)
for s in (-1,1):
 ball(s*.563,-.015,3.835,.137,.080,.169,skin)
 ball(s*.599,.052,3.831,.078,.027,.102,'df7958')
 ball(s*.582,.074,3.803,.051,.018,.064,'f59b73')
 x=s*.253
 ball(x,.475,3.965,.149,.092,.145,'fff6d6',20,10)
 ball(x-s*.009,.546,3.966,.105,.032,.116,'1f3936',18,10)
 ball(x-s*.009,.557,3.96,.091,.028,.105,'209d9e',18,9)
 ball(x-s*.009,.571,3.98,.067,.021,.085,'122332',16,8)
 ball(x-s*.028,.594,4.018,.023,.008,.026,'fffefd',10,5)
 ball(x+s*.023,.586,3.937,.01,.004,.011,'cbffff',8,4)
 sweep([(x+s*.145,.474,3.96),(x+s*.126,.502,4.04),(x+s*.073,.53,4.096),(x,.54,4.107),(x-s*.09,.542,4.077),(x-s*.135,.529,4.014)],[.004,.019,.023,.02,.013,.002],'4b221c')
 sweep([(s*.12,.565,4.196),(s*.184,.546,4.246),(s*.26,.513,4.26),(s*.345,.464,4.245),(s*.415,.422,4.19)],[.008,.029,.036,.027,.003],'632414')
 for xx,yy,zz in [(.255,.554,3.8),(.29,.531,3.771),(.327,.508,3.805),(.358,.48,3.766)]:
  ball(s*xx,yy,zz,.009,.006,.009,'ad523b',6,4)
 ball(s*.046,.682,3.814,.014,.012,.009,'9b4331',8,4)
 ball(s*.175,.574,3.687,.015,.011,.013,'b65743',8,4)
ball(0,.629,3.846,.093,.071,.059,'ee885f',18,8)
sweep([(-.18,.577,3.689),(-.125,.584,3.664),(-.06,.587,3.655),(.036,.588,3.654),(.116,.585,3.67),(.18,.58,3.701)],[.004,.01,.012,.011,.01,.003],'86372b')
sweep([(-.091,.566,3.63),(0,.574,3.628),(.081,.568,3.637)],[.001,.013,.001],'ff946f')
# Hair cap and shaped locks, shaded with lighter ridges.
# The underlayer stays within the curls. A low sphere used to protrude at the nape.
ball(0,-.065,4.30,.644,.513,.493,'70260f',32,16)
def lock(pts,w,c):
 sweep(pts,[.033,w*.82,w,w*.58,.003],c,9,.60)
 if w>.12:
  ridge=[(x,y+zoff,z+.012) for (x,y,z),zoff in zip(pts,[.02,w*.49,w*.59,w*.32,.002])]
  sweep(ridge,[.002,.011,.008,.004,.001],'c65a25',5)
# Curved, tapered tufts in two overlapping whorls. Keep cross-sections
# tangent to the head rather than switching frames near a vertical tangent.
def tuft(a,idx,upper):
 shift=.12*sin(2.42*idx)+.065*cos(3*a)
 curl=.14+.135*cos(3.7*idx)
 depth=.025*sin(1.8*idx)
 end=3.66+.22*abs(sin(a))+.09*sin(idx*2.31)+.04*cos(idx*1.2)
 if upper:
  knots=[(.105,4.772,.045),(.36,4.739,.144),(.607,4.573,.156),
         (.716,4.387,.105),(.747+depth,4.248+shift,.049),(.785+depth,4.215+shift,.003)]
 else:
  knots=[(.35,4.606,.06),(.573,4.47,.139),(.665,4.236,.147),
         (.642,4.035,.113),(.569+depth,end+.111,.060),(.539+depth,end,.004)]
 base=rng.choice(['8e3215','9b3816','843012','983514','903116'] if upper else ['782811','8b3011','853017','913515'])
 rows=[]
 for t in range(16):
  u=t/15; seg=min(4,t//3); f=u*5-seg
  def spline(k):
   x,y,z,w=[knots[max(0,min(5,seg+j))][k] for j in (-1,0,1,2)]
   return .5*((2*y)+(-x+z)*f+(2*x-5*y+4*z-w)*f*f+(-x+3*y-3*z+w)*f**3)
  r,h,width=[spline(k) for k in range(3)]
  ang=a-.17*(1-u)+shift*sin(pi*u)+curl*u**4
  row=[]
  for j in range(10):
   v=tau*j/10
   side=width*cos(v)
   radius=r+width*.63*sin(v)
   x=radius*sin(ang)+side*cos(ang)
   y=-.041+radius*.958*cos(ang)-side*sin(ang)
   tone=.72+.22*(1-u)+.19*max(0,sin(v))+.14*max(0,cos(v-1.09))**18
   row.append(((x,y,h+.34*width*sin(v)*(1-u)),dye(base,tone)))
  rows.append(row)
 band(rows)
for i in range(18):tuft(1.08+i*(tau-2.16)/17,i,False)
for i in range(14):tuft(1.04+i*(tau-2.08)/13,i+18,True)
for s in (-1,1):
 for i in range(4):
  h=4.78-.089*i
  lock([(s*.135,.06,h),(s*.36,.21,h-.014),(s*.541,.205,h-.091),(s*.668,.154,h-.175),(s*(.762+.038*sin(i)),.15,h-.183+.04*cos(i))],.126-i*.008,['a34218','883216','913714','72250e'][i])
 lock([(s*.41,.2,4.55),(s*.507,.306,4.44),(s*.562,.289,4.254),(s*.556,.254,4.059),(s*.51,.228,3.87)],.09,'7d2c10')
lock([(.195,.33,4.54),(.125,.465,4.772),(-.172,.498,4.755),(-.396,.397,4.676),(-.612,.287,4.754)],.145,'a64618')
lock([(.182,.425,4.575),(.005,.55,4.684),(-.264,.568,4.539),(-.478,.511,4.356),(-.577,.351,4.169)],.152,'983a10')
lock([(.163,.456,4.616),(.072,.562,4.615),(-.12,.613,4.465),(-.241,.60,4.364),(-.374,.519,4.294)],.114,'a94517')
lock([(.176,.487,4.599),(.13,.584,4.553),(.064,.626,4.42),(-.015,.628,4.312),(-.118,.595,4.235)],.086,'8a310e')
lock([(.166,.441,4.579),(.292,.521,4.61),(.402,.526,4.497),(.488,.427,4.35),(.544,.354,4.236)],.108,'a23e14')
lock([(.109,.095,4.633),(.136,.188,4.78),(.055,.161,4.915),(-.073,.118,4.984),(-.228,.091,5.011)],.072,'a94617')
lock([(.12,.092,4.65),(.18,.14,4.782),(.29,.12,4.86),(.374,.092,4.85),(.404,.079,4.805)],.052,'8b310f')
finish('Head',(0,0,3.44))
objects['Head'].scale=(1.10,1.04,1.035)
ball(0,0,3.345,.195,.205,.235,skin)
loft([(0,0,z,x,y) for z,x,y in [(1.795,.323,.196),(1.92,.392,.243),(2.25,.354,.222),(2.54,.346,.242),(2.82,.431,.241),(3.015,.391,.211),(3.147,.188,.134)]],cream,24)
loft([(0,0,z,x,y) for z,x,y in [(1.738,.327,.191),(1.944,.409,.264),(2.15,.394,.257),(2.41,.364,.251),(2.651,.339,.263),(2.815,.32,.256)]],teal,24)
for s in [-1,1]:
 strap=[(s*.233,.203,2.708),(s*.255,.228,2.888),(s*.302,.141,3.054),(s*.285,.008,3.103),(s*.233,-.196,2.97),(0,-.242,2.736)]
 sweep(strap,[.061]*6,'276b77',8,.39)
 ball(s*.239,.238,2.764,.045,.021,.047,leather)
 ball(s*.239,.263,2.769,.036,.018,.036,gold)
line([(-.194,.234,2.635),(-.166,.245,2.446),(0,.263,2.389),(.166,.245,2.446),(.194,.234,2.635)],.007,'bf9c5f')
for i in range(10):
 t=i*.2-1
 ball(t*.175,.26-.029*t*t,2.649,.009,.006,.004,thread,6,3)
for x in (-.159,.159):
 ball(x,.247,2.601,.012,.013,.012,gold,8,4)
# Scarf folds travel over the shoulder.
for j in range(3):
 def scarf(p,a,i):
  x,y,z=p
  return (x,y,z-.098*cos(a)+.041*sin(2*a+j)-.036*sin(a)),dye(['d1841e','f3a923','ffba2f'][j],.71+.29*sin(i*pi/3))
 z=3.11+j*.077
 loft([(0,0,z+dz,.377+k,.325+k) for dz,k in [(-.065,-.033),(-.043,.018),(.023,.025),(.074,-.034)]],gold,28,scarf)
# Belt, buckle, shoulder strap and satchel.
loft([(0,0,2.071,.413,.272),(0,0,2.246,.401,.27)],leather,28)
line([(-.103,.28,2.064),(-.103,.291,2.248),(.103,.291,2.248),(.103,.291,2.064),(-.103,.28,2.064)],.018,gold)
line([(.024,.297,2.157),(.116,.301,2.157)],.009,gold)
for s in [-1,1]:
 ball(s*.175,.252,2.16,.021,.014,.021,gold)
 ball(s*.278,.206,2.156,.03,.022,.116,'ae6433')
sweep([(.32,.107,3.078),(.235,.244,2.944),(.085,.283,2.771),(-.094,.29,2.558),(-.302,.213,2.278),(-.422,.109,2.031)],[.056]*6,leather,8,.37)
sweep([(.32,.107,3.078),(.252,-.184,3.021),(0,-.27,2.711),(-.426,-.241,2.071)],[.056]*4,leather,8,.39)
bag=[(-.459,-.056,z,w,d) for z,w,d in [(1.51,.084,.153),(1.56,.115,.215),(1.918,.122,.23),(2.055,.108,.215),(2.072,.058,.198)]]
loft(bag,leather,12)
loft([(-.479,-.054,z,.125,.23) for z in (1.861,2.004)],'a45a2b',12)
ball(-.604,-.034,1.84,.017,.052,.049,gold)
sweep([(-.433,.115,1.83),(-.522,.161,2.204)],[.056,.058],'e7c481',10)
line([(-.34,.231,2.172),(-.389,.276,1.889)],.018,leather)
for y,r,c in [(.294,.144,gold),(.313,.118,'794221'),(.326,.1,'f8dda3')]:
 ball(-.389,y,1.859,r,.024,r,c,20,6)
for i in range(4):
 a=i*pi/2+.46
 sweep([(-.389,.352,1.859),(-.389+cos(a)*.094,.355,1.859+sin(a)*.094)],[.023,.001],'183c48',5)
finish('Coat',(0,0,2.1))
for i in range(2):
 sweep([(.185,-.181,3.149),(.351,-.247,3.087),(.618,-.29,3.039-i*.085),(.834-i*.112,-.358,2.922-.148*i)],[.081,.101,.093,.071],'efa627' if i==0 else 'cb7512',8,.38)
 for j in range(5):
  a=(.831-i*.112,-.355,2.87-.148*i+j*.026)
  line([a,(a[0]+.063,a[1],a[2]-.036)],.007,gold,4)
finish('Scarf',( .185,-.181,3.149))
for sign,side in [(-1,'Left'),(1,'Right')]:
 def shape(data):return [(sign*x,y,z,w,d) for x,y,z,w,d in data]
 loft(shape([(.33,0,3.018,.062,.078),(.403,0,2.962,.136,.154),(.484,.01,2.778,.142,.166),(.559,.005,2.583,.152,.144),(.59,.042,2.501,.156,.164),(.596,.085,2.465,.14,.146),(.593,.113,2.393,.158,.156),(.568,.165,2.32,.121,.133)]),cream,16)
 loft(shape([(.572,.157,2.283,.141,.15),(.584,.127,2.319,.176,.179),(.588,.096,2.398,.171,.18),(.588,.096,2.423,.145,.164)]),'edca97',16)
 loft(shape([(.564,.154,2.369,.098,.108),(.541,.192,2.216,.097,.091),(.464,.237,2.089,.074,.073),(.458,.241,2.02,.064,.06)]),skin,12)
 ball(sign*.451,.236,2.005,.088,.083,.101,skin)
 for j in range(4):
  ball(sign*(.395+.036*j),.237,1.943+.012*abs(j-1),.027,.055,.069,skin,7,4)
 ball(sign*.391,.279,2.057,.054,.045,.089,skin)
 finish(side+'Arm',(sign*.355,0,2.956))
 # Overlap the rounded cuff at the knee so flexion never opens a seam.
 loft(shape([(.264,.019,.945,.141,.145),(.264,.02,1.038,.204,.203),(.264,.02,1.12,.202,.202),(.235,.026,1.318,.209,.212),(.211,.005,1.52,.222,.22),(.186,0,1.82,.231,.236),(.187,0,1.976,.20,.225)]),'236273',18)
 line([(sign*.47,.011,1.089),(sign*.453,.022,1.52),(sign*.401,0,1.831)],.008,'46828a')
 finish(side+'Leg',(sign*.19,0,1.88))
 loft(shape([(.319,0,.639,.177,.182),(.321,0,.702,.194,.181),(.3,.012,.83,.228,.21),(.296,.013,.905,.197,.181),(.28,.014,.97,.223,.197),(.264,.02,1.067,.207,.204),(.264,.017,1.163,.173,.17),(.264,0,1.21,.097,.093)]),'236273',18)
 line([(sign*.538,.013,.767),(sign*.47,.011,1.09)],.008,'46828a')
 loft(shape([(.315,0,.625,.215,.2),(.315,0,.656,.237,.218),(.315,0,.772,.234,.215),(.315,0,.798,.207,.185)]),'cdaa76',18)
 loft(shape([(.318,0,.41,.132,.129),(.318,0,.681,.157,.183)]),cream,16)
 finish(side+'Shin',(sign*.264,0,1.07))
 x=sign*.324
 loft([(x,0,.12,.179,.217),(x,0,.331,.167,.179),(x,0,.463,.153,.17),(x,0,.541,.174,.178)],boot,16)
 ball(x+sign*.022,.11,.191,.201,.306,.149,'874420',18,8)
 loft([(x+sign*.031,.113,z,w,d) for z,w,d in [(0,.19,.289),(.022,.211,.312),(.086,.213,.31),(.106,.196,.293)]],'43271e',18)
 for j in range(3):
  for k in (-1,1):
   line([(x+.083*k,.212-j*.018,.287+j*.064),(x-.083*k,.192-j*.018,.344+j*.064)],.009,'d89d58',5)
 finish(side+'Boot',(sign*.324,0,.23))
# Independent local origins for the distance-driven poses in Godot.
bpy.ops.wm.save_as_mainfile(filepath=str(root/'Scout.blend'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(root.parents[1]/'godot'/'ScoutCute.glb'),export_format='GLB',export_vertex_color='ACTIVE',export_materials='EXPORT',export_animations=False)
if 'preview' in sys.argv:
 scene.render.engine='CYCLES';scene.cycles.samples=12
 scene.cycles.use_denoising=False
 scene.render.resolution_x=480;scene.render.resolution_y=650;scene.render.resolution_percentage=100
 scene.world=bpy.data.worlds.new('Studio');scene.world.color=(.29,.34,.39)
 def aim(o):o.rotation_euler=(V((0,0,2.5))-o.location).to_track_quat('-Z','Y').to_euler()
 bpy.ops.object.camera_add(location=(2.8,-13,3.6));cam=bpy.context.object;aim(cam);cam.data.type='ORTHO';cam.data.ortho_scale=5.65;scene.camera=cam
 for pos,energy,size in [((-4,-6,8),492,4),((4,-3,4),185,3),((2,3,6),460,2)]:
  bpy.ops.object.light_add(type='AREA',location=pos);lamp=bpy.context.object;aim(lamp);lamp.data.energy=energy;lamp.data.shape='DISK';lamp.data.size=size
 scene.view_settings.view_transform='Standard'
 scene.render.filepath='/tmp/scout.png';bpy.ops.render.render(write_still=True)
