extends RefCounted
const REGIONS := [0,1,2,3,4,5,8,9]
const X := [675,745,330,215,218,230,4160,7750]
const PEOPLE := ["Dì Sen","Ông Miên","Anh Lộc","Bác Diêu","Chị Nghi","Bà Sương","Cô Lựu","Chú Du"]
const JOBS := ["vá lưới","sao sổ","nạo giếng","buộc cờ","se buồm","mài kính","giữ bếp","đúc đế đèn"]
const LETTERS := ["Lưới rách đúng ba chỗ. Con xem vết răng còn mắc trên chì để dì vá đúng mắt.","Giấy phơi còn trắng mà bóng cành đã viết kín trang. Mang về ba dấu để ông so nét.","Nước không xuống nữa. Có con nhét bụi vào lỗ thở, có con núp sau vạch cũ.","Cờ rách dọc, rách ngang và rách cả ở nút. Mỗi vết cho ta biết cách buộc lần sau.","Linh nhờ giữ sợi nhỏ nhất. Ba con vật cứ lần theo mùi nhựa cây đến giàn ươm.","Trên kính có ba nét xước. Chỉ khi nghiêng nó về phía đèn con mới đọc được nét cuối.","Cô giữ bếp đỏ để ai về muộn còn nhận ra bờ. Giúp cô tìm xem ai đang xô cọc nồi.","Đế đèn nguội quá sớm. Chú cần ba thứ vỏ giữ nhiệt trước ca bình minh mới."]
const TOOLS := ["Lưới bạc","Giấy ép mực","Chốt tháo nước","Dây buộc cờ","Kim vá buồm","Thấu kính sương","Bầu nước ấm","Bấc đèn đôi"]
const USES := ["choáng địch ở gần","hồi Nguyệt Nhãn","hồi Thiên Giáng","hồi Thiên Thăng","hồi Tơ Nguyệt","hồi Phá Tinh","hồi một tim","hồi Chuông Vọng"]
const TINTS := ["#e8b47c","#aaafda","#8dc8c1","#98bedf","#a1cb9d","#b6a6d9","#9acdd5","#dfb784"]
# Name, physical silhouette, two attacks in order, collectible specimen.
const INHERITED := {
    1:["Chỉ Co","Chiêu Z hồi sớm 0,7 giây."],
    5:["Tơ Nhả Mực","Chiêu X hồi sớm một giây."],
    8:["Ngạnh Rút","Dụng cụ đường sông hồi sớm hai giây."],
    9:["Cánh Rẽ Gió","Tăng 15% tốc độ tên và đạn đánh thường."],
    13:["Neo Treo","Đánh thường trên không gây thêm một sát thương."],
    17:["Vảy Khép","Dùng dụng cụ sẽ được bảo hộ 0,45 giây."],
    22:["Mai Hồi Nhiệt","Dùng chiêu X hồi ngay một giây cho dụng cụ."]}
const FAUNA := [
    ["Cáo Gặm Chì","wolf","lao","xòe","Sợi Chì Trắng"],["Dế Cắt Chỉ","bell_crab","kẹp","sóng","Vỏ Cánh Dế"],["Sứa Bấc Đỏ","ink_moth","mưa","khe","Tim Bấc Đỏ"],
    ["Ve Gõ Vỏ","golem","sóng","đâm","Vỏ Ve Rỗng"],["Chồn Nét Xiên","wolf","lùi","lao","Lông Chồn Mực"],["Nhện Mực Lam","mage","mưa","xòe","Tơ Nhện Lam"],
    ["Ốc Bịt Khe","golem","kẹp","đâm","Nắp Ốc Đá"],["Dơi Phấn Lam","bat","bổ","khe","Phấn Cánh Dơi"],["Cá Ngạnh Hang","wolf","đâm","lao","Ngạnh Móc Hang"],
    ["Én Cắt Gió","bat","bổ","mưa","Lông Én Gió"],["Ong Cánh Kèn","ink_moth","xòe","đâm","Màng Kèn Ong"],["Bọ Rung Cọc","bell_crab","sóng","kẹp","Chân Bọ Đồng"],
    ["Sâu Cuốn Lá","golem","lao","sóng","Kén Lá Non"],["Nhạn Neo Xanh","bat","khe","bổ","Lông Nhạn Neo"],["Ngài Hai Vệt","ink_moth","khe","mưa","Phấn Ngài Kép"],
    ["Cú Kính Lạnh","mage","xòe","bổ","Lông Cú Bạc"],["Bọ Mài Trăng","bell_crab","đâm","sóng","Mai Mài Kính"],["Rắn Vành Sao","wolf","lùi","khe","Vảy Vành Sao"],
    ["Lươn Chớp Bờ","wolf","lao","lùi","Vây Lươn Chớp"],["Càng Kéo Chì","bell_crab","kẹp","lao","Mẩu Càng Chì"],["Sáo Lạc Triều","bat","mưa","bổ","Lông Sáo Triều"],
    ["Dơi Bấc Khói","bat","bổ","xòe","Bấc Khói Đen"],["Cua Kính Đục","bell_crab","khe","kẹp","Mai Cua Kính"],["Rết Than Hồng","golem","sóng","lao","Đốt Than Hồng"]]
