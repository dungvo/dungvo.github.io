# Mẫu lưu nội dung Library
Một mục nội dung trong items.json là object có:
- id: LIB-0001 (tăng số, không tái sử dụng ID đã xóa).
- title: tiêu đề rõ ràng.
- category: selflo | story | idea | knowledge | article | quote | other.
- status: inbox | draft | reference | ready | used | archived.
- created_at, updated_at: YYYY-MM-DD.
- tags: array of strings; related_project: string hoặc null.
- summary: tóm tắt ngắn; content: nội dung đầy đủ được phép lưu hoặc bản tóm tắt tự viết (Markdown đơn giản).
- content_kind: original | summary | link | excerpt; source_label: nguồn/tác giả nếu biết; source_url: URL http(s) hoặc null; không bịa nguồn.
- verification: unverified | source_checked | not_applicable. source_checked không đồng nghĩa mọi nhận định đúng.
- next_action: tùy chọn; không tự suy diễn ý định.
- visibility: public-safe (cho kho hiện tại).
Public records require explicit permission to share; if unclear, store in verified private storage only. Schema version 1: {"schema_version":1,"items":[]}. Không để dữ liệu mẫu như record thật. Kiểm tra ID duy nhất, enum, ngày, quyền chia sẻ, nguồn, nội dung và trùng lặp trước khi ghi. Khi người dùng yêu cầu lưu, giữ đúng ý/nội dung có quyền sử dụng; không tự xác nhận quan điểm hoặc đổi Brain. 
