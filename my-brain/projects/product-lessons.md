# Bài học sản phẩm xuyên dự án
Trạng thái: lessons candidate tổng hợp từ thiết kế và tài liệu dự án; chưa phải kết quả nghiên cứu người dùng hoặc benchmark.

## Selflo — content as a product
- Tách nguồn, nghiên cứu, bản nháp, review, release và payload phục vụ app. Không chỉnh tay projection nếu có canonical source.
- Đa dạng nội dung, nguồn và giọng kể; câu chuyện có thật phải kiểm tra nguồn, tránh biến lời kể hư cấu thành sự kiện.
- Hành trình đọc ngắn, có ý nghĩa và dễ quay lại; chỉ thêm gamification hoặc AI khi giải quyết nhu cầu thật.

## English / Chunk Lab — learning through use
- Học câu theo ý định giao tiếp và bối cảnh, không chỉ từ vựng rời rạc. Role-play, phản hồi sau lượt nói và ôn lại giúp kiểm tra khả năng sử dụng.
- Nội dung tách khỏi engine; schema có version, ID duy nhất, có ví dụ và cách phát âm. Không đánh đồng phiên âm gần đúng với IPA.

## Food Assistant — workflow before AI
- Domain rules (table, menu, quantity, note, add/change/cancel, kitchen status, payment) phải rõ và có test.
- Speech-to-text có thể nhận sai; hỗ trợ nhập tay, synonym dictionary, yêu cầu xác minh câu mơ hồ, chống trùng và idempotency.
- Không để LLM tự quyết định giá, trạng thái thanh toán hay hành động không thể đảo ngược. Backend giữ secret, giới hạn quyền và chi phí.

## Customer Intelligence / Galaxy Studio — visual evidence
- Visual đẹp giúp hiểu quan hệ nhưng không chứng minh dữ liệu có thật. Graph phải phân biệt entity, role, direction, hiệu lực và quan hệ đã xác minh.
- Hỗ trợ filter, drill-down và giải thích KPI tại đúng vị trí; ưu tiên câu hỏi business, evidence và action hơn biểu đồ trang trí.
- Download phải bao gồm nguồn/tài liệu đúng phạm vi; test offline, liên kết và browser riêng, không chỉ kiểm tra build.

## Games / Playlab — vertical slice
- Thử một trải nghiệm hoàn chỉnh nhỏ trước khi mở rộng hàng chục map/skill. Đánh giá cảm giác điều khiển, readability, animation, phản hồi đòn đánh và AI địch.
- Spec, visual preview, playable build và test là các deliverable khác nhau. Không tuyên bố game hoàn chỉnh chỉ vì có asset hoặc roadmap.
- Tách hướng dẫn dùng chung khỏi luật gameplay của từng game; chỉ đưa lên framework khi có nhu cầu tái sử dụng.

## Product lab — thực nghiệm dài hạn
- Xác định người dùng, vấn đề, luồng chính, chi phí, phân phối và bằng chứng adoption. Không suy diễn retention hay revenue từ số tính năng.
- Duy trì product backlog, acceptance criteria, release notes và handoff; ưu tiên sửa lỗi luồng chính trước mở rộng scope.
