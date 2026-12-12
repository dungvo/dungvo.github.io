# Branching Narrative — thiết kế V0.2 (PROPOSED)
 
Nguồn yêu cầu: STORY-BIBLE.md. Tất cả quy tắc bổ sung ở đây là đề xuất, chưa phải gameplay đã lập trình.

## 1. Ma trận chuyển phần
| Quan hệ phần I | Boss bị đánh bại | Anh hùng bị bắt sau thất bại |
|---|---|---|
| Công chúa A | Phần II tiếp nối chiến thắng; vai chính chưa chốt; giữ liên minh A và lịch sử con nếu có | Có con: con dẫn dắt, cứu cha; không con: anh hùng mới (đề xuất); gặp đồng đội sống sót và có thể giải cứu tù binh |
| Công chúa B | Tương tự nhưng liên minh B, nhóm đồng đội và lịch sử riêng | Có con: con dẫn dắt, cứu cha; không con: anh hùng mới (đề xuất); nhóm sống sót riêng |
| Độc thân | Phần II tiếp nối chiến thắng, có cơ hội gặp đồng minh chỉ có ở tuyến độc thân; vai chính chưa chốt | Nếu không con: anh hùng mới; gặp đồng minh độc thân, tìm đồng đội cũ, xử lý trùm còn sống |

Hôn nhân, tình trạng có con và kết quả boss là ba trục độc lập. Trong thiết kế hiện tại con gắn với tuyến có con được tác giả xác nhận; trường hợp khác còn mở. Sáu nhóm khung trên không phải sáu kết thúc duy nhất. Danh tính nhân vật và sự kiện cụ thể chưa đặt tên.

## 2. Map chiến thuật và cảnh giao chiến
Grid, hành động, di chuyển, dự báo giao chiến; khi hai đơn vị giao chiến, có battle scene/animation riêng theo nghề, vũ khí, phép, kỹ năng; sau đó trở lại grid. Thu phục qua hội thoại, hỗ trợ, nhiệm vụ và lựa chọn. Cần manh mối trước khi bỏ lỡ một cơ hội.

## 3. Map chạy thoát (đề xuất map 40 nếu thua)
- P01-M039: hai điều kiện hoàn thành độc lập: tiêu diệt boss (story=victory) HOẶC hoàn thành mục tiêu thay thế (ví dụ bảo vệ đồng đội đủ lượt và bảo toàn đơn vị/đối tượng bắt buộc) rồi sự kiện hero=captured, boss=alive. Không dùng defeat, hero HP=0 hoặc team wipe làm điều kiện qua map. Nếu không đạt mục tiêu nào, mission_failed, retry. Mục tiêu và giới hạn phải hiển thị rõ; ví dụ 15 lượt chỉ là đề xuất cân bằng.
- P01-M040: biến thể victory_epilogue hoặc escape. Không có map 41 bắt buộc; mỗi lượt vẫn có 40 map chính. Map phụ có ID riêng.
- Escape: điều khiển những thuộc hạ còn sống, dùng địa hình và điểm thoát, cân nhắc cứu đồng đội hay bảo toàn quân chủ lực. Đề xuất có giới hạn lượt minh bạch và nhiều lối thoát; thông tin đủ để người chơi tự quyết. Mỗi nhân vật qua điểm thoát -> escaped, không trở lại map. Đề xuất điều kiện hoàn thành escape là ít nhất một đơn vị thuộc nhóm hợp lệ hoặc đơn vị mang thông tin phải thoát, cộng điều kiện nhiệm vụ đã công bố; nếu không đạt thì retry. Chỉ khi nhiệm vụ thành công, những người sống mà chưa thoát -> captured. Nếu mọi người đều không thoát thì không tự qua màn. Người chết trước đó -> dead, không xuất hiện như người sống.
- Chỉ khi nhiệm vụ hợp lệ, kết quả thắng/thất thế boss và danh sách thoát/bị bắt được commit đồng thời vào save chuyển phần sau khi map kết thúc. Save trước đó không bị ghi đè.
- Phần II: nhân vật escaped là ứng viên gặp/thu phục lại, không mặc định tự gia nhập; captured có thể có nhiệm vụ cứu; dead không tuyển lại. Anh hùng phần I có thể cứu nếu bị bắt. Không dùng một kết quả giả để xóa lựa chọn.
 
## 4. Hội tụ và quản lý phạm vi
Khung đề xuất: P01 1–10 mở đầu, 11–20 mở rộng liên minh, 21–30 lựa chọn và hệ quả, 31–38 cao trào, 39–40 kết thúc. P02 1–8 mở đầu biến thể, 9–22 gặp lại/giải cứu hoặc nhiệm vụ hậu chiến, 23–32 xung đột chung mới, 33–40 giải quyết tuyến riêng; P03 1–12 hành trình độc lập, 13–24 tiếp xúc với người cũ, 25–34 hội tụ, 35–40 đối đầu mối đe dọa mới. Đây chỉ là khung nhịp, chưa chốt 120 map.
 
Một ID map có biến thể mục tiêu, đội hình, hội thoại, địa hình nếu cần. Route riêng chỉ khi khác biệt có ý nghĩa. Không nhân bản 120 map cho mọi tổ hợp trạng thái; cũng không dùng hội tụ để phủ nhận lịch sử. Mỗi lượt chơi dự kiến 40 map chính mỗi phần, một số map khác nhau theo tuyến; tổng asset bản đồ thực tế có thể lớn hơn 120. Mỗi route cần chơi được độc lập. Không biến các anh hùng cũ thành đơn vị áp đảo làm mất vai trò của anh hùng mới.

## 5. Dữ liệu, event và test
Save có version, campaign/map ID, protagonist ID, relationship route, spouse ID (nullable), child ID (nullable), boss outcome, per-character status, timeline/quest flags, snapshot và transition ID. Roster status tách khỏi eligibility; dùng stable ID, không dùng tên/array index làm khóa. Không lưu tất cả tổ hợp dưới dạng chuỗi route cứng. Event conditions chọn biến thể, kiểm tra điều kiện loại trừ, có fallback khi thiếu nhân vật. Chuyển phần phải idempotent, có backup và không sửa save lịch sử. Phần IV+ đọc snapshot nối tiếp.
 
Kiểm thử dự kiến: 3 lựa chọn × 2 kết quả boss; có/không con khi phù hợp, tất cả/một số đồng đội thoát thành công, không ai thoát -> retry, người chết trước map, không có đồng đội riêng do chưa tuyển, tù binh được/không được cứu, không hồi sinh boss đã chết, hội tụ khi một hoặc cả hai nhóm anh hùng cũ vắng mặt, load/save giữa map và transition, replay không ghi đè lịch sử. Không tuyên bố hỗ trợ runtime cho tới khi test thực tế.

## 6. Invariant bắt buộc từ chủ dự án
Mission outcome (completed/failed) độc lập với story outcome (victory/captured...). Chỉ completed mới mở map/part tiếp theo và commit lịch sử. Kiểm thử team wipe, mục tiêu thay thế không đạt, đạt đồng thời hai mục tiêu (quy tắc ưu tiên công bố trước), escape không đạt ngưỡng, save/retry không commit lịch sử. Không dùng mất HP hoặc thất bại nhiệm vụ làm shortcut. Map hậu chiến cũng phải có nhiệm vụ thật. Các điều kiện cụ thể còn đề xuất.
