extends SceneTree
func _initialize():
 for id in ["scout","trails"]:
  if not FileAccess.file_exists("res://"+id+".res"):continue
  var mesh=load("res://"+id+".res")
  assert(ResourceSaver.save(mesh,"res://"+id+".tres")==OK)
 quit()
