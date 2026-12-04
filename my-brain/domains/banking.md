# Banking Data — Kiến thức nền
Trạng thái: hướng dẫn khái quát, chưa phải quy tắc của bất kỳ ngân hàng nào.

## Mô hình nghiệp vụ
- Party/customer, account, arrangement/contract, transaction, balance và ledger entry là các grain khác nhau. Một khách hàng có thể có nhiều tài khoản hoặc vai trò.
- Phân biệt ngày giao dịch, ngày hạch toán, ngày giá trị và ngày snapshot; xác nhận múi giờ, kỳ đóng sổ, quy tắc điều chỉnh.
- Số dư không phải doanh số giao dịch. Không cộng số dư qua nhiều ngày như một flow; xác định loại tiền và tỷ giá trước khi tổng hợp.

## Kiến trúc và chất lượng
- Xác định business key, lịch sử trạng thái, lineage và quyền truy cập. Chọn mô hình raw, conformed và serving theo mục tiêu sử dụng, không theo tên công nghệ.
- Đối soát số lượng, tổng tiền theo loại tiền, snapshot và các khoản điều chỉnh với báo cáo được phê duyệt. Phân tích chênh lệch thay vì ép số liệu khớp.
- Masking, phân quyền tối thiểu và audit phải được thiết kế theo chính sách tổ chức. Không sao chép schema hay dữ liệu nội bộ vào kho công khai.

## Kiểm thử đề xuất
Một khách hàng có hai tài khoản không được đếm hai lần ở grain khách hàng; giao dịch đảo/điều chỉnh không làm sai số dư; dữ liệu đến muộn được xử lý theo quy tắc đã xác nhận.
