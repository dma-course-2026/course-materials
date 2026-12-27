# Tuần 15 — Grain và chuẩn hóa dữ liệu ngân hàng

Một bản xuất Excel ghi một tài khoản trên mỗi dòng, kèm tên chủ tài khoản và hai nhóm cột `txn_1_*`, `txn_2_*`. Nếu phát sinh thứ ba xuất hiện, ta thêm cột hay thêm dòng? Nếu khách có hai tài khoản và đổi tên, ta cần sửa ở đâu?

Tuần này dùng một ví dụ ngân hàng giả lập để trả lời hai câu hỏi: **Một dòng đại diện cho gì? Mỗi thông tin nên lưu ở bảng nào?**

## Mục tiêu

- Phát biểu grain và xác định khóa của bảng khách hàng, tài khoản và phát sinh.
- Chuyển bảng có nhóm cột lặp qua 1NF, 2NF và 3NF; giải thích mỗi bước giải quyết vấn đề gì.
- Phác thảo mô hình logic, ghi PK/FK và quan hệ `1–N`. Dùng `JOIN` để đọc lại dữ liệu ở đúng grain.

## Lộ trình

| Bài | Nội dung |
|---|---|
| [00 — Ôn tập Tuần 14: JOIN hai bảng](./00-review-week-14.md) | Bốn câu trắc nghiệm về `ON`, các loại JOIN và cách tìm dòng không khớp với `IS NULL`. |
| [01 — Grain: Một dòng đại diện cho gì?](./01-bank-data-grain.md) | Đọc cùng dữ liệu ở ba mức: khách hàng, tài khoản và phát sinh. Phân biệt grain với khóa. |
| [02 — Chuẩn hóa từ 1NF đến 3NF](./02-bank-normalization-1nf-to-3nf.md) | Theo dấu các cột qua từng bước, từ bản xuất Excel đến mô hình ba bảng. |

**Chuẩn bị:** ôn `JOIN`, PK và FK. Có thể học phần Core ngay trên tài liệu; không cần PostgreSQL hoặc bài làm tuần trước. Khi thực hành SQL, dùng [script tạo dữ liệu ngân hàng](./sql/00-setup-bank-demo.sql) trong schema `w15_bank`.
