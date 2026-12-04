---
name: system-discovery
description: Discover authorized data and system capabilities before designing use cases.
---
# Khám phá hệ thống dữ liệu
Trạng thái: quy trình đề xuất, không phải chứng nhận dữ liệu đã có.
1. Xác định phạm vi và quyền truy cập; metadata trước, không xuất record thật. Không thực hiện thay đổi trên hệ thống nguồn.
2. Kiểm kê entity, bảng, cột, grain, key, relationship, lịch sử, tần suất cập nhật, owner và phân loại bảo mật.
3. Lập ma trận use case → dữ liệu bắt buộc → nguồn → coverage → trạng thái (chưa kiểm tra / có một phần / có / không có).
4. Kiểm tra duplicate, null, join cardinality, effective date, freshness, reconcile totals và khả năng lấy dữ liệu lịch sử đúng thời điểm.
5. Báo cáo điều đã quan sát, suy luận, giả thuyết, unknown; yêu cầu owner xác nhận định nghĩa và giới hạn.
6. Chỉ lưu bài học khái quát được phép vào Public Brain; bằng chứng hệ thống thực tế ở môi trường doanh nghiệp được phép.

## Deliverables
Data inventory, relationship map, readiness matrix, validation plan, danh mục use case khả thi và các câu hỏi còn mở. Có bảng không đồng nghĩa dữ liệu đủ chất lượng.
