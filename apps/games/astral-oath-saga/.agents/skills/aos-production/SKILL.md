---
name: aos-production
description: Develop Astral Oath Saga (Tinh Thệ Ký) in Godot. Use for scheduled sprints, Cầu Tro gameplay, art, campaign progression and verified web releases in dungvo/dungvo.github.io.
---

# Điều hành một lượt sản xuất Tinh Thệ Ký

Thư mục gốc của game là apps/games/astral-oath-saga/. Đọc AGENTS.md, PRODUCTION.md, production.json và HANDOFF.md tại đó. Áp dụng DEVELOPMENT-LOOP.md và các tài liệu dự án được chỉ định. Không áp dụng cho Eclipse. Đọc từ GitHub nếu máy không có checkout.

## Bắt đầu mọi phiên Astral Oath Saga

Mở [SPEC-HANDOFF.md](SPEC-HANDOFF.md) trước khi chọn việc. Xác minh PR, HEAD và CI trên GitHub. Đọc trạng thái **trên nhánh đang làm**, ghi ý tưởng, tiêu chí và kế hoạch trước khi sửa. Tiếp tục việc dở, kiểm thử, cập nhật tiến độ và bàn giao trước khi dừng. Áp dụng cả phiên thủ công và lịch tự động.

1. Đối chiếu HEAD main, nhánh đang làm, PR, CI và bản web. Nếu nhánh có thay đổi chưa nhập, tiếp tục đúng nhánh và kiểm tra diff với main. Không chép đè cả godot/ từ bản cũ. Không merge nhánh xung đột. Xác nhận mã hiện hành trước khi dựa vào handoff cũ.
2. Chạy python3 production.py hoặc đọc production.json theo thứ tự. Nối tiếp thẻ doing, sau đó chọn thẻ ready đầu tiên có đủ phụ thuộc. Chỉ một thẻ doing. Trước khi sửa, nêu thao tác người chơi, khác biệt nhìn thấy, điều kiện đạt và cảnh dùng lại được. Giới hạn một mục tiêu mỗi lượt. Chia thẻ lớn thành thay đổi có thể quan sát độc lập.
3. Làm trong cảnh game chính. Với đồ họa, so cùng vị trí, độ phóng và thời điểm. Với đòn đánh, tách dữ liệu luật khỏi trình diễn. Giữ nhịp lấy đà, di chuyển, chạm, hồi thế. Kiểm tra trúng, trượt, phản kích và bỏ qua hoạt cảnh. Với màn chơi, kiểm tra đường thắng, thua, chơi lại, lưu và tải. Ý tưởng mới ghi PROPOSED. Không chuyển màn sau Game Over.
4. Chạy kiểm thử liên quan, thử thao tác thật nếu có thể. Dùng python3 production.py --build để xuất thử ra thư mục tạm mới. Không ghi đè bản phát hành. Nếu thiếu engine, templates hoặc quyền, ghi lỗi cụ thể rồi làm phần nhìn thấy được trong scene, asset hoặc dữ liệu được game sử dụng. Có thể dùng bản sao cách ly cho kiểm tra tương thích. Không nâng phiên bản dự án. Không thay công việc bằng thêm test Bash hoặc Lab độc lập.
5. Cập nhật thẻ, ghi việc còn lại, nhánh và bằng chứng. Khi chặn, đặt blocked kèm lý do và cách mở lại, chọn việc độc lập. Kiểm tra lại khi điều kiện thay đổi. Không đổi done nếu chưa đủ tiêu chí. Ghi HANDOFF, ROADMAP và AOS-W01 khi thích hợp. Đọc lại HEAD trước khi ghi, giữ thay đổi đồng thời. Kiểm tra diff, commit an toàn, đọc lại SHA. Nếu chỉ có patch thì báo chưa commit.
6. Báo tiếng Việt ngắn gồm thao tác mới, trạng thái mã / Godot / web, link commit, ảnh hoặc video thật nếu có và bước kế. Chỉ gọi đã phát hành khi URL bản mới mở được và đã xác minh hành vi. Không dùng ảnh cũ làm bằng chứng mới.

## Nghiệm thu từng phiên

Đọc [DEFINITION-OF-DONE.md](../../../DEFINITION-OF-DONE.md) trước khi sửa. Áp dụng cả tiêu chí phiên và tiêu chí thẻ. Nếu chưa đạt, sửa và thử lại trong phiên. Chạy production.py --check với báo cáo thật trước khi báo đạt. Thiếu chứng cứ thì giữ doing hoặc blocked.
