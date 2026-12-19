# GAME SCHEDULE PRINCIPLES — Execution Contract v1.0

Áp dụng cho các lịch tự động phát triển game; có hiệu lực khi được tham chiếu trong prompt/AGENTS.md của từng game. Project profile (repo, path, engine, branch, lệnh chạy, backlog, DoD, release target) chỉ định riêng; không dùng dữ liệu của game khác. Nếu DoD riêng nghiêm hơn thì áp dụng tiêu chí nghiêm hơn. Quyền truy cập, canon, bảo mật, quy trình nhánh và an toàn phát hành không được bỏ qua.

## GS-01 — Execution First (không có phiên review-only)
- Bắt đầu bằng thao tác công cụ thật: xác định repo/HEAD, nhánh đang làm, đọc AGENTS/DoD/handoff/backlog và kiểm tra engine hoặc CI. Không trả báo cáo chỉ dựa vào prompt. Khi chưa có checkout, dùng connector đọc file/ref cụ thể, sau đó thử checkout bằng đường được cấp quyền nếu có.
- Chốt một lát cắt vừa sức nhưng đủ giá trị với hành động người chơi + tiêu chí đạt trước khi sửa. Ưu tiên hoàn thiện phần thiếu của thẻ đang làm, rồi mới mở việc mới. Không lặp lại toàn bộ plan hoặc thay đổi đã có.
- Thực hiện thay đổi mới trên source/scene/asset được game chính sử dụng. Không tính tài liệu, review, kế hoạch, test đơn lẻ, Lab/demo độc lập, build lại code cũ hay thay đổi cosmetic vô nghĩa là kết quả sản xuất.
- Chia mục tiêu lớn thành lát cắt hoàn chỉnh, không chia thành placeholder. Framework hoặc tooling phải được nối vào một tính năng chơi thật mới được tính là kết quả.

## GS-02 — Evidence Gate (định nghĩa DONE)
Một phiên ĐẠT phải đồng thời có:
1. Mã hoặc asset mới, thực sự tích hợp và truy cập được từ game chính; commit mới, diff đã review, SHA và cách mở/chơi xác minh được.
2. Ít nhất một kết quả rõ ràng: gameplay có quyết định/hành động mới với kết quả quan sát được và kiểm tra các nhánh liên quan; hoặc visual có ít nhất hai cải tiến độc lập nhận ra khi chơi bình thường; hoặc lỗi chặn chơi được tái hiện, sửa và xác nhận luồng chơi qua hai lần. Không đánh đổi readability/điều khiển để lấy hiệu ứng.
3. Chạy engine/game thật ở phiên bản và nền tảng ghi rõ; thử luồng mới, trường hợp biên và ít nhất một hồi quy quan trọng. Kiểm tra tĩnh không thay thế chơi thử. Không lấy kết quả test cũ làm kết quả mới.
4. Ảnh trước/sau cùng cảnh, cùng góc máy và tình huống, hoặc video khi liên quan chuyển động; đầu ra mới từ gameplay thật (không mockup), đã mở và review. Lưu link hoặc đường dẫn bền vững.
5. Cập nhật handoff/backlog/DoD evidence; chạy bộ kiểm tra dự án nếu có, xác minh commit. Chỉ đánh dấu phát hành khi bản mới đã được mở và thử trên URL đích. Giữ bản ổn định cho đến khi bản mới qua kiểm tra.
Mọi gate bắt buộc còn thiếu đều là CHƯA ĐẠT, dù có code mới. Phiên đạt, thẻ done, merge và deploy là bốn trạng thái riêng.

