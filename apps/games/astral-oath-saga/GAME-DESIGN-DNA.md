# Design DNA — Astral Oath Saga

## Tinh thần đã chốt
- Tactical RPG 2D theo lượt, bàn cờ ô vuông, di chuyển đội quân và giao chiến với phản hồi animation rõ ràng; ưu tiên chiều sâu chiến thuật kiểu Mộc Đế PS1.
- 40 map chính mỗi phần; 3 phần dự kiến, 120 map, mở rộng phần 4+. Mỗi phần có kết thúc có ý nghĩa nhưng có không gian nối tiếp.
- Chơi đơn, có thể replay; thế giới, nhân vật và tài sản nguyên bản.

## Định hướng thiết kế (đề xuất, sẽ tinh chỉnh theo cốt truyện)
- Mỗi nhân vật có lý tưởng, điểm mạnh/yếu, quan hệ, vai trò chiến thuật; không chỉ là chỉ số.
- Class, promotion, kỹ năng, vũ khí có độ bền, địa hình, tầm đánh, cứu viện, tuyển quân, vật phẩm hiếm, nhiệm vụ và hội thoại ẩn. Không ép người chơi phải xem hướng dẫn bên ngoài để biết mọi bí mật; manh mối trong game.
- Classic permadeath có hệ quả; cân nhắc chế độ tùy chọn dễ tiếp cận. Không khóa cứng quyết định này trước khi thiết kế cốt truyện.
- Map thay đổi mục tiêu: chiếm thành, giải cứu, phòng thủ, hộ tống, thoát hiểm, sinh tồn, đàm phán. Reinforcement có cảnh báo hợp lý; AI không chỉ đứng yên. Không lặp lại 40 lần cùng kiểu trận.
- Cơ chế tăng trưởng, class, vũ khí và kinh tế cân bằng bằng playtest; nhiều đội hình khả thi, không có một lối chơi bắt buộc. RNG phải dễ hiểu, có dự báo giao chiến.
- Art direction: pixel art 2D nguyên bản, portrait, map terrain có chiều sâu, sprite battle animation, phép thuật có VFX và âm thanh; UI rõ ràng, có touch và keyboard.
- Cốt truyện: nhân vật có động cơ hợp lý, lựa chọn ảnh hưởng con người và thế giới; không viết twist vô lý chỉ để gây bất ngờ.

## Tiêu chí map hoàn chỉnh
Mục tiêu chính/phụ, địa hình, triển khai quân, enemy AI, điều kiện thắng/thua, hội thoại, phần thưởng, manh mối bí mật nếu có, cân bằng và test save/load; thử ít nhất hai chiến thuật khác nhau. Gắn trạng thái playable/verified riêng với planned/reserved.

## Yêu cầu phân nhánh đã chốt
- Kết hôn với một trong hai công chúa hoặc độc thân tạo cơ hội tuyển quân khác nhau; độc thân có đồng minh tương lai riêng.
- Trận cuối phần I có nhánh thắng và thất bại tiếp tục cốt truyện; bị bắt và chạy thoát là gameplay, số phận từng đồng đội ảnh hưởng phần II.
- Có con và thất bại: con dẫn dắt phần II cứu cha; không con và thất bại: anh hùng mới. Phần III anh hùng mới và hội tụ có điều kiện.
- Giữ bản sắc mỗi phần và tính nhất quán của lịch sử. Xem STORY-BIBLE.md và BRANCHING-NARRATIVE.md.

- Bắt buộc: story defeat ≠ mission failure. Nhánh bị bắt chỉ mở khi đạt mục tiêu thay thế; mọi map kể cả hậu chiến/đào thoát phải hoàn thành nhiệm vụ thật. Game Over không chuyển phần.
