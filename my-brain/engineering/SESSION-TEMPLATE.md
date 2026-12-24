# Mẫu phiên triển khai có bằng chứng

Copy vào workspace/handoff **hiện có** (không tạo hệ thống spec mới).

- Repo / project / branch:
- Base SHA / trạng thái trước:
- Mục tiêu và thay đổi người dùng quan sát được:
- Scope / non-goal / owner gate:
- Source/contract liên quan:
- Skills được chọn (vì sao):
- Acceptance criteria và regression:
- Bước thực hiện / file đổi:
- Lệnh test/build thật, kết quả và thời điểm:
- Lượt sửa + chạy lại (nếu fail):
- Runtime before/after (nếu liên quan), cùng cảnh/fixture:
- Diff/commit SHA/PR:
- Trạng thái: candidate / verified / owner-accepted / merged / deployed (tách biệt):
- Việc chưa kiểm chứng / blocker / rủi ro:
- Một bước tiếp theo:

**Ví dụ minh họa**: mở bản đồ tactical RPG → chọn quân → thử ô hợp lệ/không hợp lệ → đánh quái → xác minh khóa animation, HP, chuyển lượt. Cặp clip baseline/candidate phải là game thật, không phải ảnh dựng. Một phiên có diff nhưng thiếu runtime chỉ là candidate; không báo ĐẠT nếu DoD yêu cầu gameplay.

**Đánh giá qua nhiều phiên:** ghi task tương đương, số acceptance pass, số lỗi phát hiện sau review, số lần owner nhắc, thời gian và token/cost (nếu có). Không đặt phần trăm improvement khi chưa đo.
