extends RefCounted
# Stable IDs, not legacy P00-P11 stage indices. One save owns only Chapter 01.
const STEPS=[
 ["bed","C1.01","Dọn giường","Mẹ gọi ăn sáng.",Vector2(3.05,-9.65)],
 ["bag","C1.01","Lấy ba lô","Mang theo bánh và nước.",Vector2(3.88,-9.38)],
 ["supplies","C1.01","Lấy bánh và nước","Xuống bếp gặp mẹ.",Vector2(3.88,-9.38)],
 ["mother","C1.02","Nói chuyện với mẹ","Con cất đồ chơi của em nhé.",Vector2(-1.14,-9.05)],
 ["toy_a","C1.02","Cất xe đồ chơi","Cất vào hộp của em.",Vector2(5.0,-7.48)],
 ["toy_b","C1.02","Cất khối gỗ","Em: Cảm ơn anh!",Vector2(5.0,-7.48)],
 ["father","C1.03","Gặp ba ngoài hiên","Hái hai quả ổi chín giúp ba.",Vector2(-7,-4)],
 ["basket","C1.03","Lấy giỏ","Mang giỏ tới cây ổi.",Vector2(-7,-4)],
 ["guava_a","C1.03","Hái ổi chín · 0/2","Còn một quả chín.",Vector2(-11.05,-22.54)],
 ["guava_b","C1.03","Hái ổi chín · 1/2","Mang giỏ vào bếp.",Vector2(-11.05,-22.54)],
 ["deliver","C1.03","Giao giỏ cho mẹ","Mẹ: Cảm ơn con. Học bài nhé!",Vector2(-1.14,-9.05)],
 ["notebook","C1.04","Mở tập toán","Nhỏ quá… đây đâu phải nét chữ mình.",Vector2(3.88,-9.38)],
 ["magnifier","C1.05","Lấy kính lúp","Thử đặt tập dưới kính hiển vi.",Vector2(-2.25,-15.04)],
 ["clue_a","C1.05","Soi tập toán","Ba hình giống các đồ vật trong nhà.",Vector2(-2.25,-15.04)],
 ["clue_b","C1.06","Soi tập vẽ của em","Một phần đường từ nhà ra sân.",Vector2(3.88,-9.38)],
 ["clue_c","C1.06","Soi sách thực vật","Một ao nước và nhà chòi.",Vector2(5.0,-9.0)],
 ["clue_d","C1.06","Soi sổ chăm cây","Rễ chữ V và phiến đá.",Vector2(-7,-4)],
 ["map","C1.07","Ghép bốn mảnh","Đây là bản đồ khu vườn!",Vector2(-2.25,-15.04)],
 ["dog","C1.08","Gọi Bông","Cùng tìm gốc khế.",Vector2(-7,-4)],
 ["day_root","C1.08","Đặt bản đồ ở gốc khế","Không có ai trả lời.",Vector2(-1.15,-20.33)],
 ["retrieve","C1.08","Nhặt lại bản đồ","Bông, về thôi.",Vector2(-1.15,-20.33)],
 ["dinner","C1.09","Ăn tối cùng gia đình","Cả nhà chuẩn bị nghỉ.",Vector2(-1.14,-9.05)],
 ["night","C1.09","Xem bản đồ trước khi ngủ","Khoan… lúc chiều đâu có hình trăng!",Vector2(3.05,-9.65)],
 ["flashlight","C1.10","Lấy và bật đèn pin","Quay lại gốc khế.",Vector2(-7,-13)],
 ["device","C1.10","Nhặt vòng tay trên đá","Đeo vòng, chạm nút, đứng yên.",Vector2(-1.15,-20.33)],
 ["shrink","C1.11","Kích hoạt vòng tay","Ơ… đèn pin của mình sao lớn thế?",Vector2(-1.15,-20.33)]
]
const FILE="user://lr-chapter01-v1.cfg"
const CLUE_IDS=["clue_b","clue_c","clue_d"]
var selected=""
var index=0
var energy=100
var items={}
var clues=[]
var completed=false
var normal_drop={}
var snapshot_day=false
var night_mark_seen=false
func current():
 if index>=14 and index<=16:
  if selected not in CLUE_IDS or selected in clues:
   for id in CLUE_IDS:
    if id not in clues:
     selected=id
     break
  return STEPS[14+CLUE_IDS.find(selected)]
 return STEPS[index] if index<STEPS.size() else []
