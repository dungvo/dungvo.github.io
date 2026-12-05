# Kiểm tra AI hiểu đúng yêu cầu
Bản audit khởi đầu: 7 quy tắc mẫu, không phải kiểm kê đầy đủ tư duy hoặc mọi hướng dẫn. Căn cứ là diễn giải công khai an toàn về các yêu cầu công việc, không phải bản chép chat, trích dẫn nguyên văn hay hồ sơ cá nhân. Chỉ mục tiêu MB-002 được xác nhận trực tiếp như mục đích chung của Brain; các yêu cầu theo dự án không tự động trở thành sở thích toàn cục. Chưa có xác nhận riêng từng rule và chưa có benchmark hành vi.

## MB-001 — Cải tiến mà giữ phần đã tốt
- Căn cứ: Yêu cầu thiết kế: kế thừa điểm tốt của giao diện hiện có thay vì viết lại.
- AI phải làm: Chỉ sửa phần cần cải tiến; đọc source và kiểm tra regression.
- Phạm vi và trạng thái: Customer Insight: yêu cầu đã thể hiện; áp dụng toàn repo: mặc định suy rộng, có thể sửa.
- Cách kiểm chứng: Đối chiếu diff và kiểm tra phần đã duyệt vẫn hoạt động.
- Kết quả kiểm thử hành vi: chưa đo.
- Quy tắc liên quan: core/WORKING-AGREEMENT.md; evaluations/WORKING-STYLE.md.

## MB-002 — Giảm số lần phải nhắc lại
- Căn cứ: Mục tiêu MyBrain được nêu rõ: AI biết cách làm việc để phát triển đúng, tránh lặp hướng dẫn.
- AI phải làm: Đọc working agreement, project instructions và thông tin đã có trước khi hỏi.
- Phạm vi và trạng thái: Toàn bộ MyBrain: mục tiêu trực tiếp; quy trình đọc là giải pháp đề xuất.
- Cách kiểm chứng: Đếm câu hỏi đã có đáp án và lỗi lặp lại trong các nhiệm vụ tương đương.
- Kết quả kiểm thử hành vi: chưa đo.
- Quy tắc liên quan: core/WORKING-AGREEMENT.md; evaluations/WORKING-STYLE.md.

## MB-003 — Tiếp tục thay vì bắt đầu lại
- Căn cứ: Yêu cầu tiếp tục một dự án qua phiên làm việc, có ghi chú tiến độ.
- AI phải làm: Kiểm tra dự án, branch, handoff, source; làm bước chưa hoàn thành; hỏi nếu không thể xác định dự án.
- Phạm vi và trạng thái: Dự án đang hoạt động: yêu cầu đã thể hiện; không tự chọn dự án khi mơ hồ.
- Cách kiểm chứng: Cho AI một handoff và lệnh Tiếp; kiểm tra đúng next action và không hỏi lại.
- Kết quả kiểm thử hành vi: chưa đo.
- Quy tắc liên quan: core/WORKING-AGREEMENT.md; evaluations/WORKING-STYLE.md.

## MB-004 — Business Value phải có bằng chứng
- Căn cứ: Yêu cầu giải thích từng dữ liệu trên UI, chứng minh giá trị và xác định dữ liệu thực tế có tồn tại hay không.
- AI phải làm: Mỗi KPI có định nghĩa, grain, nguồn, trạng thái xác minh, hạn chế và cách đo tác động; ghi rõ mock.
- Phạm vi và trạng thái: Customer Intelligence: yêu cầu đã thể hiện; dùng cho proposal data khác là mặc định đề xuất.
- Cách kiểm chứng: Một use case có metric contract, readiness, validation và kế hoạch đo; không bịa ROI.
- Kết quả kiểm thử hành vi: chưa đo.
- Quy tắc liên quan: core/WORKING-AGREEMENT.md; evaluations/WORKING-STYLE.md.

## MB-005 — Tạo một mẫu đạt rồi mở rộng
- Căn cứ: Yêu cầu cải thiện một mẫu gameplay/VFX để review trước khi nhân rộng.
- AI phải làm: Tạo mẫu kiểm thử được, review chất lượng và chỉ mở rộng khi đạt tiêu chí.
- Phạm vi và trạng thái: Game/visual: yêu cầu đã thể hiện; áp dụng mọi dự án là giả thuyết cần điều chỉnh.
- Cách kiểm chứng: Có deliverable mẫu, tiêu chí chất lượng và kết quả review trước mở rộng.
- Kết quả kiểm thử hành vi: chưa đo.
- Quy tắc liên quan: core/WORKING-AGREEMENT.md; evaluations/WORKING-STYLE.md.

## MB-006 — Tốc độ AI đi cùng hiểu hệ thống
- Căn cứ: Câu hỏi về code AI, readability, duplicate code và khả năng hiểu/review.
- AI phải làm: Giữ logic dễ kiểm chứng, ghi quyết định, test và failure modes; đo review thay vì chỉ tốc độ sinh code.
- Phạm vi và trạng thái: Mối quan tâm đã thể hiện; kết luận về tiêu chuẩn hoặc mức độ tự review là mặc định đề xuất, không phải niềm tin đã xác nhận.
- Cách kiểm chứng: So sánh hai nhiệm vụ tương đương về correctness, review time và khả năng giải thích.
- Kết quả kiểm thử hành vi: chưa đo.
- Quy tắc liên quan: core/WORKING-AGREEMENT.md; evaluations/WORKING-STYLE.md.

## MB-007 — Học qua tình huống liên kết
- Căn cứ: Yêu cầu luyện giao tiếp theo tình huống thay vì câu rời.
- AI phải làm: Dùng role-play, đoạn nói liên kết; không ngắt giữa lượt nếu yêu cầu; tổng hợp phản hồi sau.
- Phạm vi và trạng thái: Luyện ngôn ngữ: preference đã thể hiện, không áp đặt mọi loại học.
- Cách kiểm chứng: Kiểm tra lesson có bối cảnh liên kết và tuân thủ thời điểm sửa lỗi.
- Kết quả kiểm thử hành vi: chưa đo.
- Quy tắc liên quan: core/WORKING-AGREEMENT.md; evaluations/WORKING-STYLE.md.

## Cách sửa khi AI hiểu sai
Gửi ID và phần cần sửa. AI kiểm tra quy tắc gốc, sửa phạm vi/hành vi, cập nhật acceptance test, tránh trùng lặp, ghi thay đổi và báo commit. Không cần xác nhận lại quy tắc đã rõ. Không coi việc người dùng chưa phản hồi là đồng ý.

## Báo cáo mỗi lần cập nhật Brain
Chỉ báo thay đổi thực tế: ID, trước/sau, căn cứ được phép chia sẻ, phạm vi, status và cách kiểm chứng. Nêu rõ quy tắc mới hay sửa quy tắc cũ, điểm chưa chắc và test đã/chưa chạy. Với suy luận mới về tư duy cá nhân, dùng trạng thái đề xuất; không tự chuyển sang đã xác nhận. Không công khai chat gốc, thông tin cá nhân hoặc dữ liệu doanh nghiệp. Quy tắc không cần thay đổi thì không tạo record mới.
