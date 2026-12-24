# Customer Data-to-Action Framework

Khung đề xuất để giảng dạy và thiết kế giải pháp, không phải chuẩn phân loại phổ quát. Biên soạn lại từ bộ slide kiến thức do người dùng cung cấp; toàn bộ ví dụ là giả lập, không đại diện cho doanh nghiệp nào.

## Bốn năng lực

### Analytics — Biết
Chuyện gì đã xảy ra?

Ví dụ: Báo cáo 800 hợp đồng đến hạn, 40 đóng trễ. Người đọc tự phân tích.

### Insight — Hiểu
Vì sao và nên làm gì?

Ví dụ: Nhóm đóng phí năm có tỷ lệ trễ cao hơn; kiểm tra yếu tố mùa vụ và thử tư vấn kỳ phí phù hợp. Người quyết định.

### Intelligence — Đoán trước
Điều gì có khả năng xảy ra và nên làm gì?

Ví dụ: Xếp hạng nguy cơ trễ phí từng khách, kèm lý do và đề xuất liên hệ. Đại lý xác nhận hành động.

### Brain — Tự làm
Hệ thống đã làm gì và học được gì?

Ví dụ: Chọn kênh và thời điểm nhắc phí trong giới hạn cho phép; ghi nhận phản hồi để đánh giá và cải thiện. Máy thực thi có kiểm soát; người giám sát.

## Ba câu hỏi nhận biết
1. Output chính là số liệu, kết luận, dự đoán/đề xuất hay hành động đã thực thi?
2. Output phục vụ tổng thể, nhóm hay từng đối tượng?
3. Ai quyết định và thực thi? Có phản hồi để cải thiện không?

Tần suất và độ chi tiết là dấu hiệu, không phải điều kiện bắt buộc. Analytics có thể dự báo; Intelligence có thể chạy theo lô. Phân loại theo mục đích sử dụng chính.

## Tình huống thực hành
1. Ứng dụng ngân hàng tổng hợp chi tiêu theo nhóm — **Analytics**. Output là số liệu.
2. Ứng dụng sức khỏe phát hiện liên hệ giữa cà phê chiều và giấc ngủ — **Insight**. Tương quan không chứng minh nhân quả.
3. Bản đồ dự báo ùn tắc và đề xuất đường khác — **Intelligence**. Người chọn đường.
4. Hệ thống phát hiện giao dịch bất thường, tạm chặn và học từ xác nhận — **Brain**. Có quyết định, thực thi và phản hồi; nếu chỉ luật cố định thì là automation.
5. Chatbot trả bảng top sản phẩm — **Analytics**. AI chỉ thay giao diện hỏi.
6. Email định kỳ liệt kê hợp đồng sắp đến hạn — **Analytics + Automation**. Ngày đến hạn là dữ kiện, không phải dự báo.
7. Model churn được tổng hợp trong báo cáo lãnh đạo — **Insight**. Output là kết luận cấp nhóm.
8. Cùng model đưa điểm rủi ro và nút liên hệ vào app đại lý — **Intelligence**. Output hỗ trợ quyết định từng khách.
9. Tự duyệt yêu cầu bồi thường đủ điều kiện và học từ hậu kiểm — **Brain**. Chỉ khi có vòng phản hồi, quyền hạn và kiểm soát phù hợp.

## Cạm bẫy
- Có AI không mặc nhiên là Brain.
- Có model không mặc nhiên là Intelligence; cùng model có thể tạo Insight hoặc hỗ trợ quyết định vận hành.
- Tự động hóa theo luật không mặc nhiên là Brain; luật cũng có thể cá nhân hóa.
- Biểu đồ không mặc nhiên là Insight; cần kết luận có căn cứ.

## Human-in-the-loop
Giao máy hành động rủi ro thấp, có thể đảo ngược, lặp lại và đo được. Giữ người phê duyệt khi hậu quả lớn, khó đảo ngược hoặc cần hiểu hoàn cảnh. Ví dụ: nhắc phí → không phản hồi sau ngưỡng cho phép → đại lý liên hệ → ghi nhận lý do → đánh giá và cải thiện chính sách. Không tự cập nhật model production thiếu kiểm định.

## Nền móng và đo lường
Customer identity/360, chất lượng dữ liệu, quyền sử dụng, consent, lineage. Đo retention, tỷ lệ đóng đúng hạn, chi phí liên hệ, khiếu nại và tác động tăng thêm qua thử nghiệm có đối chứng. Không mặc định tầng cao hơn luôn tốt hơn.