func select_clue(id):
 if index<14 or index>16 or id not in CLUE_IDS or id in clues:return false
 selected=id
 return true
func clock_text():
 if index>=23:return "22:00"
 if index>=22:return "21:30"
 if index>=21:return "18:30"
 if index>=19:return "16:00"
 if index>=17:return "14:00"
 if index>=11:return "10:00"
 if index>=6:return "09:00"
 return "07:00"
func complete(id):
 if completed or index>=STEPS.size() or current()[0]!=id:return false
 match id:
  "bed":energy-=2
  "bag":items.backpack=1
  "supplies":
   items.water=3
   items.biscuit=2
  "toy_a","toy_b":energy-=1
  "basket":items.basket=1
  "guava_a","guava_b":
   energy-=3
   items.guava=items.get("guava",0)+1
  "deliver":
   items.erase("guava")
   items.erase("basket")
   energy=mini(100,energy+15)
  "notebook":items.notebook=1
  "magnifier":items.magnifier=1
  "clue_a","clue_b","clue_c","clue_d":
   clues.append(id)
   if id=="clue_a":items.erase("notebook")
  "map":items.map_paper=1
  "day_root":
   snapshot_day=true
   items.erase("map_paper")
  "retrieve":items.map_paper=1
  "dinner":energy=mini(100,energy+40)
  "night":night_mark_seen=true
  "flashlight":items.flashlight=1
  "device":
   items.wrist_device=1
   items.instruction_card=1
  "shrink":
   normal_drop=items.duplicate(true)
   normal_drop.erase("wrist_device")
   items={"wrist_device":1}
   completed=true
 index+=1
 return true
func encode(cfg):
 cfg.set_value("chapter","version",1)
 cfg.set_value("chapter","index",index)
 cfg.set_value("chapter","energy",energy)
 cfg.set_value("chapter","items",items)
 cfg.set_value("chapter","clues",clues)
 cfg.set_value("chapter","selected",selected)
 cfg.set_value("chapter","day",snapshot_day)
 cfg.set_value("chapter","night_mark_seen",night_mark_seen)
 cfg.set_value("chapter","finished",completed)
 cfg.set_value("chapter","normal_drop",normal_drop)
func decode(cfg):
 if cfg.get_value("chapter","version",0)!=1:return false
 var n=cfg.get_value("chapter","index",-1)
 if not n is int or n<0 or n>STEPS.size():return false
 # reconstruct progression from canonical IDs; avoid orphan items and duplicated rewards
 index=0
 energy=100
 items={}
 clues=[]
 completed=false
 normal_drop={}
 snapshot_day=false
 night_mark_seen=false
 selected=""
 var copied=cfg.get_value("chapter","clues",[])
 for i in n:
  if i>=14 and i<=16 and copied is Array and copied.size()>i-13:
   select_clue(copied[i-13])
  complete(current()[0])
 select_clue(cfg.get_value("chapter","selected",""))
 var saved=cfg.get_value("chapter","items",{})
 if saved is Dictionary:
  for id in ["water","biscuit"]:
   if items.has(id):
    items[id]=clampi(int(saved.get(id,0)),0,items[id])
    if items[id]==0:items.erase(id)
 if completed:
  var old_drop=cfg.get_value("chapter","normal_drop",{})
  if old_drop is Dictionary:
   for id in ["water","biscuit"]:
    normal_drop[id]=clampi(int(old_drop.get(id,0)),0,int(normal_drop.get(id,0)))
    if normal_drop[id]==0:normal_drop.erase(id)
 energy=clampi(int(cfg.get_value("chapter","energy",energy)),0,100)
 return true
