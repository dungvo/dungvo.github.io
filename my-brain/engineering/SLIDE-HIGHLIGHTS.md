# Slide highlights — Agent Skills cho AI Engineering

**Đối tượng:** developer, tech lead, data engineer và người mới làm quen AI coding. Thời lượng đề xuất 10–15 phút. Đây là outline tái sử dụng, chưa phải deck trình chiếu.

| Slide | Thông điệp chính | Visual / demo gợi ý | Speaker note |
| --- | --- | --- | --- |
| 1. Từ AI coding đến AI engineering | Code nhanh chưa đủ; cần quy trình và bằng chứng | Một dòng code vs flow production | Đặt câu hỏi: ai chịu trách nhiệm khi AI code sai? |
| 2. Ba vấn đề thường gặp | Context mất giữa phiên, thiếu test, nợ kiến thức | 3 ô: context, correctness, maintainability | Không khẳng định tỷ lệ hay benchmark chưa đo. |
| 3. Agent Skill là gì? | Playbook theo loại công việc, có trigger và cách làm | SKILL.md → hướng dẫn → hành động → bằng chứng | Không phải model mới, không tự cấp quyền. |
| 4. Quy trình 6 bước | Define → Plan → Build → Verify → Review → Ship | Sơ đồ có vòng lặp Verify thất bại quay về Build | Ship vẫn cần owner/CI theo dự án. |
| 5. Chọn skill đúng lúc | Spec, planning, incremental, TDD, debug, review… | Mapping theo giai đoạn | Chỉ nạp skill cần thiết. Nguồn: Addy Osmani; 26 skill tại SHA đã pin. |
| 6. AGENTS vs Skill vs Graphify | Luật, phương pháp và bản đồ code khác nhau | 3 lớp + CI evidence | Không thay source/contract bằng graph hay skill. |
| 7. Demo trước/sau | Yêu cầu offline save: test → fail → fix → pass → review | So sánh prompt mơ hồ và acceptance/test log minh họa | Dữ liệu minh họa, không tuyên bố demo đã chạy. |
| 8. Quality gate | Không "done" khi chưa có evidence | Checklist: diff, test, regression, runtime, PR | Thiếu runtime thì candidate, không verified. |
| 9. Tái sử dụng ở mọi project | Pack pin SHA, overlay, profile, MyBrain | Sơ đồ Brain → app / game / data | Biết cách chạy dry-run và xem diff. |
| 10. Bắt đầu ngay | Chọn một task nhỏ, thử workflow, đo | 3 bước: install review, run task, compare | Đo pass acceptance, review time và regression; không hứa % cải thiện. |

## 5 takeaway
- Skill là hướng dẫn thao tác, không là bằng chứng thực thi.
- AGENTS.md và project contract vẫn có quyền ưu tiên.
- Xây từng lát cắt có thể kiểm thử, sửa và thử lại.
- Phân biệt candidate, verified, accepted, merged và deployed.
- Kiến thức tái sử dụng phải có nguồn, phiên bản, điều kiện và giới hạn.

**Nguồn:** [Agent Skills — Addy Osmani (MIT)](https://github.com/addyosmani/agent-skills/tree/57d90c8b288b6d87787e6451f24af6e095ef4488). [Tài liệu giải thích](README.md) và [hướng dẫn demo tích hợp](INTEGRATION.md). Kiến trúc overlay/mẫu đo là đề xuất DungVo, không phải claim của upstream.
