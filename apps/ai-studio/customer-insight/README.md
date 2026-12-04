# Customer Insight / Customer Intelligence — standalone prototype

Chỉ chứa Customer Insight, không chứa AI Studio hoặc các demo khác. Tất cả số liệu mặc định là giả lập.

## Chạy local
- **Download single HTML**: mở trực tiếp `customer-insight.html` bằng Chrome hoặc Edge. Không cần giải nén, Python, npm hay server cho các trang chính.
- **Download full page (ZIP)**: dùng khi cần source code và tài liệu cho AI tiếp tục phát triển. Giải nén trước, không mở file trong chế độ xem trước ZIP.
- `index.html` trong gói ZIP tích hợp sẵn Business Cases, Intelligence Loop, Vision & Knowledge. Các file HTML riêng cũng được giữ để dễ chỉnh sửa. Nếu trình xem trước trên điện thoại hạn chế JavaScript, dùng trình duyệt đầy đủ.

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

Các nút Download hoạt động trên bản online HTTP/HTTPS; bản local không cần đóng gói lại. ZIP không phải bản snapshot của dữ liệu người dùng đã upload; chỉ gồm mã prototype và dữ liệu demo có sẵn. 

Business Cases includes an executive proposal, agent insight, module guide and synthetic pilot calculator. INSURANCE-BRAIN.md is the reusable knowledge specification included in the ZIP; the same content is embedded in Business Cases for single HTML. Not a trained or connected agent.
