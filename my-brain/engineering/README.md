# Agent Skills — từ AI viết code đến AI Engineering

**Ngày ghi nhận:** 2026-12-19 · **Phân loại:** Public-safe · **Trạng thái:** tài liệu chuẩn và gói tích hợp đề xuất; hiệu quả thực tế cần đo.

## Vì sao cần?
Một AI agent có thể viết code rất nhanh nhưng chưa chắc giữ được kiến trúc, kiểm thử đúng, hiểu quyết định cũ hoặc bàn giao được. Agent Skills là các playbook có thể tái sử dụng: mỗi skill có điều kiện kích hoạt, cách thực hiện và tiêu chí kiểm chứng. Nó không phải mô hình AI mới, không tự cấp quyền, không tự chạy nền và không bảo đảm AI luôn tuân thủ.

Nguồn: [Addy Osmani — Agent Skills](https://github.com/addyosmani/agent-skills/tree/57d90c8b288b6d87787e6451f24af6e095ef4488), MIT. Tại bản đã kiểm tra có 26 skill. Chúng ta chọn 10 skill phù hợp làm nền tảng; phần còn lại tham khảo khi cần. Bản tích hợp giữ nguyên nội dung và giấy phép upstream, có overlay riêng để tôn trọng workflow hiện tại.

## Các thành phần khác nhau
| Thành phần | Vai trò | Ví dụ |
| --- | --- | --- |
| AGENTS.md | Luật và điểm vào của repository | Đọc handoff, giới hạn phạm vi, không tự merge |
| Skill | Quy trình theo tác vụ, nạp theo nhu cầu | TDD, debug, review |
| Spec / ADR / contract | Điều phải xây và quyết định đã chốt | Acceptance criteria, invariant |
| Graphify | Bản đồ điều hướng source/phụ thuộc | Xác định impact; đối chiếu source |
| CI / tests / runtime | Bằng chứng khách quan | Test, build, clip thực |
| MyBrain | Kiến thức và hướng dẫn tái sử dụng | Chuẩn, bài học, template, tài liệu chia sẻ |

## Vòng đời kỹ thuật
DEFINE (vấn đề, spec) → PLAN (lát cắt và acceptance) → BUILD (code nhỏ, test) → VERIFY (run, evidence) → REVIEW (diff, regression, rủi ro) → SHIP (branch/PR, duyệt, release riêng).
Nếu chưa đạt, quay lại BUILD/VERIFY dựa trên lỗi quan sát. Nếu không có quyền/môi trường thì lưu candidate có căn cứ hoặc báo blocker thật, không tạo tiến độ giả.

## 10 skill upstream được chọn
| Skill | Khi dùng |
| --- | --- |
| spec-driven-development | Yêu cầu chưa rõ hoặc thay đổi lớn, chuyển ý tưởng thành spec |
| planning-and-task-breakdown | Chia công việc thành lát cắt có thể kiểm thử |
| incremental-implementation | Triển khai từng lát cắt thay vì rewrite |
| test-driven-development | Tái hiện bằng test, sửa, refactor |
| debugging-and-error-recovery | Tìm nguyên nhân từ dữ kiện, kiểm tra lại |
| code-review-and-quality | Review correctness, design, security, performance và chất lượng |
| context-engineering | Giữ context vừa đủ, dùng handoff/source |
| constraint-driven-development | Xác định chất lượng, không hạ tiêu chí để test qua |
| documentation-and-adrs | Ghi quyết định, lý do và tránh docs drift |
| git-workflow-and-versioning | Commit nhỏ, review và thao tác Git có kiểm soát |

Năm skill do DungVo xây thêm: continuous improvement, game development, game art/VFX, visual regression, data engineering. Đây là phần mở rộng nội bộ, không phải skill chính thức của Addy.

## Ví dụ cho người mới
Yêu cầu: "Làm nút lưu hoạt động khi mạng mất." Chưa nên viết code ngay. Hỏi/đọc contract: lưu vào đâu? bao giờ hiển thị thành công? restart có đọc lại được? Acceptance: bật offline, lưu một dữ liệu mẫu, đóng/mở app, xem dữ liệu đúng một lần; trạng thái lỗi được hiển thị khi storage hỏng. Chọn lát cắt, tái hiện bằng test, sửa, chạy lại và kiểm tra flow online không hỏng. PR có diff, log và cách thử. Đây là ví dụ minh họa, không phải kết quả chạy dự án thật.

## Điều không nên làm
- Cài toàn bộ plugin rồi cho phép mọi lệnh mặc định vượt qua owner gates.
- Tạo thêm hệ thống specs song song khi dự án có workspace canonical.
- Tin số commit, số dòng code, screenshot mockup hoặc lời báo "done" là chất lượng.
- Đưa dữ liệu thật, schema doanh nghiệp, bí mật hoặc ghi chú riêng tư vào repo công khai.
- Dùng Graphify hoặc skill thay cho việc kiểm tra source và runtime.

## Đo hiệu quả
So sánh nhiều nhiệm vụ tương đương có/không skill: tỷ lệ acceptance thực sự đạt, lỗi hồi quy, thời gian review/sửa, số lần phải nhắc lại, chi phí/token, khả năng giải thích. Lưu baseline, phiên bản tool, task và kết quả; chưa có benchmark chứng minh tăng tốc hoặc giảm lỗi.

Tiếp theo: [Hướng dẫn tích hợp](INTEGRATION.md) · [Mẫu phiên làm việc](SESSION-TEMPLATE.md) · [Highlights để thuyết trình](SLIDE-HIGHLIGHTS.md).
