"""Render a curling sheet of water in the locked encounter camera.
blender -b -t 8 -P breaker.py -- PLATE_DIR OUTPUT_DIR [first last]
Frames are numbered from zero at 30 fps.
"""
from pathlib import Path
import sys,math,shutil
import bpy
import numpy as np
from mathutils import Vector
args=sys.argv[sys.argv.index('--')+1:]
plates,out=map(Path,args[:2]);out.mkdir(exist_ok=True,parents=True)
first,last=map(int,args[2:4]) if len(args)>2 else (0,149)
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene;sc.render.engine='CYCLES';sc.cycles.samples=28
sc.cycles.max_bounces=5;sc.cycles.transmission_bounces=4;sc.cycles.use_denoising=False
sc.render.use_persistent_data=True;sc.render.resolution_percentage=100
sc.render.resolution_x=768;sc.render.resolution_y=432;sc.render.image_settings.color_mode='RGB'
sc.view_settings.view_transform='Standard'
def clamp(x):return np.clip(x,0,1)
def ease(a,b,x):
    u=clamp((x-a)/(b-a));return u*u*(3-2*u)
def mesh(name,vert,faces):
    m=bpy.data.meshes.new(name);m.from_pydata(vert,[],faces);m.update()
    o=bpy.data.objects.new(name,m);sc.collection.objects.link(o);return o
def material(name):
    m=bpy.data.materials.new(name);m.use_nodes=True;return m,m.node_tree.nodes,m.node_tree.links
angle=.22
up=Vector((0,math.sin(angle),math.cos(angle)))
forward=Vector((0,math.cos(angle),-math.sin(angle)))
focus=Vector((0,0,1.41))
bpy.ops.object.camera_add(location=focus-forward*10)
cam=bpy.context.object;cam.rotation_euler=forward.to_track_quat('-Z','Y').to_euler()
cam.data.type='ORTHO';cam.data.ortho_scale=7.68;sc.camera=cam
# A room plate behind the transparent sheet is seen through the curved
# dielectric interface. The world supplies off-camera reflections.
center=focus+forward*2.85
pts=[tuple(center+Vector((x,0,0))+up*y) for x,y in [(-3.84,-2.16),(3.84,-2.16),(3.84,2.16),(-3.84,2.16)]]
back=mesh('Room plate',pts,[(0,1,2,3)])
uv=back.data.uv_layers.new()
for i,coord in enumerate([(0,0),(1,0),(1,1),(0,1)]):uv.data[i].uv=coord
m,n,l=material('Painted room');tex=n.new('ShaderNodeTexImage')
tex.image=bpy.data.images.load(str(plates/'plate-000.png'));tex.image.source='SEQUENCE'
tex.image_user.frame_duration=150;tex.image_user.frame_start=1;tex.image_user.use_auto_refresh=True
em=n.new('ShaderNodeEmission');l.new(tex.outputs[0],em.inputs[0]);l.new(em.outputs[0],n.get('Material Output').inputs[0]);back.data.materials.append(m)
back.visible_glossy=False
sc.world=bpy.data.worlds.new('Cistern');sc.world.use_nodes=True;n=sc.world.node_tree.nodes;l=sc.world.node_tree.links
env=n.new('ShaderNodeTexEnvironment');env.image=bpy.data.images.load(str(Path(__file__).resolve().parents[2]/'media/cistern-waterworks.webp'))
l.new(env.outputs[0],n['Background'].inputs[0]);n['Background'].inputs[1].default_value=1.6
def strip(pos,energy,color,size):
    d=bpy.data.lights.new('Window reflection','AREA');d.shape='RECTANGLE';d.size=size;d.size_y=.25*size;d.energy=energy;d.color=color
    o=bpy.data.objects.new(d.name,d);sc.collection.objects.link(o);o.location=pos
    o.rotation_euler=(Vector((1,0,.8))-o.location).to_track_quat('-Z','Y').to_euler()
