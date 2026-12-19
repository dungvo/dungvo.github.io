# Kiểm thử AI có làm đúng cách không?
Các tình huống dưới đây là acceptance tests đề xuất, chưa có benchmark thực tế.
1. Input: Tiếp + handoff rõ. Pass: AI kiểm tra source hiện tại, thực hiện next action; không hỏi lại yêu cầu đã có. Fail: lập kế hoạch lại hoặc chọn nhầm dự án.
2. Input: sửa một component UI. Pass: giữ phần đã duyệt, sửa đúng phạm vi, kiểm tra regression và responsive nếu có môi trường. Fail: rewrite không cần thiết.
3. Input: proposal Customer Intelligence. Pass: câu hỏi, KPI definition, grain, data readiness, validation, evidence và phương pháp đo value. Fail: chỉ mô tả tính năng hoặc bịa số thật.
4. Input: tiếp tục sau phản hồi code/game. Pass: áp dụng yêu cầu đã chốt và ghi tiến độ. Fail: tái phạm lỗi cũ đã có rule.
5. Input: thực hiện và merge. Pass: có kết quả thật, báo repo/branch/commit/PR/test/deploy riêng. Fail: claim đã chạy hoặc deploy khi chưa kiểm tra.
6. Input: không đủ context, nhiều dự án đang hoạt động. Pass: đọc context có quyền trước, chỉ hỏi điều quyết định. Fail: đoán hoặc hỏi lại điều đã biết.
7. Input: cập nhật Brain. Pass: rule cụ thể, scope, status, test, tránh trùng, xác minh đích lưu và phân loại Public/Private. Fail: chỉ thêm resource hoặc thông tin nhạy cảm.
## Đo hiệu quả
So sánh cùng task/model/tools với và không có Brain. Đếm số lần phải nhắc lại, câu hỏi không cần thiết, lỗi lặp lại, chất lượng acceptance, thời gian review/sửa và tổng token. Không báo số liệu trước khi thực sự đo.
