"""blender -b -t 8 -P stage.py -- moon /tmp/moon (also cinder, tide)."""
import bpy, math, sys, json, random
import numpy as np
from pathlib import Path
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
from math import pi,sin,cos,exp
kind, dest=sys.argv[sys.argv.index('--')+1:][:2]
out=Path(dest);out.mkdir(exist_ok=True,parents=True)
media=Path(__file__).resolve().parents[2]/'media'
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene;sc.render.engine='CYCLES';sc.cycles.samples=20;sc.cycles.use_denoising=False;sc.cycles.max_bounces=3
sc.render.resolution_x=704;sc.render.resolution_y=396;sc.render.resolution_percentage=100;sc.render.film_transparent=True
sc.render.use_persistent_data=True;sc.render.image_settings.color_mode='RGBA';sc.view_settings.view_transform='AgX'
sc.world=bpy.data.worlds.new('Room reflections');sc.world.use_nodes=True
world=sc.world.node_tree
env=world.nodes.new('ShaderNodeTexEnvironment');env.image=bpy.data.images.load(str(media/('cistern-waterworks.webp' if kind=='tide' else 'forge-interior.webp')))
world.links.new(env.outputs[0],world.nodes['Background'].inputs[0])
def mat(name,col,metal,rough,secondary=None):
    m=bpy.data.materials.new(name);m.use_nodes=True;n=m.node_tree.nodes;l=m.node_tree.links
    s=n['Principled BSDF'];s.inputs['Base Color'].default_value=(*col,1);s.inputs['Metallic'].default_value=metal;s.inputs['Roughness'].default_value=rough
    if secondary:
        noise=n.new('ShaderNodeTexNoise');noise.inputs['Scale'].default_value=5.5
        ramp=n.new('ShaderNodeValToRGB');a,b=ramp.color_ramp.elements;a.position=.26;a.color=(*secondary,1);b.position=.68;b.color=(*col,1)
        l.new(noise.outputs[0],ramp.inputs[0]);l.new(ramp.outputs[0],s.inputs['Base Color'])
        fine=n.new('ShaderNodeTexNoise');fine.inputs['Scale'].default_value=150
        bump=n.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.11;bump.inputs['Distance'].default_value=.009
        l.new(fine.outputs[0],bump.inputs['Height']);l.new(bump.outputs[0],s.inputs['Normal'])
    return m
def mesh(name,pts,faces,m,parent=None,smooth=False):
    data=bpy.data.meshes.new(name);data.from_pydata(pts,[],faces);data.update()
    o=bpy.data.objects.new(name,data);sc.collection.objects.link(o);o.parent=parent;data.materials.append(m)
    if smooth:
        for p in data.polygons:p.use_smooth=True
    return o
def group(name):
    o=bpy.data.objects.new(name,None);sc.collection.objects.link(o);return o
def spun(name,rings,m,parent=None,n=72):
    pts=[(r*cos(j*2*pi/n),r*sin(j*2*pi/n),z) for z,r in rings for j in range(n)]
    fs=[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(len(rings)-1) for j in range(n)]
    return mesh(name,pts,fs,m,parent,True)
def bead(name,loc,r,scale,m,parent=None):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=10,radius=r)
    o=bpy.context.object;o.name=name;o.parent=parent;o.location=loc;o.scale=scale;o.data.materials.append(m)
    for p in o.data.polygons:p.use_smooth=True
    return o
def wire(name,pts,r,m,parent):
    data=bpy.data.curves.new(name,'CURVE');data.dimensions='3D';data.bevel_depth=r;data.bevel_resolution=2
    s=data.splines.new('POLY');s.points.add(len(pts)-1)
    for v,pt in zip(s.points,pts):v.co=(*pt,1)
    o=bpy.data.objects.new(name,data);sc.collection.objects.link(o);data.materials.append(m);o.parent=parent
