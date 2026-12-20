# 05 — Bài về nhà: Theo dõi các lần nhập hàng

**Mục tiêu:** tạo bảng và thao tác với dữ liệu như Tuần 13; dùng `JOIN` để trả lời câu hỏi trên ba bảng như Tuần 14. Bài này dùng hai bảng demo của [Bài 01](./01-setup-week-14.md), **không dùng bài về nhà Tuần 13**.

## 1. Tình huống và sơ đồ dữ liệu

Cửa hàng biết mỗi sản phẩm còn bao nhiêu chiếc, nhưng muốn theo dõi thêm **mỗi lần nhập diễn ra ngày nào và nhập bao nhiêu chiếc**. Một sản phẩm có thể có nhiều lần nhập hoặc chưa có lần nhập nào được ghi nhận. Giữ nguyên hai bảng đã có; chỉ tạo thêm `public.stock_receipts`.

![Sơ đồ ba bảng: stock_receipts.product_id (FK) tham chiếu dml_products.product_id (PK); dml_products.category_id (FK) tham chiếu product_categories.category_id (PK).](./images/stock-receipts-relationships.svg)

| Bảng | Một dòng đại diện cho | Khóa chính |
|---|---|---|
| `public.product_categories` | Một danh mục | `category_id` |
| `public.dml_products` | Một sản phẩm | `product_id` |
| `public.stock_receipts` (mới) | Một lần nhập của một sản phẩm | `receipt_id` |

**Phạm vi:** chỉ thao tác ghi trên `public.stock_receipts`. Không sửa `stock_quantity`; tồn kho hiện tại không phải tổng của các lần nhập được ghi trong bài.

## 2. Core — Tạo bảng và nạp dữ liệu

Dùng [setup Bài 01](./01-setup-week-14.md) để có 5 sản phẩm và 3 danh mục mẫu với `category_id`. Nếu hai bảng đã đúng, chỉ kiểm tra dữ liệu, không chạy lại reset. Sau đó tự viết SQL tạo `public.stock_receipts` theo đặc tả:

| Cột | Kiểu và ràng buộc |
|---|---|
| `receipt_id` | `INTEGER`, khóa chính |
| `product_id` | `INTEGER`, bắt buộc có giá trị, khóa ngoại tham chiếu `public.dml_products(product_id)` |
| `received_on` | `DATE`, bắt buộc có giá trị |
| `quantity` | `INTEGER`, bắt buộc có giá trị và lớn hơn `0` |

Dùng `INSERT` để nạp đúng 5 dòng sau, rồi dùng `SELECT` để kiểm tra:

| `receipt_id` | `product_id` | `received_on` | `quantity` |
|---:|---:|---|---:|
| 101 | 1 | 2026-01-05 | 6 |
| 102 | 1 | 2026-01-08 | 4 |
| 103 | 3 | 2026-01-07 | 10 |
| 104 | 4 | 2026-01-08 | 8 |
| 105 | 4 | 2026-01-09 | 2 |

**Làm lại từ đầu nếu cần:** chỉ xóa bảng `public.stock_receipts` của bài này sau khi xác nhận không cần giữ dữ liệu, rồi chạy lại phần tạo và nạp. Không dùng `CASCADE`. Nếu cần reset cả bảng sản phẩm theo hướng dẫn Bài 01, dọn bảng `stock_receipts` trước vì bảng này tham chiếu đến sản phẩm.

## 3. Core — Sửa, xóa và đọc lại

1. Lần nhập mã `102` thực tế là **5 chiếc**, không phải 4. Dùng `SELECT` xem đúng dòng trước khi `UPDATE`, rồi đọc lại giá trị sau khi sửa.
2. Lần nhập mã `105` bị ghi nhầm. Dùng `SELECT` xem đúng dòng trước khi `DELETE`, rồi kiểm tra mã `105` không còn. Chỉ còn **4 lần nhập**.
3. Dùng `ORDER BY` và `LIMIT` để lấy **2 lần nhập gần nhất**. Nếu cùng ngày, mã lần nhập lớn hơn đứng trước. Kết quả theo thứ tự phải là `104`, `102`.

## 4. Core — Trả lời bằng JOIN

Làm cả ba câu sau **sau khi đã sửa và xóa** ở mục 3.

| Câu | Yêu cầu | Mốc tự kiểm tra |
|---|---|---|
| **Q1 — Xem lịch sử nhập hàng** | Hiển thị mã lần nhập, ngày nhập, tên sản phẩm, số lượng nhập và mô tả danh mục. Sắp xếp theo mã lần nhập tăng dần. **Gợi ý:** bắt đầu từ lần nhập, lấy sản phẩm qua `product_id`, rồi lấy mô tả danh mục qua `category_id`. | **4 dòng**. Áo xuất hiện hai lần với hai mã lần nhập khác nhau. |
| **Q2 — Xem tất cả sản phẩm** | Hiển thị mã và tên sản phẩm, mã lần nhập và ngày nhập nếu có. Giữ cả sản phẩm chưa có lần nhập. Sắp xếp theo mã sản phẩm, rồi mã lần nhập, đều tăng dần. | **6 dòng**: 4 lần nhập và 2 dòng có mã lần nhập `NULL`. |
| **Q3 — Tìm sản phẩm chưa có lần nhập** | Từ cách ghép ở Q2, chỉ giữ sản phẩm chưa có dòng nhập nào. Hiển thị mã và tên sản phẩm, sắp xếp theo mã sản phẩm tăng dần. | **Túi và Mũ**. Không dùng tồn kho bằng `0` để kết luận chưa từng có lần nhập được ghi nhận. |

## 5. Stretch — Một cách ghép khác

Viết lại Q2 bằng `RIGHT JOIN`, đổi vị trí hai bảng để vẫn giữ mọi sản phẩm. Giữ nguyên cột và thứ tự hiển thị; đối chiếu kết quả với Q2.

## 6. Bài nộp

Tạo thư mục `assignments/w14-sql-join/` trong repo học viên, gồm:

- **`homework.sql`:** phần tạo và nạp bảng, các câu kiểm tra trước/sau khi sửa và xóa, truy vấn hai lần nhập gần nhất, Q1–Q3. Ghi nhãn từng phần để người review chạy theo thứ tự.
- **`README.md`:** ghi cách chuẩn bị hai bảng từ Bài 01, số dòng và kết quả chính của Q1–Q3, rồi giải thích vì sao Áo xuất hiện hai lần trong Q1 mà không phải lỗi trùng dữ liệu.

Nộp bằng Pull Request theo [quy định nộp bài của khóa học](https://github.com/dma-course-2026/course-home/blob/main/policies/submission-policy.md).
