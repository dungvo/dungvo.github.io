# MyBrain — Public Knowledge Hub
Version 0.9.1 · 2026-12-19 · Public-safe knowledge layer.

MyBrain là bộ tài liệu kỹ thuật, tiêu chuẩn, skill, phương pháp làm việc và ví dụ có thể chia sẻ. Đây không phải hồ sơ cá nhân, mô hình AI được train, dịch vụ tự học hoặc kho dữ liệu của tổ chức. Bắt đầu với [AGENTS.md](AGENTS.md), [START.md](START.md) và [brain.json](brain.json).

## Public / Private
Đọc [Privacy Classification](workflows/PRIVACY-CLASSIFICATION.md) trước khi lưu hoặc xuất bản. Public chỉ chứa nội dung được phép chia sẻ, gồm kiến thức, mẫu, ví dụ synthetic, phương pháp engineering và danh mục demo đã công bố. Hồ sơ cá nhân, nhật ký, ưu tiên phát triển, phản hồi và ý tưởng chưa công bố thuộc kho riêng đã xác minh. Dữ liệu/secret nội bộ chưa có quyền không lưu cả ở repo cá nhân private.

Kho riêng của chủ sở hữu đã được xác minh trong lần di chuyển ban đầu; không công bố địa chỉ hoặc nội dung private ở đây. Mỗi lần ghi phải xác minh lại quyền và visibility; không fallback sang Public nếu thiếu quyền. Không chuyển toàn bộ website thành private. Git history và bản sao trước đây có thể vẫn tồn tại.

## Một nguồn chính — không nhân bản
Public là nguồn chính cho kiến thức kỹ thuật, framework, skill, template và ví dụ chia sẻ. Repo dự án giữ code, spec, test và handoff. Repo riêng giữ phần khác biệt cá nhân, nguồn/phạm vi rule, nhật ký, ý tưởng và nội dung chưa công bố; chỉ tham chiếu public bằng đường dẫn và commit khi cần tái lập. Không mirror public vào private hoặc sync private ra public. Portal là projection từ canonical files public, cập nhật cùng commit.

## Knowledge Portal
Đọc tại https://dungvo.github.io/my-brain/. Markdown/JSON canonical là nguồn chính; portal có embedded snapshot public. Cập nhật catalog và snapshot cùng commit tài liệu, kiểm tra cả nội dung được ẩn bằng UI; UI ẩn không đồng nghĩa private.

## Tài liệu
- [Tiêu chuẩn AI–engineering](core/WORKING-AGREEMENT.md), [handoff](workflows/SESSION-HANDOFF.md), [feedback](learning/FEEDBACK-RULES.md).
- [Phương pháp tư duy](core/cognitive-model.md), [decision playbook](core/decision-playbook.md), [mẫu phát triển năng lực](core/growth-map.md), [ví dụ synthetic](core/review-examples.json).
- [Mẫu audit rule](learning/RULE-AUDIT.md) và [working-style evaluation](evaluations/WORKING-STYLE.md). Chưa có benchmark.
- [Public project portfolio](projects/README.md), [bài học sản phẩm](projects/product-lessons.md), domain modules và skills.

## Public Library
[My Library](https://dungvo.github.io/my-brain/library/) chỉ dành cho nội dung được cấp phép công khai. Lệnh SAVE không mặc định là publish; nếu thiếu đối đích private hoặc quyền, báo chưa lưu. Nội dung yêu thích không tự trở thành rule, niềm tin hay nội dung release.

## AI Engineering / Agent Skills
Bắt đầu tại [Giới thiệu Agent Skills](engineering/README.md), đọc [hướng dẫn triển khai](engineering/INTEGRATION.md), dùng [mẫu phiên có bằng chứng](engineering/SESSION-TEMPLATE.md) và [outline 10 slide để chia sẻ](engineering/SLIDE-HIGHLIGHTS.md). Gói được pin tại root `.agents/`, có script đồng bộ theo profile cho repo mới. Bộ kiến thức công khai không chứa ngữ cảnh riêng tư hoặc dữ liệu doanh nghiệp. Chưa có benchmark về hiệu quả.
