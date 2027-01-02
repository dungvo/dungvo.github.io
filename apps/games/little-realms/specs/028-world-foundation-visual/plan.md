# Plan
1. Baseline R5, audit movement and camera/collider; F01 đo và sửa theo quãng đường thật, regression. 2. F02 xử lý collision/camera rồi kiểm thử. 3. F03–F05 scale/transition/world graph. 4. V01–V07 original art và vertical slice. 5. Q01 kiểm thử, hiệu năng và nghiệm thu. Giữ release riêng; xem Master Spec và PHASES.

## Bổ sung story-first
F01/F02 giữ gate, F03/F04/F05 kết hợp quest/world graph. S01 prologue normal→P00; S02 P00–P07; TD01 travel sau nền movement/physics; Z01 micro P09; T01 terrain prototype Native/Web trước V03; S03 P08–P11/kết V1. V07/Q01 kiểm toàn hành trình save trắng và regression; các bước phụ thuộc cụ thể xem PHASES.md. Mỗi gate playable, riêng release, runtime proof và handoff; các chi tiết lore/tuning cần owner review. Chưa triển khai trong phiên lập kế hoạch.

## Ưu tiên VB01
Dựng góc vườn riêng, nối một tương tác có hệ quả, đo trong trình duyệt, lưu ảnh gameplay và sai khác. F01/F02 giữ gate tích hợp.

### VB01 r2
Đo lại r1, dùng lưới có chỉ mục, phân vật liệu và tạo hình hai nhân vật. Kiểm thử va chạm, đổi trang phục giữa nhiệm vụ, góc gần, thắp đèn, chơi lại, so ảnh và độ trễ trình duyệt ở cùng kích thước.

### VB01 r3
Tạo lưới Blender chỉnh sửa được, xuất GLB, xem trước tạo hình, kiểm chứng trong Godot và so ảnh gameplay thật. Không dùng ảnh tham khảo làm texture.

### VB01 r4
Tạo lọn cong quanh gáy trong Blender, tách các khớp chân và đuôi khăn. Tính tư thế theo quãng đường đi thật và mặt cầu. Giảm tương phản riêng shader nước. Đóng gói URL mới, chạy Godot và kiểm Chrome bàn phím, touch giả lập. Dùng cùng điểm đầu và giới hạn cuối đường để chụp lại hai bản. Phân biệt phép đo với cảm nhận và lưu cách dựng lại cho người mới.

### S01 · Tiếng gọi sau mưa
Tái hiện vào sân F01, leo và lấy kim. Dùng lại GLB và cầu r4, viết điều khiển nhiệm vụ có điều kiện, lưu riêng. Đối chiếu khi vào, sau tương tác, chơi lại, sang P00 và hồi quy. Chỉ xuất gói mới.
## S01 r2
Dựng lòng hốc theo giới hạn đi, đổi ánh sáng và camera theo độ sâu. Nối hai ngưỡng với P00, giữ nhân vật và lưu mốc. Kiểm thử hai chiều, phím, chạm, lưu cũ và P01 ở bản riêng.

### Kiểm tra bản đóng gói
Chạy Chrome trong nhánh QA tách biệt và phục vụ gói bằng HTTP cục bộ. Kiểm SHA-256, đối chiếu ảnh phòng, hốc, hiên, chiều về. Đo khoảng thời gian giữa các khung hình lúc qua cửa. Kiểm tra riêng ô lưu cũ. Sửa khi có bằng chứng rồi kiểm tra lại.

### S01 R2 · Mép vùng châm đèn
Tái hiện vị trí (0, -0.527229) từ Chrome trên Pages. Cho phép dùng hướng dẫn trong toàn vùng châm đèn, kiểm cả sát biên và ngoài vùng, đóng gói lại rồi kiểm Web.

## Chapter 03 · Chronicles
Đối chiếu C01/C02 và master; viết/lưu 17 cảnh + phụ lục và style guide, tạo concept art gốc, kiểm HTML/caption/đường dẫn và diff; cập nhật link index, commit main theo owner, kiểm trang Pages desktop/mobile và asset. Giữ gate gameplay hiện hành.
