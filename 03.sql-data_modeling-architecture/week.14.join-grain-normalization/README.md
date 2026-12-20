# Tuần 14 — JOIN, grain và chuẩn hóa dữ liệu

Tuần 13 ta đọc và cập nhật dữ liệu trên một bảng. Tuần này, cửa hàng thêm một bảng danh mục để hiển thị mô tả cùng từng sản phẩm. Hai câu hỏi xuyên suốt: **Thông tin này nên lưu ở đâu? Một dòng kết quả đại diện cho gì?**

## Mục tiêu

- Giải thích vì sao sản phẩm và danh mục nên lưu riêng; phân biệt vai trò của khóa chính (PK), khóa ngoại (FK) và điều kiện `ON`.
- Dùng `INNER JOIN`, `LEFT JOIN` và `RIGHT JOIN`; dự đoán dòng nào khớp, dòng nào được giữ lại với `NULL`.
- Nêu được grain của bảng hoặc kết quả: một dòng đại diện cho gì và vì sao cùng một danh mục có thể xuất hiện nhiều lần.

## Lộ trình chính (Core)

| Bài | Nội dung |
|---|---|
| [00 — Ôn tập Tuần 13](./00-review-week-13.md) | 5 câu trắc nghiệm có đáp án ẩn; ôn `SELECT`, `FROM`, `WHERE`, DDL và CRUD. |
| [01 — Từ một bảng đến nhiều bảng](./01-setup-week-14.md) | Vì sao lưu chung gây khó khi thêm, sửa hoặc xóa; sơ đồ hai bảng và setup dữ liệu. |
| [02 — JOIN cơ bản](./02-join-fundamentals.md) | PK/FK, `ON`, ba loại JOIN chính, ba câu điền SQL và câu hỏi chốt về grain. |
| [05 — Bài về nhà: Theo dõi các lần nhập hàng](./05-homework-stock-receipts.md) | Thêm một bảng, ôn DDL và CRUD của Tuần 13, rồi viết truy vấn JOIN trên ba bảng. |

**Bài 03 và Bài 04 đều không bắt buộc và không phải điều kiện để làm Bài 05.**

## Dữ liệu cần chuẩn bị

- **Bài 01–02:** dùng kết nối PostgreSQL/DBeaver của khóa học. Bài 01 tạo lại **5 sản phẩm** và **3 danh mục** trong hai bảng demo `public.dml_products` và `public.product_categories`. Dữ liệu sản phẩm lấy từ bài DML Tuần 13; điểm mới là `category_id` thay cột tên `category` và được khai báo FK đến PK của bảng danh mục. Không dùng `public.hw13_products`. Reset sẽ làm mất thay đổi đã lưu trong hai bảng demo.
- **Bài 05:** giữ nguyên hai bảng trên và tạo thêm `public.stock_receipts`. Nếu đã tạo bảng này, không chạy lại bước reset bảng sản phẩm khi chưa xử lý bảng nhập hàng đang tham chiếu đến nó; xem hướng dẫn làm lại trong đề.

## Phần tùy chọn và mở rộng

- [**Bài 04 — Chuẩn hóa từ 1NF đến 3NF**](./04-normalization-1nf-to-3nf.md) (Optional): theo cùng một bộ đơn hàng qua ba bước tổ chức lại dữ liệu. Đọc bảng và sơ đồ là đủ; không cần setup nếu không chạy truy vấn kiểm chứng.

- **Trong Bài 02:** `FULL OUTER JOIN` và `CROSS JOIN` dùng cùng hai bảng của Bài 01.
- [**Bài 03 — Grain và nhân dòng khi JOIN**](./03-grain-and-join-fanout.md) và [**Lab công nợ theo đơn**](./stretch-order-report.md): xem vì sao JOIN qua nhiều nhánh có thể làm sai tổng và cách kiểm tra. Hai phần này, cùng truy vấn kiểm chứng cuối Bài 04, dùng bộ dữ liệu riêng `w14_shop`. Chỉ khi muốn chạy chúng, chạy [script setup `w14_shop`](./sql/00-setup-demo.sql) một lần nếu schema chưa tồn tại. Bộ này độc lập với Bài 01 và bài về nhà.
