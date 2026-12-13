extends RefCounted
const DUEL = preload("res://assets/duel.webp")
const FACES = preload("res://assets/faces.webp")
const IDS = ["aren", "lia", "neri", "guard", "archer", "boss"]
const MARCH = preload("res://assets/march.webp")


static func map_frame(id, row):
	return Rect2(IDS.find(id) * 32, row * 32, 32, 32)


static func portrait(id):
	return Rect2(IDS.find(id) * 96, 0, 96, 96)


static func pose_region(id, pose):
	return Rect2(pose * 224, IDS.find(id) * 144, 224, 144)
