"""Export a manually edited r4 .blend in a separate Blender process. No regeneration."""
from pathlib import Path
import bpy, sys
names={'Head','Coat','Scarf'}|{side+part for side in ('Left','Right') for part in ('Arm','Leg','Shin','Boot')}
objects={obj.name:obj for obj in bpy.context.scene.objects if obj.type=='MESH'}
if names!=objects.keys():
    raise ValueError('Unexpected or missing parts: '+str(names.symmetric_difference(objects)))
for obj in objects.values():
    if obj.parent or obj.rotation_euler.to_matrix().to_quaternion().angle>1e-5:
        raise ValueError(obj.name+' requires an unparented, unrotated local pivot')
    color=obj.data.color_attributes.active_color
    if not color or color.name!='Paint':
        raise ValueError(obj.name+' needs the active Paint color attribute')
path=Path(sys.argv[sys.argv.index('--')+1]).resolve()
if path.suffix.lower()!='.glb':
    raise ValueError('Specify a GLB filename after --')
result=bpy.ops.export_scene.gltf(filepath=str(path),export_format='GLB',export_vertex_color='ACTIVE',export_materials='EXPORT',export_animations=False)
if 'FINISHED' not in result:
    raise RuntimeError(str(result))
