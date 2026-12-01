# Customer Insight / Customer Intelligence — standalone prototype

Chỉ chứa Customer Insight, không chứa AI Studio hoặc các demo khác. Tất cả số liệu mặc định là giả lập.

## Chạy local
1. Giải nén customer-insight.zip.
2. Mở customer-insight/index.html trong Chrome, Edge hoặc Firefox. Phần HTML/JS/SVG/Canvas và upload JSON chạy ở trình duyệt.
3. Khuyến nghị chạy HTTP local nếu trình duyệt giới hạn file://:
   - Mở Terminal tại thư mục customer-insight.
   - Chạy `python3 -m http.server 8000` (Windows có thể dùng `py -m http.server 8000`).
   - Mở http://localhost:8000/ .
   - Không cần npm install hoặc backend.
4. WebGL 3D nâng cao tải Three.js từ CDN jsDelivr khi người dùng bấm mở, cần Internet. Graph 2D và Canvas Galaxy không cần thư viện này. Không tuyên bố toàn bộ tính năng offline tuyệt đối.
5. Không đưa dữ liệu thật lên GitHub. JSON upload xử lý trong bộ nhớ trình duyệt; nội dung upload không được đưa vào ZIP.

## File
index.html — dashboard và các module; intelligence.html — business cases; vision.html / VISION.md — kiến thức; loop.html — visual Intelligence Loop; download.js — đóng gói ZIP phía client; AGENTS.md — hướng dẫn phát triển; README.md — hướng dẫn local.

Nút Download full page hoạt động trên HTTP/HTTPS. ZIP không phải bản snapshot của dữ liệu người dùng đã upload; chỉ gồm mã prototype và dữ liệu demo có sẵn. 
