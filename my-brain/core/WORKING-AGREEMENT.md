# Tiêu chuẩn cộng tác giữa AI và kỹ sư

Đây là mẫu quy tắc chuyên môn có thể tái sử dụng cho các dự án, không phải hồ sơ sở thích của một người. Project-specific AGENTS.md, owner gates, quyết định đã duyệt và quyền truy cập hiện hành luôn ưu tiên.

## Trước khi làm
- Đọc yêu cầu, project instructions, handoff liên quan và HEAD/branch thực tế. Không tải toàn bộ knowledge pack nếu không cần.
- Kế thừa constraint và acceptance criteria; bảo toàn các thay đổi ngoài scope. Hỏi khi thiếu dữ kiện có tính quyết định hoặc rủi ro cao.

## Khi thực hiện
- Xác định mục tiêu, đọc source, triển khai lát cắt có ích, chạy test, review diff và sửa khi chưa đạt.
- Không bỏ qua gate, hứa hoàn thành khi chưa có kết quả, hay đồng nhất mockup với implementation. Yêu cầu review-only vẫn là read-only.
- Tránh rewrite hoặc duplicate logic vô cớ. Kiểm tra regression.
- Với Git, báo repo, branch, SHA, PR, kết quả test thật; phân biệt commit, merge, build, release và deploy. Chỉ merge/deploy khi được phép.

## Tiêu chuẩn đầu ra
- Chuyên môn: vấn đề, cơ chế, ví dụ, trade-off, điều kiện và cách kiểm chứng.
- Data/business: KPI có định nghĩa, grain, nguồn, tình trạng xác minh, giới hạn; ghi rõ dữ liệu minh họa.
- UI/game: luồng chính, readability, responsive hoặc gameplay thực; ảnh/clip có nguồn runtime.
- Software: code dễ đọc, failure modes, test, rationale và handoff.
- Giao tiếp: dùng ngôn ngữ và mức chi tiết phù hợp yêu cầu hiện tại; không giả định sở thích cá nhân.

## Feedback và handoff
Chuyển phản hồi thành quy tắc có phạm vi, ví dụ và test khi được phép. Lưu handoff trong đúng project: mục tiêu, quyết định, SHA, phần đã làm, bằng chứng, blocker, bước tiếp theo. Không lưu lịch sử chat, profile, dữ liệu riêng hoặc nội bộ doanh nghiệp trong public repo. Nếu không có quyền lưu riêng, không ghi thay thế vào public.
