# Tinh Thệ Ký • Kế hoạch sản xuất 30 ngày

Bắt đầu 19/12/2026 theo giờ Việt Nam. Đây là mục tiêu dự kiến. Nghiệm thu theo bằng chứng, không tự chuyển mốc khi hết ngày. Phần I trước. Năm màn và chi tiết chưa duyệt đều là PROPOSED.

| Ngày | Thẻ | Kết quả cần chơi được |
|---|---|---|
| 1–3 | B1 | Godot 4.4.1 xuất web từ nguồn hiện tại, kiểm tra lượt người và AI |
| 4–8 | G1–G3 | Cầu Tro có chiều sâu, nhân vật chuyển động riêng, chân dung và UI cảm ứng |
| 9–14 | C1–C3 | Ba nhân vật có nhịp đánh riêng, phản kích và boss đổi pha |
| 15–19 | R1–R2 | EXP, nghề, trang bị và lưu kết quả |
| 20–25 | M1–M3 | Ba màn liên tục, lựa chọn được giữ qua tải lại |
| 26–30 | M4–M5, WEB | Thử hai nhánh và chơi liên tục năm màn |

Phân bổ công sức mục tiêu mỗi tuần gồm 35% hình ảnh, 30% chiến đấu, 20% màn và truyện, 10% thành phần dùng chung, 5% công cụ và tài liệu. Kiểm thử đi cùng tính năng. Mỗi ngày hướng tới một bản web đã xác minh. Nếu chưa đạt, ghi bản cuối đã kiểm chứng và nguyên nhân. Giữ bản ổn định cho đến khi bản mới qua kiểm tra.

## Cách tiếp nối

Đọc [.agents/skills/aos-production/SKILL.md](.agents/skills/aos-production/SKILL.md). Chạy `python3 production.py` từ thư mục game. Nếu chỉ có GitHub connector, đọc [production.json](production.json) theo cùng thứ tự. Bảng này điều phối công việc, HANDOFF lưu chứng cứ và nhánh. Mỗi lần ghi bảng trên nhánh đang làm phải ghi tên nhánh trong next và đối chiếu với main khi nhập thay đổi. Không khởi động lại từ thẻ đầu nếu nhánh đã đi tiếp.

- ready chờ đủ needs. doing ghi bước tiếp theo trong next. blocked ghi lỗi và điều kiện gỡ trong next. done cần evidence chứa đường dẫn kiểm thử và ảnh hoặc video liên quan trong repo hoặc URL. Người thực hiện phải mở và kiểm tra nội dung. Công cụ chỉ kiểm tra cấu trúc và chọn việc.
- Khi B1 bị chặn, chuyển ngay G1 trong cùng lượt. Nếu đã có thay đổi, làm tiếp phần còn thiếu. Không tạo chuỗi công cụ kiểm thử mới. Không tự động nhập PR #159 hay nhánh timeline. Đối chiếu từng phần với code trong godot/ trước khi dùng lại.
- Nếu không còn thẻ khả thi, xử lý nguyên nhân chặn hoặc chia nhỏ phần chưa hoàn thiện. Sau WEB, lập nhóm màn tiếp của phần I dựa trên kết quả chơi thử, giữ quy tắc canon.
- Chạy `python3 production.py --build` với GODOT trỏ tới executable 4.4.1 có Web templates. Lệnh tạo bản sao và xuất tạm. Kiểm tra log, mở qua HTTP hỗ trợ WebGL2, chơi thử, sau đó mới đưa vào releases/ với tên phiên bản mới và cập nhật trang chính. Bản build thành công chưa chứng minh chơi được.

## Nghiệm thu từng phiên

Đọc [DEFINITION-OF-DONE.md](DEFINITION-OF-DONE.md) trước khi sửa. Áp dụng cả tiêu chí phiên và tiêu chí thẻ. Nếu chưa đạt, sửa và thử lại trong phiên. Chạy production.py --check với báo cáo thật trước khi báo đạt. Thiếu chứng cứ thì giữ doing hoặc blocked.

## Điều phối mới 20/12
Ưu tiên M1 đang doing theo [12 sprint Map 01](MAP-01-PRODUCTION-PLAN.md). Các thẻ cũ là tài nguyên/hồi quy, không là thứ tự ưu tiên trước Map 1. Yêu cầu từng thẻ có liên quan vẫn phải kiểm chứng trong M1; Map 2+ chờ owner nghiệm thu. Chu kỳ 4 giờ; một lát cắt mỗi phiên.
