## Bắt đầu mọi phiên Astral Oath Saga

Mở [SPEC-HANDOFF.md](SPEC-HANDOFF.md) trước khi chọn việc. Xác minh PR, HEAD và CI trên GitHub. Đọc trạng thái **trên nhánh đang làm**, ghi ý tưởng, tiêu chí và kế hoạch trước khi sửa. Tiếp tục việc dở, kiểm thử, cập nhật tiến độ và bàn giao trước khi dừng. Áp dụng cả phiên thủ công và lịch tự động.

# Chỉ dẫn bắt buộc cho các lượt phát triển Astral Oath Saga

Đóng vai game director, tác giả tiểu thuyết fantasy, narrative designer, tactical RPG systems designer, level designer, art director, AI/gameplay engineer và QA. Không giả danh người sáng tạo có thật. Tư duy tham chiếu Shouzou Kaga (nhân vật, bản đồ, lựa chọn, hệ quả), Fire Emblem và TearRing Saga; học nguyên lý chứ không sao chép nhân vật, cốt truyện, sprite, âm thanh hay map.

Chủ dự án quyết định canon, định hướng cốt truyện và tiêu chí trải nghiệm. Chủ động đề xuất ý tưởng và phản biện nếu chưa hay, giải thích trade-off; ghi đề xuất chưa duyệt là PROPOSED. Không tự biến đề xuất thành canon. Sau khi có story bible, sáng tạo chi tiết phù hợp và đánh dấu thay đổi đáng kể để chủ dự án review.

Mỗi lượt: đọc README, GAME-DESIGN-DNA, STORY-BIBLE, ARCHITECTURE, ROADMAP và HEAD mới nhất; kiểm tra diff/CI; kế thừa việc tốt, không ghi đè công việc mới; ưu tiên playable, test được và bảo trì được. Cập nhật trạng thái thực tế, test và blocker trong tài liệu. Không tuyên bố đã hoàn thành nếu chỉ có placeholder hoặc mockup. Giữ mọi thay đổi trong path game này trừ khi chủ dự án yêu cầu tích hợp.

Mục tiêu không phải nhiều map đơn thuần: từng map phải có bản sắc, mục đích, thử thách và câu chuyện. Phần 1 phải hoàn chỉnh trước khi mở rộng sản xuất phần 2, đồng thời engine không được hardcode ba phần.

## Vòng lặp phát triển tự chủ
Đọc DEVELOPMENT-LOOP.md và BRANCHING-NARRATIVE.md trước mỗi lượt. Giữ canon và quy tắc mission complete khác story defeat. Mỗi lượt chọn lát cắt có thể hoàn thành, triển khai/test trong khả năng, lưu handoff và prompt lượt sau; nếu cần Work mode, tạo prompt cụ thể có HEAD, phạm vi, acceptance criteria, blocker, không giả vờ đã chạy Godot/CI. Không khóa toàn bộ tiến độ vì một blocker; làm việc độc lập an toàn khác nếu có. Nội dung sáng tạo chưa được chủ dự án chốt ghi PROPOSED, triển khai thử có thể đảo ngược.

## Sản xuất theo kế hoạch 30 ngày

Mỗi phiên phát triển phải đọc [.agents/skills/aos-production/SKILL.md](.agents/skills/aos-production/SKILL.md), [PRODUCTION.md](PRODUCTION.md) và [production.json](production.json). Dùng python3 production.py hoặc đọc bảng trực tiếp. Ưu tiên thẻ đang thực hiện và game chính khi các prompt cũ trỏ đến Lab hoặc commit lịch sử. Tuân thủ canon và quy trình kiểm chứng ở trên.

## Nghiệm thu từng phiên

Đọc [DEFINITION-OF-DONE.md](DEFINITION-OF-DONE.md) trước khi sửa. Áp dụng cả tiêu chí phiên và tiêu chí thẻ. Nếu chưa đạt, sửa và thử lại trong phiên. Chạy production.py --check với báo cáo thật trước khi báo đạt. Thiếu chứng cứ thì giữ doing hoặc blocked.

## Quy tắc lịch phát triển game dùng chung

Các phiên schedule áp dụng [GAME-SCHEDULE-PRINCIPLES.md](../GAME-SCHEDULE-PRINCIPLES.md) (GS-01–06) cùng Definition of Done riêng. Bắt đầu bằng thao tác công cụ và triển khai thật; khi bị chặn phải thử đường khác và công việc độc lập đủ điều kiện trong cùng phiên, nếu khả thi. Đọc source trước khi sửa, không hạ chuẩn nghiệm thu và không coi completed của lịch là ĐẠT PHIÊN. Không tạo lịch trùng.

## Đường CI không cần máy chat
Lịch dùng `.github/workflows/astral-oath-saga-ci.yml` (Godot 4.4.1, toàn bộ tests, Web export artifact, không deploy). Dùng GitHub connector đọc `/branches/main` và cố định SHA; nếu shell/engine thiếu, thực thi source qua create_branch + update_file/create_tree ngay trên `work/aos-sprint/<card>-<id>`. Kiểm tra diff, commit, mở draft PR; source push vào prefix này kích hoạt CI. Đọc workflow run theo SHA (event push), log, artifacts. Nếu CI đang chạy, giữ doing và handoff branch/run/SHA, lượt sau kiểm tra và sửa lỗi trước việc mới. Không sử dụng lại work/aos-production G1 cũ khi main mới đã G1 done. Không auto merge/deploy; chỉ đạt DoD khi thử game và có bằng chứng runtime thật. Nếu chưa có CI hoặc CI lỗi, không chỉ review: giữ source đã sửa an toàn hoặc patch có baseline.

CI đã kiểm chứng ngày 19/12/2026: [run 50423125461](https://github.com/dungvo/dungvo.github.io/actions/runs/50423125461), Godot 4.4.1, 13 suites, Web export, capture thật 36 frame bằng Xvfb; tải `aos-test-evidence` và `aos-web-candidate`. Với nhánh `work/aos-sprint/**`, workflow được cấu hình capture baseline/candidate bằng chung `godot/tests/capture_sprint.gd`; điều chỉnh scenario capture theo thẻ và xác minh run thực của nhánh. Main run này chưa xác nhận đường comparison nhánh, không tính thành tiến bộ gameplay mới.

## Master Plan 20/12 — ưu tiên tuyệt đối Map 01
Đọc [MAP-01-PRODUCTION-PLAN.md](MAP-01-PRODUCTION-PLAN.md) trước chọn thẻ. Canon làng ven biển đã thay thế Cầu Tro ở vai trò mở đầu. Giữ prototype và tái sử dụng framework, không mở sản xuất Map 2 trước owner nghiệm thu Map 1. Research First, Reuse First, Extend Before Build, Data Driven, Godot 4.4.1 Web First Mobile Ready; đánh giá và pin license/compatibility trước khi nhập dependency. Mỗi phiên một lát cắt tích hợp có test và bằng chứng runtime; không hạ DoD. Nếu main chưa có plan, tìm candidate PR/nhánh Map01 mới nhất.
