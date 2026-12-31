# V1 Polish r2 · 31/12/2026 · Đang làm

## Phản hồi và xử lý
- P04: thao tác tay hoặc chạy dùng gait riêng; tốc độ hoạt ảnh theo tỷ lệ vận tốc thực tế và tốc độ đích, blend nghiêng thân, nhịp, khuỷu tay, gập gối. P05 chạy do kéo cần mạnh / Shift / dẫn đường. Giữ nguyên vận tốc gameplay. Không tạo rig mới.
- P04/P05: cho ngước tới -0.96 rad, bỏ giới hạn ép nhìn xuống, giữ mặt nền và kiểm tra camera không xuống dưới mặt đỡ. Chuột và cảm ứng giữ cùng bộ điều khiển hiện tại. Zoom không đổi vật chủ, hướng hoặc tọa độ.
- Giữ 1:100. Cỏ LOD gần tiny: 625 cụm tối đa, mỗi cụm 5 phiến cong, ổn định theo tọa độ, cập nhật theo ô 4.6 đơn vị, không thêm collision. Không mọc trong nước, trên lá ở bến, trong nội thất hoặc vùng cấm. Đất/cỏ giảm tương phản nhiễu, lá thêm vi chi tiết. Chưa thay topology hay tăng địa hình vật lý.
- Bản thử r2 dùng ô riêng lr.trial.polish.v1.r2, nếu trống đọc ô r1, không ghi ngược. Không ghi đè story hoặc r1. P12 hoãn.

## Kiểm thử
- Godot 4.8: 12/12 nhóm pass, gồm chapter P00–P11. Bài polish thêm 240 tư thế đi/chạy/dừng, kiểm tra run blend, mặt đỡ giày, camera ngước ở vườn và P05, lưu/đổi cỡ giữ góc, cỏ deterministic và giới hạn instance. Gói Web giải nén kiểm tra Journey pass.
- SHA256 gói: 38c37bb801ea222baa76dff11e7d66835b0e5bc11cd21c3f67a58dff539392dc.
- Cần kiểm tra render thực tế, camera drag và FPS (desktop/touch mô phỏng, Safari iPhone thật chưa thử). Bản thử đã phát hành [r2](https://dungvo.github.io/apps/games/little-realms/releases/polish-v1-r2/?home=1) · [P05](https://dungvo.github.io/apps/games/little-realms/releases/polish-v1-r2/?p=5) · [PR #212](https://github.com/dungvo/dungvo.github.io/pull/212) · source `cfe9c40dc5d516c0c987aecd4c9bbef31ff94338` · main build `dd1b6cf135878300678fffc8502cb9020683dba5` · [Pages thành công](https://github.com/dungvo/dungvo.github.io/actions/runs/52936594727). SHA-256 tải công khai đã khớp. [Chrome r2 trên Pages](https://github.com/dungvo/dungvo.github.io/actions/runs/52936770249) đang chạy, chưa có kết quả ảnh. Không đánh dấu đã nghiệm thu trước khi có bằng chứng.