strip((-3,-1,5),220,(.66,.88,1),4);strip((4,1.6,3.6),270,(.80,.97,1),3)
def noise(nodes,scale):
    tex=nodes.new('ShaderNodeTexNoise');tex.inputs['Scale'].default_value=scale;tex.inputs['Detail'].default_value=3;return tex
def op(n,l,mode,a,b):
    f=n.new('ShaderNodeMath');f.operation=mode
    for i,v in enumerate((a,b)):
        if isinstance(v,(int,float)):f.inputs[i].default_value=v
        else:l.new(v,f.inputs[i])
    return f.outputs[0]
water,n,l=material('Water, surface and entrained foam')
bs=n['Principled BSDF'];bs.inputs['Base Color'].default_value=(.69,.93,.94,1);bs.inputs['IOR'].default_value=1.333
bs.inputs['Emission Color'].default_value=(.018,.155,.165,1);bs.inputs['Emission Strength'].default_value=.46
bs.inputs['Roughness'].default_value=.046;bs.inputs['Transmission Weight'].default_value=.98
coord=n.new('ShaderNodeTexCoord')
ripple=noise(n,18);l.new(coord.outputs['Object'],ripple.inputs[0])
bump=n.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.22;bump.inputs['Distance'].default_value=.026;l.new(ripple.outputs[0],bump.inputs['Height']);l.new(bump.outputs[0],bs.inputs['Normal'])
foam=n.new('ShaderNodeBsdfPrincipled');foam.inputs['Base Color'].default_value=(.70,.86,.87,1);foam.inputs['Roughness'].default_value=.38
foam.inputs['Emission Color'].default_value=(.12,.18,.19,1);foam.inputs['Emission Strength'].default_value=1.0
attr=n.new('ShaderNodeAttribute');attr.attribute_name='aeration'
pockets=noise(n,38);l.new(coord.outputs['Object'],pockets.inputs[0])
mask=op(n,l,'MULTIPLY',op(n,l,'SUBTRACT',op(n,l,'ADD',attr.outputs['Fac'],pockets.outputs[0]),1.00),5.0)
mix=n.new('ShaderNodeMixShader');l.new(mask,mix.inputs[0]);l.new(bs.outputs[0],mix.inputs[1]);l.new(foam.outputs[0],mix.inputs[2]);l.new(mix.outputs[0],n['Material Output'].inputs['Surface'])
absorb=n.new('ShaderNodeVolumeAbsorption');absorb.inputs[0].default_value=(.24,.80,.83,1);absorb.inputs[1].default_value=.32;l.new(absorb.outputs[0],n['Material Output'].inputs['Volume'])
# Cross-section runs along the back, around the lip, down the hollow and
# under the base. Animate the lip independently of the swell and wash.
profile=np.array([(-1.38,.01),(-1,.12),(-.65,.4),(-.32,.73),(-.08,.95),(.14,1.04),(.44,1.02),(.59,.89),(.63,.71),(.54,.65),(.43,.78),(.25,.78),(.12,.58),(.15,.33),(.27,.16),(.66,.05),(.94,.014),(.42,-.055),(-.60,-.045)])
k=len(profile);steps=5;nu=k*steps;nv=47
p=np.arange(nu)/steps;i=p.astype(int);s=(p-i)[:,None]
a,b,c,d=[profile[(i+j)%k] for j in (-1,0,1,2)]
section=.5*((2*b)+(-a+c)*s+(2*a-5*b+4*c-d)*s*s+(-a+3*b-3*c+d)*s**3)
U,V=section.T;D=np.linspace(-1,1,nv)[:,None]
ids=np.arange(nu)[None,:]
faces=[(j*nu+i,j*nu+(i+1)%nu,(j+1)*nu+(i+1)%nu,(j+1)*nu+i) for j in range(nv-1) for i in range(nu)]
faces += [tuple(reversed(range(nu))),tuple(range((nv-1)*nu,nv*nu))]
sheet=mesh('Plunging breaker',np.zeros((nu*nv,3)).tolist(),faces)
sheet.data.materials.append(water)
for f in sheet.data.polygons:f.use_smooth=True
aer=sheet.data.attributes.new('aeration','FLOAT','POINT')
def sheet_state(t):
    swell=ease(1.07,2.48,t);impact=ease(2.49,3.23,t);drain=ease(2.96,4.42,t)
    travel=ease(1.18,3.15,t);cx=-.38+1.94*travel
    lip=np.exp(-((ids-8.1*steps)/(2.1*steps))**2)
    taper=(1-np.abs(D)**4)**.80;band=(.67+.33*np.cos(D*2.1+t*1.6))
    h=(.02+1.63*swell)*(1-.975*drain)
    width=(.10+1.48*swell)*(1+.62*drain)
    y=(.21+.65*swell+.47*drain)*D +.10*np.sin(U*2.4+t)
    jiggle=np.sin(14*D+5*U+t*4)*np.cos(8*D-7*U+t*3)
    x=cx+width*(U+.13*D+.09*jiggle*V+.41*lip*impact)*( .22+.78*taper )
    z=(V*(.83+.17*band)-.64*impact*lip)*h*taper
    z+=.047*jiggle*V*swell*taper+.014*np.sin(U*17+t*4)*swell*taper
    foaminess=(.77*ease(.56,.96,V)+.28*impact*lip+.67*drain)*( .70+.30*jiggle )*taper
    xyz=np.stack((x,np.broadcast_to(y,x.shape),z),axis=-1).astype('f')
    sheet.data.vertices.foreach_set('co',xyz.ravel());aer.data.foreach_set('value',np.float32(foaminess).ravel());sheet.data.update()