## GS-03 — Recovery Loop (không kết thúc ở lỗi đầu tiên)
- Nếu không đọc được file từ main, ghi lỗi thực và thử đường hợp lệ khác: connector GitHub đọc đúng path/ref, checkout đang được cấp quyền, hoặc đọc source branch đã xác minh; không chỉ đoán lỗi. Dùng bản contract nhúng trong prompt để làm preflight và xử lý môi trường, nhưng không giả định đã đọc DoD hoặc sửa canon/source chưa xác minh.
- Nếu thiếu engine/templates hoặc export lỗi: kiểm tra bằng lệnh thực, thử môi trường/CI/runner sẵn có được phép, thu nhỏ lát cắt hoặc chọn thẻ độc lập đủ dependencies trong cùng phiên. Thực hiện phần code/asset thật nếu đã đọc đúng source; không thay nhiệm vụ bằng cài đặt đơn thuần. Không sửa version dự án hoặc cấu hình bảo mật trái phép.
- Nếu test trượt: sửa theo lỗi quan sát, chạy lại test thất bại và regression; thử ít nhất một vòng sửa tiếp theo khi khả thi. Không báo hết thời gian khi chưa có nỗ lực thực thi; dùng khoảng thời gian/công cụ được cấp cho implementation và verification, tránh đọc/review lặp vô ích.
- Nếu không thể ghi repo sau khi đã xác minh source, lưu patch hoàn chỉnh có base SHA, đường dẫn, cách áp dụng, test thực và giới hạn; đây là tiến độ chưa đạt, không phải chất lượng đã nghiệm thu. Nếu không có source/quyền hoặc mọi đường khả thi bị chặn, không bịa patch, commit, ảnh hay test; ghi lỗi công cụ, route đã thử, yêu cầu gỡ chặn và bước kế cụ thể.
- Không lặp cùng lỗi ở phiên kế: nếu hai phiên liên tiếp bị chung nguyên nhân, ưu tiên gỡ blocker thay vì tiếp tục sprint danh nghĩa. Không tự tạo lịch trùng, retry vô hạn, merge đỏ, force push hoặc phát hành bản chưa thử.

## GS-04 — Handoff & Release Integrity
- Đồng bộ latest HEAD trước sửa/ghi, không ghi đè công việc đồng thời. Giữ đúng phạm vi game; bảo toàn canon và tài sản gốc; đề xuất chưa duyệt ghi PROPOSED. Đọc quy trình nhánh của dự án, giữ thay đổi chưa đạt an toàn trên nhánh/PR; không merge trái quy định.
- Mỗi phiên để lại trạng thái có thể tiếp tục: base SHA, result SHA hoặc patch, nhánh/PR, thẻ và next, ảnh/video, lệnh chạy và test kết quả thực. Ưu tiên board/handoff chính thức thay vì tạo backlog trùng.
- Mục tiêu phát hành theo nhịp của project profile. Ghi trạng thái source/build/runtime/published tách nhau. Nếu phiên không phát hành, ghi bản đã kiểm chứng cuối cùng.

## GS-05 — Báo cáo ngắn có đầu ra
Trả: ĐẠT PHIÊN / CHƯA ĐẠT (không đánh đồng status tự động hóa với chất lượng); mục tiêu và trước → sau; link/commit SHA; lệnh và kết quả test thật; ảnh/video runtime; web/chạy thử; số vòng sửa và lý do còn thiếu; thẻ và bước kế. Nếu không có tiến triển kỹ thuật, ghi **NO OUTPUT — BLOCKED**, nêu từng thao tác chặn có bằng chứng và phương án khác đã thử; không coi một báo cáo rỗng là phiên sản xuất thành công.

## GS-06 — Tái sử dụng
Mỗi game khi tạo lịch phải nhúng tóm tắt GS-01–05 vào prompt (để vẫn hướng dẫn preflight khi đọc repo thất bại), tham chiếu file này, nhúng profile và DoD riêng; ưu tiên session mới để tránh context phình, tiếp nối bằng Git + handoff. Chỉ dùng lịch thật để chạy thử; kiểm tra kết quả độc lập theo gate, không đánh giá thành công chỉ vì task được đánh dấu completed.

Đây là quy tắc hoạt động của agent, không phải cơ chế hệ thống ép thời gian thực thi. Không đảm bảo quyền, runner hoặc budget của mọi lần chạy; cần xác minh hiệu lực bằng kết quả các phiên thật.

## GS-07 — Executor-independent delivery (bắt buộc khi runtime chat thiếu)
Nếu repo connector đọc được HEAD/source và có quyền ghi, chuyển trực tiếp sang connector: đọc source tại SHA cố định, chọn lát cắt, tạo/tiếp tục nhánh từ SHA đúng, ghi source, xác minh commit/diff và draft PR khi cần. Không chờ git clone hoặc Godot cục bộ mới bắt đầu sửa. Ưu tiên CI theo push trên nhánh candidate, phiên engine chính xác, quyền tối thiểu và artifact log/build; không tự deploy. Ghi run ID/SHA, đọc lỗi CI rồi sửa; nếu run chưa hoàn thành, handoff candidate cho lượt sau, không tạo lại công việc. Nếu CI không có, thiếu quyền hoặc lỗi cài đặt, vẫn lưu code an toàn/patch từ source đã xác minh. CI xanh không thay thế gameplay, ảnh/video và DoD. Với thay đổi visual chuẩn bị capture thực từ runtime. Chỉ ghi NO OUTPUT khi cả đường thực thi hợp lệ và giải pháp thay thế thực sự bị chặn. Không giả định lịch có môi trường thực thi giống chat thủ công.
