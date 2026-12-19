# Phân loại và lưu trữ kiến thức: Public / Private / Restricted

Mỗi lần SAVE, LEARN, REFLECT, UPDATE hoặc publish, phân loại trước khi ghi file. Mặc định không suy ra quyền chia sẻ từ việc nội dung xuất hiện trong chat, project hoặc một repo khác.

| Loại | Nơi lưu |
| --- | --- |
| Public-safe | Public MyBrain khi được phép chia sẻ: nguyên lý, chuẩn, skill, template, synthetic examples, tài liệu nguồn công khai có provenance |
| Private | Repo riêng đã xác minh visibility=private và quyền phù hợp: nhật ký, sở thích cá nhân, ưu tiên và phản hồi, ý tưởng chưa công bố do owner có quyền lưu |
| Restricted | Không copy vào GitHub cá nhân: credentials, dữ liệu khách hàng, tài liệu/schema/code nội bộ chưa được cấp phép, thông tin của bên thứ ba không có quyền |

## Gate trước khi ghi
1. Đọc target/repo/branch hiện tại, xác nhận visibility và quyền được cấp. Không chuyển sang public khi private chưa truy cập được.
2. Chỉ xuất bản nội dung đã được phép công khai; dùng ví dụ synthetic, loại bỏ định danh và provenance riêng. Không ghi tiêu đề nhạy cảm làm placeholder public.
3. Với private, chỉ lưu dữ liệu owner chỉ định và có quyền lưu. Không log hoặc chèn vào HTML/JSON public, CI artifact công khai, issue/PR public, commit messages hay link chia sẻ có token.
4. Nếu thiếu repo private/quyền, báo chưa lưu; không tự tạo bản backup công khai hoặc chuyển nội dung sang công cụ khác. Không lưu secrets bằng Git.
5. Kiểm tra diff, catalog, embedded JSON, links và generated outputs trước commit. Lưu public docs/skill như source of truth; private chỉ tham chiếu phiên bản public cần thiết, không đồng bộ ngược tự động.
6. Khi cần gỡ thông tin đã public, sửa phiên bản hiện tại và portal; Git history, fork và clone có thể vẫn tồn tại. Nếu lộ secret, thu hồi/rotate theo quy trình được phép. Không rewrite history hoặc force-push tự động; đánh giá tác động và được duyệt riêng.

Kho riêng ban đầu đã được xác minh ở thời điểm migration. Không ghi địa chỉ/kết quả riêng vào public. Mỗi lần ghi phải xác minh lại visibility và permission. General knowledge có một canonical source public; private chỉ lưu phần riêng/khác biệt kèm reference đến đường dẫn và phiên bản, tuyệt đối không mirror hoặc tự sync ngược. Không công bố nội dung cá nhân để giải thích việc phân loại.

Nguồn tham khảo: [GitHub — removing sensitive data](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository), [repository visibility](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/managing-repository-settings/setting-repository-visibility).
