extends SceneTree
func _initialize():
 for id in ["scout","trails"]:
  var mesh=load("res://"+id+".res")
  assert(ResourceSaver.save(mesh,"res://"+id+".tres")==OK)
 quit()
