extends RefCounted
## The ledger reads real campaign rewards and works on older saves.
const TITLES := ["Chính tuyến","Việc bên đường","Bí mật","Vật phẩm"]
const Map := preload("res://scripts/atlas_data.gd")

static func entries(g,tab: int) -> Array:
    var rows := []
    var sea=g.sea
    var echoes=g.echoes
    var posts=g.posts
    var sky: Array=g.sky.progress
    var coast: Dictionary=g.sky.timeline.save_state() if sea.active else sea.coast
    match tab:
        0:
            for i in 3: rows.append([Map.NAMES[i],g.trials.wins[i]])
            for i in 3: rows.append([Map.NAMES[i+3],sky[i].won])
            rows.append_array([[Map.NAMES[6],sky[3].homecoming],[Map.NAMES[7],sea.signal_found],[Map.NAMES[8],sea.ledger],[Map.NAMES[9],sea.dawn]])
        1:
            for i in 8: rows.append([posts.Book.PEOPLE[i]+" · "+posts.Book.JOBS[i],i in posts.tools])
            for i in 3: rows.append(["Di vật · "+g.trials.routes.TITLES[i],g.trials.routes.claimed[i]])
            rows.append_array([["Sổ ghe trên cầu gió",sky[0].wind_book],["Gia cố cầu cho Bà Lam",coast.get("repaired",false)],["Ống tên trên sào",sea.quiver]])
            rows.append(["Dây báo ghe · Mang con thoi tới cọc chẻ ở Rừng Vọng" if echoes.shuttle_found else "Dây báo ghe · Tìm nắp đồng đầu Làng Trăng", echoes.thread_tied])
        2:
            rows=[["Sáp thư trên mái làng",echoes.second_ink],["Sổ gác trong rừng",echoes.watch_report],["Giếng Bản Đồ",echoes.well_chart],["Tấm vải đo dòng","lens" in echoes.survey],["Lá buồm ở giàn ươm",sky[1].grove_sail],["Hành khách dưới song sắt",sea.ticket]]
            rows.append(["Sợi chỉ bạc dưới chân bia" if "rubbing" in echoes.survey else "Dấu khâu trong Hầm Bóng", "thread" in echoes.survey])
        3:
            for i in 24: rows.append([posts.Book.FAUNA[i][4],i in posts.samples])
            for i in 8: rows.append([posts.Book.TOOLS[i],i in posts.tools])
            rows.append_array([["Lá thư dưới mái",echoes.letter],["Bản đồ giếng",echoes.well_chart],["Bản in dòng cũ","rubbing" in echoes.survey],["Lưỡi chuông đồng",sky[3].clapper],["Lồng đèn của Tín",sky[3].harbor_lamp],["Lõi đồng Thủ Vệ",coast.get("core",false)],["Thư buộc phao",sea.signal_found],["Vé hành khách",sea.ticket],["Ống tên của cha",sea.quiver],["Nhật ký của cha",sea.ledger]])
    return rows