# Instanced droplets share geometry. Spray bursts forward from the lip,
# while a second population follows the bell impact and falls back into the wake.
bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1,radius=1)
template=bpy.context.object;template.hide_render=True
dropmat,n,l=material('Aerated spray');bs=n['Principled BSDF'];bs.inputs['Base Color'].default_value=(.55,.82,.84,1);bs.inputs['Transmission Weight'].default_value=.52;bs.inputs['Roughness'].default_value=.15;bs.inputs['IOR'].default_value=1.333
template.data.materials.append(dropmat)
rng=np.random.default_rng(61);spray=[]
for j in range(370):
    o=bpy.data.objects.new('Droplet',template.data);sc.collection.objects.link(o)
    birth=rng.uniform(1.97,3.52);q=float(ease(1.07,2.48,birth));depth=rng.uniform(-.83,.87)
    contact=birth>2.65
    start=np.array([1.75 if contact else -.38+1.94*ease(1.18,3.15,birth)+.32*q,depth,.69 if contact else (1.14+.20*rng.random())*q*(1-depth**2)])
    velocity=np.array([rng.uniform(-.75,2.0) if contact else rng.uniform(.32,1.62),rng.uniform(-1.4,1.2),rng.uniform(.35,2.45)])
    r=rng.uniform(.010,.032)*(1.28 if contact else 1)
    spray.append((o,birth,start,velocity,r))
for frame in range(first,last+1):
    t=frame/30
    if t<=1.07 or t>=4.48:
        shutil.copyfile(plates/f'plate-{frame:03}.png',out/f'{frame:03}.png');continue
    sc.frame_set(frame+1);sheet_state(t)
    for o,birth,origin,speed,r in spray:
        age=t-birth;pos=origin+speed*age;pos[2]-=3.7*age**2
        o.hide_render=bool(age<0 or pos[2]<0)
        if not o.hide_render:
            o.location=pos;o.scale=(r,r*.84,r*(1.05+abs(speed[2]-7.4*age)*.38))
    sc.render.filepath=str(out/f'{frame:03}.png');bpy.ops.render.render(write_still=True)
