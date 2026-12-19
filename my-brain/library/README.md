# My Library — kho nội dung được phép công khai
Độc lập với MyBrain. Nơi lưu nội dung được người dùng yêu cầu giữ lại để đọc, tìm, nghiên cứu, phát triển hoặc sử dụng sau. Một nội dung được lưu không đồng nghĩa người dùng đồng ý với nội dung, đã kiểm chứng kiến thức hoặc muốn AI thay đổi quy tắc làm việc.
Website: https://dungvo.github.io/my-brain/library/

## Phân loại
- selflo: bài viết, bản nháp, góc nhìn, nội dung ứng viên cho Selflo. Không tự xuất bản vào app.
- story: câu chuyện, truyện, nguồn tham khảo.
- idea: ý tưởng sản phẩm, sáng tạo hoặc nghiên cứu.
- knowledge: kiến thức, câu hỏi và câu trả lời đáng lưu.
- article: bài viết, nghiên cứu, tài liệu tham khảo.
- quote: câu nói, trích dẫn ngắn, tác giả/nguồn nếu biết.
- other: nội dung khác.
Có thể dùng tags và related_project để phân loại nhiều chủ đề. Mỗi record có một ID ổn định, một category chính.

## Lệnh sử dụng
- SAVE / "Lưu vào My Library" / "Lưu bài này lại": xác định nội dung được chỉ định; mặc định lưu riêng nếu chưa có phép chia sẻ public. Chỉ với nội dung được phép công khai mới đọc items.json, kiểm tra trùng, thêm record, validate JSON và commit khi có quyền. Không hỏi lại nếu nội dung và phạm vi đã rõ.
- "Lưu cho Selflo": category selflo, status draft (nếu là bản nháp) hoặc inbox; giữ trong Library, không sửa Selflo.
- "Tìm lại trong My Library": đọc/search items.json, trả đúng ID, nội dung và nguồn; không khẳng định đã lưu khi chưa có record.
- "Cập nhật LIB-...": sửa record hiện có, giữ ID, cập nhật ngày, tránh tạo bản trùng.
- "Đưa LIB-... vào Selflo": tác vụ riêng; đọc quy trình review/release của Selflo, xác nhận quyền sử dụng và thực hiện đúng phạm vi. Chỉ cập nhật trạng thái used khi đã xác minh kết quả.
- "Đưa kiến thức LIB-... vào Brain": tác vụ riêng; kiểm chứng nguồn, trích bài học tái sử dụng, áp dụng UPDATE. Không tự biến nội dung yêu thích thành quy tắc hoặc niềm tin cá nhân.

## Dữ liệu và vòng đời
Canonical file: items.json. Cấu trúc xem RECORD-TEMPLATE.md. Trang web đọc JSON trực tiếp, không có backend ghi dữ liệu. Mỗi lần lưu qua AI có quyền ghi GitHub cần xác minh record trong commit, báo ID, danh mục và link. Không cần cập nhật snapshot Brain cho nội dung items.json; chỉ cập nhật catalog khi sửa hướng dẫn Brain. Trạng thái inbox, draft, reference, ready, used, archived; đây là trạng thái quản lý nội dung, không phải xác minh sự thật.
Ưu tiên giữ nguyên nội dung do người dùng/AI tạo và được phép chia sẻ khi người dùng yêu cầu lưu đầy đủ; không tự rút gọn làm mất ý. Với tài liệu bên thứ ba, lưu link, metadata, tóm tắt tự viết và trích dẫn ngắn được phép; không sao chép nguyên tác có bản quyền khi chưa có quyền. Ghi rõ nguồn, phân biệt câu chuyện có thật, hư cấu, giả thuyết, chưa xác minh.

## Public / Private gate
Chỉ ghi items.json ở đây khi có quyền công khai nội dung cụ thể. Lệnh SAVE chung mặc định là private: kiểm tra repo riêng đã xác minh visibility và phân loại theo [Privacy Classification](../workflows/PRIVACY-CLASSIFICATION.md). Nếu chưa có quyền private, báo chưa lưu; tuyệt đối không fallback sang Public. Không lưu trao đổi riêng, ý tưởng nhạy cảm, bản nháp chưa công bố, dữ liệu công ty, secrets hoặc tài liệu hạn chế. Kho public có thể giữ template và các bài được chọn công khai. Không bật GitHub Pages public cho Library riêng. Chỉ tham chiếu nội dung đã có thay vì lưu lại body; private chỉ lưu delta/ghi chú riêng và reference. Kiểm tra đích và quyền mỗi lần ghi.
