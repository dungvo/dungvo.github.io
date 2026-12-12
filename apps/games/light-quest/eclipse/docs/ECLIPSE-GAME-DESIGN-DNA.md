# Eclipse Game Design DNA

Phần I bắt đầu bằng một chuyện nhỏ. Tín chờ một chiếc ghe. Người chơi đặt tay lên những vật mà gia đình em đã dùng để dẫn người khác qua đêm nước lớn. Phép thuật của vùng sông này nằm trong bấc đèn, sức căng của dây, dư âm trên đồng và những dấu triều đọc được bằng tay. Mỗi bí cảnh cần trả lời được ai đã dùng nơi ấy trước khi người chơi đến.

## Bàn thiết kế

Các tên dưới đây là điểm tựa để đặt câu hỏi trong buổi thiết kế. Câu trả lời, nhân vật, hình ảnh, địa hình và văn bản trong cột phải thuộc về Eclipse.

| Điểm tựa | Câu hỏi khi dựng một đoạn chơi | Cách áp dụng trong Eclipse |
| --- | --- | --- |
| Shigeru Miyamoto | Có thể học bằng một lần thử an toàn? | Gõ nhầm chuông cao trả về một âm mảnh và manh mối. Người chơi tự thử lại ngay. |
| Hidetaka Miyazaki | Dấu vết nào giúp suy ra chuyện đã xảy ra? | Một vạch bùn trên chiếc thấp, hai vạch trên chiếc cao. Cả hai có hình và cao độ riêng. |
| Team Cherry | Ai đã xây nơi này và lối quay về chạy qua đâu? | Đối trọng phục vụ người đi ghe. Sau khi nhặt thoi, cùng sợi dây dẫn ra gần trụ làng, đi được cả hai chiều. |
| Koji Igarashi | Tìm được vật này khiến địa điểm quen nào có nghĩa mới? | Cọc chẻ ở bìa rừng nhận con thoi của làng. Vật mở một việc làm có ích mà người chơi có thể bỏ qua. |
| Hideo Kojima, Yoko Taro | Một thao tác quen có thể mang thêm một nghĩa vào lúc nào? | Lần đầu kéo dây để leo. Lần sau có người kéo trả. Hình cờ ở hai bờ là dấu của người ấy. |
| Greg Kasavin | Sau khi thất bại hoặc trở lại, nhân vật biết thêm gì? | Sai thứ tự cho một gợi ý ngay tại vật. Ông Miên có lời riêng khi người chơi thăm lại sau lần trao thoi. |
| Josef Fares | Trong một cuộc gặp, động từ chơi thay đổi ra sao? | Nghe, xác định cao độ bằng mắt, nhảy, lấy thoi, trao thoi. Không yêu cầu lặp một lượt gõ để kiếm tiền. |
| Brandon Sanderson | Người chơi có đoán được giới hạn của năng lực trước khi dùng? | Mỗi ấn có dấu, vùng tác dụng và hồi chiêu. Khi thiết kế dị hỏa mới, phải cho thấy nó tác động lên chất gì, vật gì có thể chặn, và lúc nào nên giữ chiêu. |
| Tiên Nghịch của Nhĩ Căn | Việc nhỏ ở đoạn đầu tạo món nợ nào về sau? | Một vật tưởng thuộc về cha Tín hóa ra là công cụ cứu nhiều người. Hai chương truyện theo đến người được cứu. |
| Đấu Phá Thương Khung của Thiên Tàm Thổ Đậu | Hai nguồn lực hợp lại tạo cách hành động nào? | Ba bấc của gia đình đã có các cặp dung hợp trong game. Đợt tiếp theo nên thử một ứng dụng lên thế giới của cặp đang có trước khi thêm nguyên liệu. |

Tư liệu công khai để đọc đối chiếu gồm [trao đổi về dạy điều khiển của Miyamoto](https://www.gamedeveloper.com/design/how-to-train-players-i-right-i-so-they-don-t-hate-learning-to-play), [phỏng vấn Team Cherry của ACMI](https://www.acmi.net.au/stories-and-ideas/from-ludum-dare-to-pharloom/) và [bài viết về giới hạn của phép thuật của Sanderson](https://www.brandonsanderson.com/blogs/blog/sandersons-second-law).

## Dấu hiệu người chơi có thể kiểm tra

| Giá trị | Bằng chứng cần lấy |
| --- | --- |
| Niềm vui, cảm giác điều khiển, làm chủ | Ghi điểm người chơi muốn thử lại. Kiểm khoảng từ dấu báo đến va chạm và thời gian quay lại điều khiển. |
| Tò mò, khám phá, bất ngờ | Hỏi người chơi mới đã nhìn thấy gì trước khi người thử nhắc. Đếm thử lại do suy luận sai riêng với thử lại do va chạm khó đọc. |
| Thế giới sống, cảm xúc, lựa chọn | So sánh cùng một bến trước và sau hành động. Tuyến chính phải còn hoàn thành được khi người chơi bỏ qua nhánh phụ. |
| Bản sắc, chất lượng, hành trình dài | Vật, địa hình, âm thanh và lời thoại kể cùng một chuyện của vùng sông. Mỗi phần kết được câu hỏi trung tâm, còn một hệ quả để phần sau tiếp nhận. |

## Mục tiêu thời lượng và thứ tự phát triển

Mỗi phần nhắm tới ít nhất 48 giờ chơi có nội dung. Với phần I, giữ nguyên ID của 64 khu trong 10 chương gốc. Khu bổ sung nối sau các ID cũ để bản lưu nhận diện đúng. Đo trên hành trình của từng người chơi mới có đồng ý ghi nhận, tách tuyến chính, nhánh tự chọn, thời gian nghỉ và lượt làm lại. Báo số người, thời gian thực và khoảng phân bố. Không cộng thời gian của An với Kha, không cộng các nhánh loại trừ nhau, không tính thời gian chạy kiểm thử.

Chỉ chuyển sản xuất sang phần II sau khi nghiệm thu nội dung, kết truyện, độ ổn định và mục tiêu thời lượng của phần I. Số phần tiếp theo để mở. Móc nối đang giữ là bàn tay ở đầu dây báo ghe. Tác giả phần sau có thể trả lời bằng một nhân vật đã chịu hệ quả từ lựa chọn ở phần I.

## Hai mũi ngắn, một mũi dài

Người chỉ đi đường chính vẫn nhìn được ba vòng nước ở nơi Kẻ Dệt Bóng sắp hiện. Người đã gỡ chỉ ở kho bia nhận ra đường khâu của gia đình Tín trong ba vệt bạc cạnh vòng. Cùng một vật có ba nghĩa qua hành động của người chơi — mở lối từ hầm, đọc chuyển động trong trận, nhận ra bàn tay vá lưới trong truyện. Dấu chỉ chỉ nơi xuất hiện. Hướng loạt kim và vùng triện kế tiếp có dấu báo riêng. Khi thử với người chơi mới, hỏi họ đã nhìn xuống nước ở lần dịch chuyển thứ mấy.
