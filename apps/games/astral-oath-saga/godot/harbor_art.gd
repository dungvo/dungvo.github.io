extends RefCounted
## Each row contains two walking poses, preparation and release.
const SHEETS = [preload("res://assets/tide0.webp"),preload("res://assets/tide1.webp"),
	preload("res://assets/tide2.webp"),preload("res://assets/tide3.webp")]
const ITEMS = preload("res://assets/tide4.webp")
const ROWS = ["maerin","ilyra","rian","borin","lyra","kiet","ysa","sol","shade02","shade03","hunter01","hunter02","drake","golem","hydra","shade_lord"]
const ITEM_IDS = ["iron_sword","silver_sword","hunter_bow","war_bow","ash_staff",
	"star_staff","pike","pike_rare","pearl","pearl_rare",
	"lance","lance_rare","hammer","hammer_rare","glaive",
	"glaive_rare","daggers","daggers_rare","frost","frost_rare",
	"flask","flask_rare","salve","tonic","manual"]
# Alpha bounds of boots and claws relative to each atlas cell, in source pixels.
const FOOT_PAD = [[20,20,23,23],[14,12,15,12],[8,10,10,6],[40,40,43,43],[16,15,17,19],[17,19,17,17],[21,23,23,23],[28,30,29,29],[49,62,73,45],[33,33,36,35],[20,23,19,18],[28,29,31,31],[33,36,32,33],[12,12,12,12],[15,16,13,16],[29,46,63,53]]
const Y = [[0,317,622,919,1254],[0,307,614,935,1254],[0,306,596,929,1254],[0,279,591,908,1254]]
const X = [[0,314,621,906,1254],[0,309,603,906,1254],[0,306,601,884,1254],[0,309,588,885,1254],
	[0,307,612,920,1254],[0,300,584,918,1254],[0,301,610,905,1254],[0,300,607,911,1254],
	[0,311,609,936,1254],[0,314,626,939,1254],[0,314,619,904,1254],[0,315,606,912,1254],
	[0,304,602,915,1254],[0,308,608,919,1254],[0,309,609,918,1254],[0,306,612,919,1254]]

# Two hand-aligned four-pose sheets. The first four rows belong to the cavalry.
const CHASE_SHEETS = [preload("res://assets/riders.webp"),preload("res://assets/coastfolk.webp")]
const CAST_ROW = {"captain":0,"lance_a":1,"lance_b":1,"horse_bow":2,"outrider":3,
	"ferryman":4,"sable_a":5,"sable_b":5,"run_maerin":6,"run_ilyra":7}
const CAST_Y = [[0,323,624,926,1254],[0,318,620,941,1254]]
const CAST_X = [[0,304,603,927,1254],[0,295,590,904,1254],[0,300,585,916,1254],[0,293,585,914,1254],
	[0,316,626,938,1254],[0,303,602,909,1254],[0,323,635,948,1254],[0,310,611,924,1254]]
const GROUND = [[311,310,289,306],[606,596,586,603],[914,913,897,911],[1221,1220,1203,1217],
	[297,297,297,297],[608,602,603,603],[915,909,913,914],[1228,1206,1233,1234]]

static func chase(c: Node2D, id:String, pose:int, feet:Vector2, size:float, facing:int, tint:Color, tilt:float):
	var n:int=CAST_ROW[id]
	var sheet:=n/4
	var y:int=CAST_Y[sheet][n%4]
	var x:int=CAST_X[n][pose]
	var src:=Rect2(x,y,CAST_X[n][pose+1]-x,CAST_Y[sheet][n%4+1]-y)
	var k:=size/310.0
	var foot:float=(GROUND[n][pose]-y)*k
	c.draw_set_transform(feet.round(),tilt,Vector2(facing,1))
	c.draw_texture_rect_region(CHASE_SHEETS[sheet],Rect2(Vector2(-src.size.x*k*.5,-foot),src.size*k),src,tint)
	c.draw_set_transform(Vector2.ZERO)

static func has(id: String) -> bool:
	return id in ROWS or CAST_ROW.has(id)

static func frame(c: Node2D, id: String, pose: int, feet: Vector2, size: float, facing: int=1, tint: Color=Color.WHITE, tilt: float=0.0):
	if CAST_ROW.has(id):
		chase(c,id,pose,feet,size,facing,tint,tilt)
		return
	var n := ROWS.find(id)
	if n<0: return
	var sheet := n/4
	var row := n%4
	var src:=Rect2(X[n][pose],Y[sheet][row],X[n][pose+1]-X[n][pose],Y[sheet][row+1]-Y[sheet][row])
	var width:=size*src.size.x/src.size.y
	c.draw_set_transform(feet,tilt,Vector2(facing,1))
	c.draw_texture_rect_region(SHEETS[sheet],Rect2(-width*.5,-size+size*FOOT_PAD[n][pose]/src.size.y,width,size),src,tint)
	c.draw_set_transform(Vector2.ZERO)

static func item(c: Node2D, id: String, r: Rect2):
	var n:=ITEM_IDS.find(id)
	if n<0: return
	var cell:=Vector2(ITEMS.get_size())/5
	c.draw_texture_rect_region(ITEMS,r,Rect2(Vector2(n%5,n/5)*cell,cell))
