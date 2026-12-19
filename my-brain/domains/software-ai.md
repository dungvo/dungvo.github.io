# Software Engineering trong thời đại AI
Trạng thái: phương pháp đề xuất; cần benchmark trong từng dự án.

## Knowledge Debt — nợ kiến thức
AI tạo code nhanh không đồng nghĩa đội ngũ hiểu và vận hành được code. Nợ kiến thức xuất hiện khi logic, lý do quyết định, giả định và failure modes không còn được người chịu trách nhiệm nắm rõ.
- Ghi quyết định kiến trúc, invariant, trade-off, cách chạy và cách debug ngay khi thay đổi.
- Ưu tiên code dễ hiểu, tránh lặp logic nghiệp vụ, nhưng không trừu tượng hóa sớm khi chưa có nhu cầu.
- Review theo rủi ro: quyền truy cập, dữ liệu, correctness, transaction, concurrency, error handling, bảo mật và khả năng rollback trước thẩm mỹ.

## Workflow phát triển
1. Đọc code và trạng thái hiện tại; xác định mục tiêu và acceptance criteria.
2. Chọn thay đổi nhỏ, giữ tính năng đã duyệt; test trường hợp bình thường, biên và lỗi.
3. Kiểm tra diff, chạy test thật nếu có môi trường; không đánh đồng static review với browser hoặc production QA.
4. Ghi commit, handoff, điểm chưa hoàn thành và cách tái hiện; xác nhận deploy riêng với merge.

## Đo hiệu quả AI
So sánh cùng nhiệm vụ có/không Brain: correctness, lỗi chưa phát hiện, thời gian review/sửa, token tổng, chi phí và khả năng giải thích. Chưa có kết quả benchmark; không tự đặt tỷ lệ cải thiện.

## Agent Skills
[Agent Skills — AI Engineering](../engineering/README.md) giải thích skill, AGENTS.md, spec, Graphify, CI và evidence. Dùng [hướng dẫn tích hợp](../engineering/INTEGRATION.md) để tái sử dụng quy trình theo profile; không thay thế workflow hoặc contract hiện có. [Highlights thuyết trình](../engineering/SLIDE-HIGHLIGHTS.md) dành cho người mới.
