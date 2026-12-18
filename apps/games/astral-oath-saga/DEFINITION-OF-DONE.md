# Definition of Done cho từng phiên Tinh Thệ Ký

Áp dụng cho mọi phiên sản xuất. Đây là điều kiện bổ sung cho PRODUCTION.md và AGENTS.md. Mục tiêu mỗi phiên là một kết quả mới có thể dùng trong game chính. Số commit, số dòng sửa và trạng thái hoàn tất của lịch không đo chất lượng.

## Chốt mục tiêu trước khi sửa

Ghi SHA đầu phiên trên nhánh thực hiện, phiên bản web gần nhất và thẻ đủ điều kiện. Chọn một thao tác người chơi, mô tả điều trước đây chưa làm được và kết quả mong đợi. Đối chiếu phiên trước để tránh báo lại phần đã có. Lưu ảnh hoặc clip gốc cùng vị trí, góc máy và tình huống. Nếu game lỗi khi mở, ghi lại lỗi. Không hạ chuẩn sau khi làm.

## Đạt phiên khi thỏa tất cả điều kiện

1. Có thay đổi mới trong godot/ đã commit, đi tới được từ game chính. Có đường dẫn bản chơi hoặc SHA có thể checkout kèm lệnh mở, thao tác tái hiện và giới hạn thiết bị. Lab riêng, patch chưa áp dụng, build lại nguyên trạng, tài liệu và test đơn lẻ không đạt.
2. Đạt ít nhất một loại kết quả dưới đây. Nếu thay đổi quá nhỏ, kết hợp các bước liên quan thành một tính năng dùng trọn vẹn.
3. Đã chạy game, tự thực hiện thao tác, kiểm tra trường hợp biên và thử lại một luồng liên quan vốn đang hoạt động. Không còn lỗi nghiêm trọng do thay đổi gây ra. Với combat, kiểm tra HP, khóa animation và chuyển lượt. Với campaign, thử thắng, thua và tải lại. Ghi engine, nền tảng, kết quả quan sát thật. Kiểm tra tĩnh không thay thế chơi thử.
4. Có cặp ảnh hoặc video trước/sau trong runtime/ và đã mở đối chiếu. Dùng clip khi thay đổi phụ thuộc chuyển động. Có thể dùng ảnh trước từ đúng bản gốc. Ảnh sau phải là bằng chứng mới. Không dùng mockup. Kiểm tra thủ công chất lượng, tính chính xác và khả năng tái hiện.
5. Kiểm tra diff, bằng chứng, lưu báo cáo và xác minh commit. Không gọi là đã lên web cho đến khi thử URL mới. Bản thử tương thích khác 4.4.1 phải ghi rõ, không được tính là phát hành chuẩn.

| Loại | Mức thay đổi tối thiểu | Ví dụ chưa đạt |
|---|---|---|
| gameplay | Một quyết định mới có hệ quả quan sát được, thử cả hai kết quả | Nút chưa tác động tới trận |
| visual | Hai cải tiến độc lập cùng cảnh, nhận ra khi chơi ở tốc độ thường, không che ô hoặc quân | Chỉ đổi màu, tăng hạt hay chỉnh thời gian |
| unblock | Tái hiện lỗi chặn một thao tác quan trọng, sửa để chơi trọn luồng và thử lại lần hai | Thêm log, chỉ cài công cụ |

Ví dụ G1 đạt khi nước có dòng chảy và bóng cầu bám đúng địa hình, video trước/sau cho thấy cả hai, chọn quân đi qua cầu và AI trả lượt bình thường. Nếu chỉ làm nước, tiếp tục bóng cầu trong cùng phiên. B1 chỉ thiết lập build là tiến độ kỹ thuật, cần hoàn thành thêm kết quả người chơi trong phiên, ví dụ G1.

## Vòng sửa và thử lại

- Dành thời gian chạy thử sớm. Khi trượt tiêu chí, ghi lỗi, thay đổi cách làm, sửa rồi chạy lại tiêu chí trượt và hồi quy trong cùng phiên. Không kết thúc sau lần thử đầu. Nếu vẫn trượt, thực hiện vòng sửa thứ hai khi khả thi. Hai vòng không phải mức trần hoặc điều kiện tự động đạt.
- Nếu cách hiện tại bị chặn, thử phương án khác khả thi ngay. Ghi blocked và next cho thẻ bị chặn, chọn thẻ độc lập đủ điều kiện, giữ nguyên chuẩn. Không lặp thao tác vô ích, không tự tạo lịch mới. Nếu hết thời lượng hoặc không có cách kiểm chứng, lưu việc an toàn trên nhánh, không đưa bản lỗi lên web.
- CHƯA ĐẠT khi còn thiếu bất kỳ điều kiện nào. Ghi rõ đã làm, đã thử, lý do, nhánh, bước sửa đầu phiên tới. Ưu tiên xử lý phần còn thiếu trước việc mới. Nếu cùng lỗi lặp hai phiên, thay cách triển khai hoặc môi trường và nêu phụ thuộc cần giải quyết. Không dùng lại commit cũ như thay đổi mới.
- ĐẠT PHIÊN khi đủ các điều kiện. Thẻ vẫn doing nếu thiếu bất kỳ phần nào trong accept. Chỉ cho done khi đủ toàn bộ accept và needs. Tách riêng trạng thái phiên, thẻ và phát hành.

## Ghi bằng chứng

Từ thư mục game, chạy python3 production.py để chọn thẻ. Sau khi commit phần game, giữ HEAD tại SHA đã thử. Sao chép session.example.json sang runtime/<ngay-gio>-<the>/session.json. Ghi base và result đủ 40 ký tự, entry là cách mở, steps là cách thử, test và regression ghi kỳ vọng cùng kết quả thực. Ghi effects riêng từng thay đổi. Đường dẫn media tính từ thư mục game. Chỉ đặt cờ true khi đã kiểm tra. Để card_acceptance trống cho đến khi đủ toàn bộ yêu cầu thẻ.

Chạy `python3 production.py --check runtime/<ngay-gio>-<the>/session.json` trước khi chuyển thẻ sang done. Khi đủ cả thẻ, ghi đúng nội dung accept vào card_acceptance, thêm đường dẫn báo cáo cuối danh sách evidence, chuyển done rồi chạy lại `python3 production.py`. Commit bằng chứng, bảng và handoff cùng nhau, xác minh file trên nhánh. Giữ lịch sử SHA hoặc cập nhật chứng cứ sau khi đổi lịch sử. Nếu chỉ có connector, đọc bảng, lưu tiến độ và giữ doing hoặc blocked cho tới khi xác minh được. Không tạo bằng chứng giả.

Công cụ kiểm tra Git, đường dẫn và khai báo. Nó không xem được nội dung clip, không tự chơi và không thay thế đánh giá thủ công. Không phải khóa merge trên GitHub.

Báo cáo ngắn gồm ĐẠT PHIÊN hoặc CHƯA ĐẠT, trước → sau, cách thử, bằng chứng và SHA, hồi quy, trạng thái web, việc còn lại. Ghi số lần sửa và kết quả từng lần nếu có.