steel=mat('Tempered spine',(.47,.56,.60),.92,.22,(.16,.23,.26))
edge=mat('Polished bevel',(.82,.86,.89),.96,.14)
gold=mat('Chased brass',(.69,.38,.12),.82,.25,(.23,.11,.034))
bronze=mat('Cast bronze and patina',(.46,.25,.10),.79,.28,(.041,.10,.088))
grip=mat('Oiled leather',(.064,.029,.019),.02,.58,(.023,.014,.011))
def weapon(short):
    root=group('Moon blade' if short else 'Long sword');verts=[];faces=[]
    for i in range(45):
        u=i/44;z=.70*u*u-.14*sin(pi*u) if short else .13*u*u
        w=(.13+.14*sin(pi*u))*max(.003,1-u)**.63 if short else (.17+.018*sin(4*u))*max(.005,min(1,(1-u)/.24))**.8
        for side,depth in [(-1,0),(-.70,-.042),(0,-.087),(.70,-.042),(1,0),(0,.069)]:
            verts.append((u*(1.65 if short else 3.7),depth*(1-.8*u),z+side*w))
    for i in range(44):
        for j in range(6):faces.append((6*i+j,6*i+(j+1)%6,6*i+6+(j+1)%6,6*i+6+j))
    o=mesh('Ground facets',verts,faces,steel,root);o.data.materials.append(edge)
    for i,f in enumerate(o.data.polygons):f.material_index=int(i%6 in (0,3))
    for sign in (-1,1):
        wire('Swept guard',[(.23*u*u-.06,-.01,sign*u*(.28 if short else .46)) for u in np.linspace(0,1,16)],.044,gold,root)
    h=spun('Leather wrap',[(-.66,.05),(-.58,.088),(-.39,.073),(-.08,.095),(0,.08)],grip,root,32);h.rotation_euler.y=pi/2
    for i in range(10):
        z=-.62+i*.063;h=spun('Binding',[(z,.087),(z+.012,.092),(z+.022,.086)],gold if i in (0,9) else grip,root,32);h.rotation_euler.y=pi/2
    bead('Pommel',(-.67,0,0),.12,(1,.8,1),gold,root);bead('Guard boss',(-.03,-.035,0),.12,(1.1,.75,1),gold,root)
    return root
def aim(o,at):o.rotation_euler=(Vector(at)-o.location).to_track_quat('-Z','Y').to_euler()
def light(pos,col,power,size):
    d=bpy.data.lights.new('Strip light','AREA');d.energy=power;d.color=col;d.shape='RECTANGLE';d.size=size;d.size_y=size*.38
    o=bpy.data.objects.new('Strip',d);sc.collection.objects.link(o);o.location=pos;aim(o,(0,0,1.3));return d
light((-2,-4,5),(.77,.87,1),430,5);light((3,.6,3),(1,.55,.26),630,3);light((-3,2,3),(.68,.85,1),820,3.5)
bounce=light((.3,-1,1.7),(1,.26,.045),0,1.3)
bpy.ops.object.camera_add(location=(0,-8.3,3));cam=bpy.context.object;aim(cam,(0,0,1.15));sc.camera=cam;cam.data.type='ORTHO';cam.data.ortho_scale=6.5
if kind=='moon':
    bell=group('Bell');bell.location=(.94,0,.69)
    profile=[(0,.91),(.055,1),(.105,1.02),(.16,.99),(.27,.86),(.46,.77),(.82,.65),(1.2,.58),(1.47,.54),(1.61,.49),(1.70,.36),(1.75,.04)]
    spun('Cast body',profile,bronze,bell,112)
    for z,r in [(.11,1.015),(.21,.925),(.38,.808),(.87,.646),(1.09,.608),(1.49,.543)]:
        spun('Raised lip',[(z-.018,r),(z-.009,r+.017),(z+.009,r+.017),(z+.018,r)],gold,bell)
    for j in range(22):
        a=2*pi*j/22;pts=[]
        for u in np.linspace(0,1,17):
            z=.42+.40*sin(pi*u);r=.784-.34*(z-.42);pts.append((r*cos(a+.24*u),r*sin(a+.24*u),z))
        wire('Cast fluting',pts,.013,gold,bell);bead('Rivet',(.586*cos(a),.586*sin(a),1.15),.037,(1,1,1),gold,bell)
    bead('Clapper',(0,0,-.12),.19,(.95,.95,1.4),bronze,bell)
    for j in range(4):wire('Chain',[(.085*cos(a),.07*cos(a)*(j%2),1.80+j*.22+.15*sin(a)) for a in np.linspace(0,2*pi,36)],.032,bronze,bell)
    blades=[weapon(True) for _ in range(3)]
    for o in blades:o.scale=(.73,)*3
else:sword=weapon(False)
if kind=='tide':
    water=mat('Water',(.22,.59,.62),.04,.075);s=water.node_tree.nodes['Principled BSDF'];s.inputs['Transmission Weight'].default_value=.84;s.inputs['IOR'].default_value=1.333
    nx,ny=151,107;gy,gx=np.mgrid[-3:4:complex(ny),-5:5:complex(nx)]
    xyz=np.stack((gx,gy,np.zeros_like(gx)),axis=-1).astype('f')
    fs=[(j*nx+i,j*nx+i+1,(j+1)*nx+i+1,(j+1)*nx+i) for j in range(ny-1) for i in range(nx-1)]
    surface=mesh('Water sheet',xyz.reshape(-1,3).tolist(),fs,water,smooth=True)
    rng=random.Random(19);drops=[]
    for j in range(46):
        o=bead('Droplet',(0,0,0),rng.uniform(.013,.048),(1,1,1.55),water)
        drops.append((o,rng.uniform(0,2*pi),rng.uniform(.7,2.7),rng.uniform(0,.18),rng.uniform(-.24,.24)))
    cam.location=(.15,-7,3.05);aim(cam,(0,0,.8));cam.data.ortho_scale=5.4
