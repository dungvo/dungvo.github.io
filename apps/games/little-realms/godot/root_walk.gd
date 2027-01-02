extends RefCounted
const MOUTH=-1.32
const EXIT=-6.4
const WALL=.96
const RADIUS=.29
const GATE=.46
const PORCH=2.45

static func width_at(z):
 return minf(WALL-RADIUS,GATE+maxf(MOUTH-z,0.)*.12)

static func allows(q):
 return abs(q.x)<=width_at(q.y)+.00001

static func build(art,parent):
 # Only carve the old exterior batches. Keep traveller, lining and lights intact.
 for k in [0,2]:
  art.mats[k].set_shader_parameter("bore",WALL+.055)
  art.mats.erase(k)
 var up=Vector3.UP
 var right=Vector3.RIGHT
 for j in 24:
  var z=-1.83-.25*j
  var p=Vector3(0,.116,z)
  var a=p-right*WALL
  var b=p+right*WALL
  var dz=Vector3.FORWARD*.25
  var clay=art.tint(0xc18a57,.87+.08*cos(j*.7))
  art.face(a,b,b+dz,a+dz,up,up,up,up,clay,clay,clay,clay)
  for i in 20:
   var t=i*PI/20.
   var u=(i+1)*PI/20.
   a=p+Vector3(WALL*cos(t),1.92*sin(t)-.045,0)
   b=p+Vector3(WALL*cos(u),1.92*sin(u)-.045,0)
   var n=Vector3(-cos(t),-sin(t),0)
   var bark=art.tint(0xa55838,.78+.16*sin(i*5.31+j*.43))
   art.face(a,b,b+dz,a+dz,n,n,n,n,bark,bark,bark,bark)
  if j%4==1:
   var arch=[]
   var widths=[]
   for i in 19:
    var t=i*PI/18.
    arch.append(p+Vector3(WALL*cos(t),1.9*sin(t),.078*sin(4.*t+j)))
    widths.append(.071+.016*sin(t*7.+j))
   art.tube(arch,widths,0x90462e,8,.1)
  for side in [-1,1]:
   var at=p+right*side*(.82+.04*cos(j))
   art.oval(at,Vector3(.16,.085,.21),0x43765a,6,3)
   if j%3==1:
    art.tube([at,at+up*.24],[.032,.018],0xffd596,5)
    art.leaf(at,Vector3(-side*.17,.19,.12),.067,0x69ba85)
 art.flush(parent,4)
 art.oval(Vector3(0,.76,-7.55),Vector3(1.15,1.54,.24),0xb4f8dc,20,12)
 # Fern silhouettes and the sunlit upper lip give depth to the far opening.
 for side in [-1,1]:
  for i in 8:
   var base=Vector3(side*(.61+.025*i),.19+i*.185,-7.02)
   art.leaf(base,Vector3(-side*(.24+.13*sin(i*3.)),.36,.085),.092,0x479b77 if i%2 else 0x77ba64)
 art.flush(parent,2)
 var bulbs=[]
 for j in 15:
  var z=-1.65-j*.355
  var side=1 if j%2 else -1
  var foot=Vector3(.087*side,.145,z)
  art.oval(foot,Vector3(.045,.009,.069),0xffdc7b,7,3)
  art.oval(foot+Vector3.FORWARD*.084,Vector3(.042,.009,.023),0xffefad,6,3)
  if j%3==2:
   for k in [-1,1]:
    var at=Vector3(k*.81,.35,z-.115)
    art.oval(at,Vector3(.108,.067,.104),0xffc66a if j<7 else 0x92fff0)
    bulbs.append(at)
 var path=art.flush(parent,2)
 for at in bulbs:parent.glow(path,at,.74)
 for j in 48:
  art.oval(Vector3(.72*sin(j*1.57+.6),.32+fmod(j*.333,1.21),-2.-j*.10),Vector3.ONE*(.006+.007*abs(sin(j))),0xffefa4,4,3)
 var dust=art.flush(parent,2)
 return [path,dust]
