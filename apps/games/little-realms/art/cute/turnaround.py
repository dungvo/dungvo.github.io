"""Offline review only. Run blender -b Scout.blend -P turnaround.py."""
import bpy, math
from pathlib import Path
from mathutils import Vector
sc=bpy.context.scene
sc.render.engine='CYCLES'
sc.cycles.samples=12
sc.cycles.use_denoising=False
sc.render.resolution_x=1180
sc.render.resolution_y=650
sc.render.resolution_percentage=100
sc.view_settings.view_transform='Standard'
sc.world=bpy.data.worlds.new('Soft fill')
sc.world.color=(.29,.34,.39)
sc.render.film_transparent=True
sc.use_nodes=True
nodes=sc.node_tree.nodes
nodes.clear()
layers=nodes.new('CompositorNodeRLayers')
over=nodes.new('CompositorNodeAlphaOver')
over.inputs[1].default_value=(.93,.94,.9,1)
out=nodes.new('CompositorNodeComposite')
sc.node_tree.links.new(layers.outputs['Image'],over.inputs[2])
sc.node_tree.links.new(over.outputs[0],out.inputs[0])
parts=[o for o in sc.objects if o.type=='MESH']
for i,ang in enumerate((-.13,math.pi/2,math.pi+.16)):
 pivot=bpy.data.objects.new('View',None)
 sc.collection.objects.link(pivot)
 for o in parts:
  child=o if i==0 else o.copy()
  if i>0:sc.collection.objects.link(child)
  child.parent=pivot
 pivot.location.x=(i-1)*3.23
 pivot.rotation_euler.z=ang
def aim(o):o.rotation_euler=(Vector((0,0,2.5))-o.location).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.camera_add(location=(0,-16,3.42))
cam=bpy.context.object
aim(cam)
cam.data.type='ORTHO'
cam.data.ortho_scale=10.25
sc.camera=cam
for p,e,size in [((-5,-7,9),650,6),((5,-5,6),420,5),((1,3,8),840,4)]:
 bpy.ops.object.light_add(type='AREA',location=p)
 o=bpy.context.object
 aim(o)
 o.data.energy=e
 o.data.size=size
sc.render.filepath=str(Path(__file__).resolve().parent/'turnaround.jpg')
sc.render.image_settings.file_format='JPEG'
sc.render.image_settings.quality=94
bpy.ops.render.render(write_still=True)
