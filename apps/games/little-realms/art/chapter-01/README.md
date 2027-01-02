# Little Realms — Chapter 01: Concept Art

**Concept Art · 02/01/2027 · Đề xuất trước sản xuất, chờ owner review.**

[Thiết kế Chapter 01](../../CHAPTER-01-DESIGN.md) · [Art direction](../../ART-DIRECTION.md) · [Nguồn/attribution](../../ASSET-LICENSES.md) · [Spec](spec.md) · [Plan](plan.md) · [Tasks](tasks.md)

Mục tiêu: minh họa cuộc sống bình thường, bí ẩn trong nhà/vườn và lần thu nhỏ ở gốc khế; chưa vào hốc, chưa gặp người tí hon. Các bảng là PNG gốc, không phải ảnh gameplay, không thay đổi canon.

## Environment

![Concept Art — Environment](01-environment.png)

Phòng ngủ, lab, tổng cảnh nhà/vườn, gốc khế với rễ chữ V và phiến đá. Đọc trái → phải, hàng trên rồi hàng dưới: phòng ngủ và hành lang; phòng lab; nhà, hiên, ao, chòi; gốc khế và phiến đá. Lab không có thiết bị thu nhỏ. Đây không phải sơ đồ xây dựng chính xác.

## Characters

![Concept Art — Characters](02-characters.png)

Cute/Adventure (góc trước/sau), ba mẹ, anh/chị, em và Bông; chỉ là đề xuất ngoại hình. Cute: yếm xanh, khăn vàng, tóc nâu đỏ; Adventure: tỷ lệ tự nhiên, khăn xanh, quần vải/da. Hai mode có cùng chức năng. Gia đình và Bông là thiết kế ngoại hình đề xuất, chưa có rig, NPC runtime hoặc duyệt chủ game.

## Items

![Concept Art — Items](03-items.png)

Ba lô, thức ăn/nước, giỏ ổi, kính, bốn nguồn clue, map, đèn pin, vòng tay một nút và thẻ. Bản đồ có trăng là biến thể đêm (N); bốn mảnh ngày không có trăng. Tập toán dùng kính hiển vi; ba clue khác dùng kính lúp. Vòng có một nút kích hoạt, chỉ xuất hiện ở đá vào đêm. Thẻ ba hình: đeo, chạm nút, đứng yên. Bảng không phải atlas UI hoặc layout puzzle chính xác.

## Storyboard

![Concept Art — Storyboard](04-storyboard.png)

Tám nhịp từ sinh hoạt đến tìm thấy vòng trong đêm; chưa thu nhỏ ở các nhịp này. 1 dọn giường; 2 giao giỏ ổi; 3 thấy nét mực; 4 kính hiển vi; 5 ghép map; 6 Bông và gốc khế ngày; 7 dấu mới đêm; 8 phát hiện vòng. Lỗi concept cần chỉnh trước sản xuất: người ba có vẻ lớn tuổi hơn bảng nhân vật; ở khung 7 dấu N trông như tờ rời, khung 8 thẻ cạnh vòng nhầm thành dấu N. Canon: N xuất hiện trên map đã ghép, thẻ cạnh vòng là ba hình thao tác.

## Ending

![Concept Art — Ending](05-ending.png)

Sáu khung hồi tưởng; khung cuối cậu đã tiny ở ngoài hốc khế, vật normal còn tại chỗ. Sáu khung theo §9: gia đình, tập vở/kính, bốn mảnh, gốc khế ngày, vòng ban đêm, tiny chưa vào hốc. Khung cuối thể hiện vật normal rời ra và vòng còn đeo. Tỷ lệ đạo cụ và góc máy minh họa chưa đủ chứng minh 17 mm/1:100; một số chi tiết người nhà và sách khác character/item sheet. Chỉ có storyboard Cute, chưa có Adventure hoặc sáu file cinematic hoàn chỉnh.

## Nguồn và kiểm tra file
Tạo mới bằng OpenAI Image Generation ngày 02/01/2027 với chỉ dẫn từ Chapter 01 Design, Art Direction và Master. Environment, Characters, Items tạo từ mô tả; Storyboard, Ending tham chiếu hai sheet mới Environment/Items để giữ thiết kế. Không nhập ảnh tham khảo chưa rõ quyền, hình thương hiệu hay asset bên thứ ba. Lưu nguyên PNG. Dùng làm tài liệu concept dự án; chưa cấp license độc lập. Phần khác nhau do AI tạo là minh họa; thiết kế Markdown quyết định canon.

Đã mở/verify và decode toàn bộ 5 PNG bằng Pillow; Git blob SHA khớp bytes cục bộ. Hash SHA-256 dùng đối chiếu bản gốc.

| File | Kích thước px | Bytes | SHA-256 |
|---|---:|---:|---|
| [01-environment.png](01-environment.png) | 1536 × 1024 | 3090084 | `02ed9805f6cbbb3af48bc9689435c5062034b064f34e284000b0b5e40c1c20a3` |
| [02-characters.png](02-characters.png) | 1536 × 1024 | 2340704 | `fc145a96a04a481621eb1f204d51a2cba19d2f153326864fd3bae6f7ca38ef48` |
| [03-items.png](03-items.png) | 1536 × 1024 | 3103322 | `1fec51121f01e27ce538b87afb8d510e7712b411617bf1df9e61314b3e2ff58e` |
| [04-storyboard.png](04-storyboard.png) | 1774 × 887 | 2994795 | `84124a48ed8ee516171a347ea4283855b6e8d902e598928d9d73db4e27ec96ec` |
| [05-ending.png](05-ending.png) | 1536 × 1024 | 3130272 | `3e2fddc67f2c3498eeeb310d151d29b643b3685e9d2d237026c8fde0db086650` |

Không dùng để nghiệm thu gameplay, VB01 hoặc production. Bước tiếp: owner review, khóa silhouette/đạo cụ, chỉnh map/clue, tạo từng still 16:9 Cute và Adventure đúng tỷ lệ, rồi mới dựng model/rig và capture runtime theo gate.
