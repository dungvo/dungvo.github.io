extends SceneTree
# Convert the shared geometry once. Run only when changing art.
func _initialize():
 var file = FileAccess.open("res://source.bin",FileAccess.READ)
 assert(file != null)
 var catalog = MeshLibrary.new()
 for id in file.get_32():
  var key = file.get_buffer(file.get_32()).get_string_from_utf8()
  var count = file.get_32()
  var size_i = file.get_32()
  var raw = file.get_buffer(count*48).to_float32_array()
  var idx = file.get_buffer(size_i*4).to_int32_array()
  var verts = PackedVector3Array()
  var normals = PackedVector3Array()
  var colors = PackedColorArray()
  for k in count:
   var i = k*12
   verts.append(Vector3(raw[i],raw[i+1],raw[i+2]))
   normals.append(Vector3(raw[i+3],raw[i+4],raw[i+5]).normalized())
   colors.append(Color(raw[i+6],raw[i+7],raw[i+8]))
  var data = []
  data.resize(Mesh.ARRAY_MAX)
  data[Mesh.ARRAY_VERTEX]=verts
  data[Mesh.ARRAY_NORMAL]=normals
  data[Mesh.ARRAY_COLOR]=colors
  data[Mesh.ARRAY_INDEX]=idx
  var mesh=ArrayMesh.new()
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
  var material=StandardMaterial3D.new()
  material.vertex_color_use_as_albedo=true
  material.vertex_color_is_srgb=true
  material.cull_mode=BaseMaterial3D.CULL_DISABLED
  material.roughness=0.83
  mesh.surface_set_material(0,material)
  catalog.create_item(id)
  catalog.set_item_name(id,key)
  catalog.set_item_mesh(id,mesh)
 assert(ResourceSaver.save(catalog,"res://trails.res" if "--trails" in OS.get_cmdline_user_args() else "res://scout.res",ResourceSaver.FLAG_COMPRESS)==OK)
 print("Baked ",catalog.get_item_list().size()," meshes")
 quit()
