extends RefCounted
# PROPOSED: The second ford. Identity is separate from animation family.
const FAMILIES = {"doan":"boss","scout":"guard","sentry":"archer","warden":"boss","ilyra":"neri","maerin":"aren","taro":"guard", "mira":"neri", "sera":"lia", "vark":"boss", "sentinel":"guard"}
const COLORS = {"doan":Color("96bcff"),"warden":Color("e5ac84"),"scout":Color("f6a38f"),"sentry":Color("b4d591"),"ilyra":Color("83faff"),"maerin":Color("ff846d"),"taro":Color("8afff1"), "mira":Color("ffb7de"), "sera":Color("ff9977"), "vark":Color("dba2ff"), "sentinel":Color("add3ff")}
const CHIEFS = ["boss","sera","vark"]
const INTRO = {
	"boss":["boss", "Người cuối cùng qua cầu sẽ phải châm lửa.", "Aren, anh còn dám nhận mình là lính biên phòng?"],
	"sera":["sera", "Ta chỉ cần bắn đứt sợi dây giữ phà.", "Đứng sát ta thì cung này vô dụng. Cứ thử đi."],
	"vark":["vark", "Ngươi cứu được bao nhiêu người hôm nay?", "Ngày mai họ sẽ lại bị gọi ra trận dưới con dấu ấy."]
}
const EXTRA = [
	["taro","player",3,2,32,4,11,5,1],
	["mira","player",2,7,23,5,10,2,1],
	["sera","enemy",16,4,24,0,11,2,2],
	["sentinel","enemy",18,2,17,2,8,2,1],
	["vark","enemy",19,3,36,0,13,4,1]
]

static func expand(data: Dictionary):
	data.width = 22
	data.objectives.exit_cell = [21,6]
	data.objectives.chiefs = CHIEFS
	for i in 9:
		data.rows[i] += data.rows[i].substr(5,8).reverse()
	for row in EXTRA:
		data.units.append({"id":row[0],"side":row[1],"cell":[row[2],row[3]],"hp":row[4],
			"move":row[5],"power":row[6],"def":row[7],"reach":row[8]})

static func family(id: String) -> String:
	return FAMILIES.get(id,id)

static func tint(id: String) -> Color:
	return COLORS.get(id,Color.WHITE)