def position(t):
    ang=t*pi/2
    if kind=='cinder':
        sword.location=(-1.90+.30*sin(ang),-.1,1.2+.13*sin(ang));sword.rotation_euler=(.42+.76*sin(ang),-.13-.20*sin(ang),.18*cos(ang))
        bounce.energy=80+85*sin(ang/2)**2+16*sin(29*t)
    elif kind=='moon':
        for j,o in enumerate(blades):
            a=t*1.55+j*2*pi/3;home=Vector((-2.06+.44*cos(a),.78*sin(a),1.41+.72*sin(a)))
            u=max(0,min(1,(t-.62-j*.57)/1.38));hit=sin(pi*u)**2
            o.location=home.lerp(Vector((-.96,-.38,1.18+.14*j)),hit);o.location.z+=.66*sin(2*pi*u)*hit
            o.rotation_euler=(.65*sin(a+.3),-.35*cos(a)-.30*sin(2*pi*u),.43*sin(a))
        kicks=[max(0,t-1.31-j*.57) for j in range(3)]
        bell.rotation_euler.y=sum(.08*sin(k*19)*exp(-4*k) for k in kicks)
    else:
        swing=exp(-((t-1.65)/.59)**2);sword.location=(-1.94+.24*sin(ang),-.2,1.69-.58*swing);sword.rotation_euler=(.4+.28*sin(ang),.16+.27*swing,.13)
        age=t-1.52;r=np.hypot(gx-.82,(gy+.12)*1.12)
        w=.016*np.sin(5*gy+3*gx+1.4*t)+.009*np.sin(9*gy-2*gx-t)
        if age>0:
            w+=.13*np.sin(14*(r-age*1.8))*np.exp(-((r-age*1.8)/.48)**2)*exp(-age*.78)
            w+=.41*np.exp(-((r-age*.83)/.16)**2)*exp(-age*2.4)*(1+.26*np.sin(np.arctan2(gy+.12,gx-.82)*9))
        xyz[:,:,2]=w;surface.data.vertices.foreach_set('co',xyz.ravel());surface.data.update()
        for o,a,v,d,offset in drops:
            k=age-d;z=k*v*2.3-5*k*k;o.hide_render=k<0 or z<0;o.location=(.82+offset+cos(a)*v*k,-.12+sin(a)*v*k,max(0,z))
def project(o,v):
    p=world_to_camera_view(sc,cam,o.matrix_world@Vector(v));return [p.x*704,(1-p.y)*396]
def render_props():
    # Use the actual close-up meshes for the room-scale choreography.
    def visible(root, show):
        for part in root.children_recursive:part.hide_render=not show
    for blade in blades:visible(blade,False)
    bell.location=(0,0,.15);cam.location=(0,-8,2.5);aim(cam,(0,0,1.12));cam.data.ortho_scale=4.9
    sc.render.filepath=str(out/'bell.png');bpy.ops.render.render(write_still=True)
    if '--duel' in sys.argv:
        for part in bell.children_recursive:
            if part.name.startswith(('Chain','Clapper')):part.hide_render=True
        sc.render.filepath=str(out/'shell.png');bpy.ops.render.render(write_still=True)
        visible(bell,False);bpy.data.objects['Clapper'].hide_render=False
        sc.render.filepath=str(out/'clapper.png');bpy.ops.render.render(write_still=True)
    visible(bell,False);visible(blades[0],True)
    o=blades[0];o.scale=(1,1,1);o.location=(-.45,0,1)
    for i in range(16):
        o.rotation_euler=(.85*sin(i*pi/8),-.12,.35*cos(i*pi/8))
        sc.render.filepath=str(out/f'blade-{i:02}.png');bpy.ops.render.render(write_still=True)
if '--props' in sys.argv:
    render_props()
for frame in range(0 if '--props' in sys.argv else 120):
    position(frame/30);bpy.context.view_layer.update()
    anchors=[project(o,(1.65,0,.68)) for o in blades] if kind=='moon' else [project(sword,(3.7*u,-.085,.13*u*u)) for u in (0,.20,.55,1)]
    (out/f'{frame:03}.json').write_text(json.dumps(anchors))
    sc.render.filepath=str(out/f'{frame:03}.png');bpy.ops.render.render(write_still=True)
