# Quy trình GitHub Spec Kit cho Astral Oath Saga

Chạy trong apps/games/astral-oath-saga. [Điểm vào](../SPEC-HANDOFF.md) chỉ đúng PR. Đọc [hiến chương](../.specify/memory/constitution.md) và AGENTS.md. Dùng [mẫu chính thức](../.specify/templates) từ [GitHub Spec Kit](https://github.com/github/spec-kit/tree/571736d35db0f0611f2faf90bc0703f2eb632670/templates), [MIT](../.specify/LICENSE). Đây là bản tích hợp bằng mẫu và quy trình Python riêng cho game. Không phụ thuộc Specify CLI, không giả định có lệnh slash trong ChatGPT.

## Đầu phiên

1. Kiểm tra HEAD main, trạng thái PR, diff và CI mới nhất. Đọc specs/CURRENT.md, state.json, phần cuối HANDOFF.md, spec, plan, tasks và tài liệu bắt buộc. Nếu main chưa có CURRENT, đọc đúng head PR chỉ ở SPEC-HANDOFF.md. Nếu CI đang chạy, theo dõi kết quả và làm việc độc lập. Nếu sai lệch, ưu tiên code, kết quả test và quyết định thật.
2. Chạy `python3 specs/session.py status`. Tiếp tục task doing trước. Nếu bị chặn, ghi lý do, chọn task ready độc lập cùng phạm vi. Không đụng task phiên khác đang làm. Nếu phiên trước ngắt, kiểm tra commit và diff rồi tiếp tục từ bước chưa xong.
3. Specify → Plan → Tasks. Với ý tưởng mới, nói rõ vấn đề người chơi, hai hướng và lý do chọn, tiêu chí thử và rủi ro. Ghi vào spec.md, plan.md, state.json. Dùng mẫu trong .specify/templates cho tính năng mới. Giữ kế hoạch ngắn để còn thời gian triển khai. Khi chuyển map, lưu nhật ký cũ, chuyển feature và nhập task của map mới vào state sau khi điều kiện phụ thuộc thỏa mãn.
4. Ghi kế hoạch vào state trước khi sửa mã. Ví dụ chỉ dùng khi T003 là task hiện tại.

```sh
python3 specs/session.py plan --task T003 --idea 'Giảm vẽ thừa khi mở hồ sơ' --plan 'Đo p95 ở web_smoke.py, đối chiếu coastal.gd rồi sửa điểm nóng' --accept 'p95 cải thiện lặp lại và vùng chạm giữ nguyên'
python3 specs/session.py check
```

## Triển khai và kết phiên

- Implement → Verify. Làm thay đổi nhỏ trong game, ghi test và ảnh khi cần. Push commit code, kiểm tra CI đúng SHA. Một task xong không đồng nghĩa map đã được duyệt. Tôn trọng DoD và quyền merge/deploy.
- Handoff. Ghi đúng chứng cứ hoặc kết quả thất bại, blocker và bước tiếp. Ví dụ nếu CI chưa xong, thay thông tin bên dưới bằng dữ liệu thật.

```sh
python3 specs/session.py handoff --task T003 --status doing --evidence 'Đã chạy test cục bộ, CI còn chạy' --blockers 'Chờ kết quả CI' --next-task T003 --action 'Đọc log CI đúng SHA và sửa lỗi đầu tiên'
python3 specs/session.py check
```

- Khi done thêm `--source` với đủ 40 ký tự SHA của code đã thử và chuyển task chưa hoàn thành. Khi blocked ghi cách gỡ và chọn task độc lập. Sau task cuối, chuyển sang task nghiệm thu hoặc chờ quyết định nếu còn phụ thuộc. Không tự tạo kết quả duyệt.
- Sau chỉnh tay state chạy `python3 specs/session.py sync` rồi check. CURRENT và tasks của feature đang chạy được sinh từ state. Cập nhật HANDOFF.md với SHA, test, ảnh, quyết định, việc dở. Đối chiếu lại HEAD trước khi đẩy, dùng expected_sha và không force. Commit cả trạng thái và hai bản sinh cùng lượt. Nếu không ghi được, báo chưa lưu và cung cấp nội dung bàn giao cho việc phục hồi.
- Chỉ có GitHub connector vẫn làm được. Đọc cùng tập file tại SHA vừa kiểm tra, ghi kế hoạch, sửa state và hai file Markdown đồng nhất bằng một commit, giữ nguyên lịch sử. Đọc lại file từ GitHub, ghi rõ kiểm tra nào chưa chạy. Không có checkout không phải lý do chỉ báo cáo tiến độ.
