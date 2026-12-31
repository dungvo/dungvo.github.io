# Tích hợp và sử dụng Agent Skills

## Bố cục và source of truth
- `.agents/skills/<skill>/SKILL.md` ở root repo là bộ project-local, có thể đọc bằng Codex hoặc agent hỗ trợ discovery; các thư mục reference đi cùng skill.
- `.agents/agent-skills.lock.json` pin nguồn upstream, danh sách file và SHA Git blob (bao gồm nguyên văn MIT LICENSE tại `.agents/third-party/agent-skills/LICENSE`). Canonical pack nằm ở root của [dungvo.github.io](https://github.com/dungvo/dungvo.github.io). MyBrain lưu kiến thức, tài liệu onboarding và công cụ đồng bộ: không sao chép toàn bộ skill lần nữa.
- Các skill `dungvo-*` là overlay tự viết. Cập nhật qua PR, giữ skill gốc không đổi, đọc diff upstream khi nâng phiên bản; tránh tải mã/hook mới tự động.
- Root AGENTS.md của từng repo trỏ vào overlay. Với agent không tự nhận skill, yêu cầu đọc file cụ thể. Tên skill có thể gọi trực tiếp (ví dụ `@test-driven-development` trong môi trường Codex hỗ trợ). Tùy môi trường mà syntax/auto-discovery khác nhau, không giả định slash commands đã cài.

## Ưu tiên khi có xung đột
Quyền và quyết định owner → AGENTS/constitution/approved contract + DoD của project → project-specific workflow/skill → dungvo overlay → upstream skill. Skill không tạo quyền merge/deploy, sửa policy, cài dependency, hoặc bypass an toàn. Với Selflo/SpendTrack, dùng workspace trong Docs thay vì tạo specs/ thứ hai. Với game, local DoD và GS-01–07 giữ nguyên. Graphify chỉ là điều hướng; kiểm tra source.

## Profile
| Profile | Skill |
| --- | --- |
| core | 10 upstream + dungvo-continuous-improvement |
| web/game | core + game-development + game-art-vfx + visual-regression |
| data | core + data-engineering |
| all | toàn bộ (public root chứa cả 15) |

Selflo App và SpendTrack dùng core; repo website dùng all (AI Studio, Selflo Content, game và kiến thức Data Engineering). Các mô-đun dùng skill đúng nhu cầu, không nạp hết context mỗi tác vụ. Selflo 365 là nhánh của repo Selflo, cần đồng bộ commit tích hợp khi maintainer chấp nhận; nhánh game đang hoạt động cũng cần rebase/merge an toàn. Không tự merge.

## Bắt đầu project mới (Mac/Linux/Windows với Python 3 và Git)
1. Checkout bản canonical đã review, pin commit. Tạo hoặc clone repo mới, tạo branch riêng; kiểm tra file đang sửa. Không chạy installer từ nguồn lạ.
2. Từ root canonical repo, xem trước (script chỉ đọc nguồn cục bộ):
```bash
python3 my-brain/engineering/sync-agent-skills.py --target /path/to/new-project --profile core
```
3. Khi danh sách đúng, thêm `--apply` để copy vào target. Script xác thực từng Git blob SHA upstream/overlay từ lock; không ghi đè file khác nội dung và không sửa AGENTS.md. Chọn `game` hoặc `data` theo nhu cầu. Xem `git diff` + `git status`, đọc giấy phép, commit trên branch. Nếu cần cập nhật file đã khác, review diff và thực hiện thủ công, không force.
4. Thêm vào AGENTS.md: "Đọc .agents/skills/dungvo-continuous-improvement/SKILL.md cho các task triển khai. Chọn các skill cần thiết. Project instructions, owner gates và DoD ưu tiên hơn upstream. Không báo test đã chạy nếu chưa chạy."
5. Tạo spec/DoD/handoff theo quy ước của dự án, chạy một task nhỏ và đánh giá evidence.

Để kiểm tra pack trong checkout:
```bash
python3 my-brain/engineering/sync-agent-skills.py --verify-source
```
Chạy bộ kiểm thử installer (Git + Python, dùng repo tạm và fixture; không cần mạng):

```bash
python3 my-brain/engineering/test-sync-agent-skills.py
```

Lưu ý: kiểm tra file/hash và installer không phải kiểm thử hiệu quả của agent. Không có CI bắt buộc mới được bật trong lần tích hợp này.

## Dùng toàn bộ upstream nếu cần
Nguồn chính thức hướng dẫn `npx skills add addyosmani/agent-skills --list`, hoặc plugin native Codex theo README upstream. Đây là lựa chọn bên ngoài gói đã pin, cần kiểm tra compatibility, các lệnh và license trước khi chạy. Không dùng song song nếu gây trùng tên skill. Bộ repo-local đã chứa file cần thiết; không bắt buộc cài plugin global. Xem [README upstream](https://github.com/addyosmani/agent-skills/blob/57d90c8b288b6d87787e6451f24af6e095ef4488/README.md) và [tài liệu Codex upstream](https://github.com/addyosmani/agent-skills/blob/57d90c8b288b6d87787e6451f24af6e095ef4488/docs/codex-setup.md).

## Cách gọi trong session
> Đọc AGENTS.md và handoff hiện tại; dùng dungvo-continuous-improvement, planning-and-task-breakdown, incremental-implementation, test-driven-development và code-review-and-quality cho đúng scope. Chọn một lát cắt có acceptance rõ; implement, chạy kiểm thử, review diff, sửa rồi chạy lại nếu chưa đạt; lưu branch/PR, bằng chứng và đúng một bước tiếp theo. Không merge, deploy hoặc hạ DoD. Nếu môi trường thiếu, phân biệt candidate code và kết quả đã verify.

## Cách quản lý theo thời gian
Mỗi đề xuất nâng phiên bản: ghi upstream SHA, so sánh file + phụ thuộc, kiểm tra license, thử trên nhánh riêng, chạy check file, thử quy trình thật, review rồi mới đồng bộ. Không commit thông tin riêng tư vào canonical public repo. Chỉ dẫn lịch tự động trỏ vào commit/branch thực sự có skill; chưa có skill trên branch đang chạy thì chưa được coi là rollout hoàn tất.
