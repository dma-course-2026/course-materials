# 03 — Grain và nhân dòng khi JOIN

**Stretch:** đọc sau [Bài 02](./02-join-fundamentals.md) nếu muốn tìm hiểu cách nhiều nhánh JOIN làm sai tổng. Không cần bài này để hoàn thành Bài 04–05.

**Mục tiêu:** xác định grain của kết quả, phát hiện JOIN làm phình số dòng và sửa trước khi tính tổng. Dùng [script tạo dữ liệu `w14_shop`](./sql/00-setup-demo.sql) để chạy và đối chiếu với các kết quả bên dưới.

## 1. Viết grain trước khi viết query

**Grain** là mức chi tiết mà một dòng đại diện. Báo cáo công nợ cần **một dòng mỗi đơn** (`order_id`). Nhưng `order_items` ở mức **một dòng hàng** (`order_id`, `line_no`), còn `payments` ở mức **một lần thanh toán** (`payment_id`). Cả hai bảng có thể chứa nhiều dòng cùng `order_id`.

| Kết quả trung gian | Khóa dự kiến của một dòng | Số lần xuất hiện tối đa của một `order_id` |
|---|---|---|
| `orders` | `order_id` | 1 |
| `order_items` | `(order_id, line_no)` | Nhiều |
| `payments` | `payment_id` | Nhiều |
| Nối trực tiếp dòng hàng với thanh toán đã khớp | `(order_id, line_no, payment_id)` | Với đơn có `m` dòng hàng và `n` lần trả: `m × n` |
| Báo cáo theo đơn | `order_id` | 1 |

## 2. Nhìn thấy JOIN nhân dòng

Đơn `101` có 2 dòng hàng trị giá **80** và **40**, cùng 2 lần thanh toán **50** và **30** (nghìn đồng). Xem các cặp dòng trước khi cộng:

```sql
SELECT i.order_id, i.line_no, p.payment_id,
       i.quantity * i.unit_price_at_sale AS line_total,
       p.amount AS payment_amount
FROM w14_shop.order_items AS i
JOIN w14_shop.payments AS p ON p.order_id = i.order_id
WHERE i.order_id = 101
ORDER BY i.line_no, p.payment_id;
```

![Đơn 101: JOIN theo order_id tạo bốn cặp dòng hàng và thanh toán; tổng hợp trước khi JOIN chỉ tạo một dòng theo đơn](./images/join-fanout.svg)

Mỗi dòng hàng ghép với **cả hai** lần thanh toán, nên có 4 dòng: mỗi dòng mang grain **một cặp dòng hàng–lần thanh toán**, không phải một dòng đơn. Cộng trực tiếp cho ra tiền hàng **240**, đã trả **160**, trong khi tổng nguồn lần lượt là **120** và **80**. Đây là các cặp dòng hợp lệ theo `ON`, không phải bốn dòng SQL giống hệt nhau. `DISTINCT` không khôi phục đúng grain; `SUM(DISTINCT ...)` còn có thể bỏ nhầm hai khoản khác nhau có cùng số tiền.

### Chẩn đoán có thứ tự

1. **Chọn một mã dễ đối chiếu.** Soi riêng đơn `101` rồi mở cả hai bảng nguồn. Tiền dòng hàng `80` chỉ có một lần ở nguồn nhưng xuất hiện cạnh cả `payment_id` 1001 và 1002 sau JOIN.
2. **Tạm bỏ `SUM` và `GROUP BY`.** Nếu chỉ nhìn kết quả tổng cuối, lỗi có thể bị che vì đầu ra vẫn đủ ba mã đơn.
3. **Đếm ở cùng một grain.** Với query đang trả chi tiết, nhiều dòng cho một đơn có thể là đúng. Chỉ yêu cầu không lặp `order_id` khi đích là một dòng mỗi đơn.

Đổi `INNER JOIN` sang `LEFT JOIN` giúp giữ đơn thiếu thanh toán nhưng **không** khắc phục nhân dòng với đơn có nhiều lần trả. Chọn loại JOIN và chọn grain là hai quyết định riêng.

## 3. Tổng hợp về grain mục tiêu rồi mới JOIN

`GROUP BY order_id` gom các dòng cùng đơn thành một nhóm; `SUM(...)` tính tổng trong nhóm. `WITH` đặt tên cho hai kết quả tạm trong phạm vi câu truy vấn. Mỗi CTE có **tối đa một dòng mỗi đơn** trước khi nối. Nếu một đơn chưa thanh toán, CTE `payment_totals` không có dòng cho đơn đó.

```sql
WITH item_totals AS (
    SELECT order_id, SUM(quantity * unit_price_at_sale) AS sales_total
    FROM w14_shop.order_items
    GROUP BY order_id
), payment_totals AS (
    SELECT order_id, SUM(amount) AS paid_total
    FROM w14_shop.payments
    GROUP BY order_id
)
SELECT o.order_id, i.sales_total, COALESCE(p.paid_total, 0) AS paid_total
FROM w14_shop.orders AS o
JOIN item_totals AS i ON i.order_id = o.order_id
LEFT JOIN payment_totals AS p ON p.order_id = o.order_id
ORDER BY o.order_id;
```

Trong case, mọi đơn mẫu đều có dòng hàng nên dùng `JOIN item_totals`. Nếu nghiệp vụ cho phép đơn không có dòng hàng mà vẫn cần hiển thị, chuyển sang `LEFT JOIN` và quyết định cách diễn giải tiền hàng thiếu. `LEFT JOIN payment_totals` giữ đơn chưa trả tiền; `COALESCE` hiển thị **0** thay cho `NULL` ở cột tiền đã trả trong case này.

### Đọc kết quả trung gian

| `order_id` | Từ `item_totals` | Từ `payment_totals` | Sau `LEFT JOIN` và `COALESCE` |
|---:|---:|---:|---|
| 101 | 120 | 80 | Tiền hàng 120, đã trả 80 |
| 102 | 70 | Không có dòng | Tiền hàng 70, đã trả 0 |
| 103 | 40 | 40 | Tiền hàng 40, đã trả 40 |

`GROUP BY` trên bảng nguồn không tự sinh dòng thanh toán giả cho đơn `102`; dòng đó được giữ nhờ `orders` và `LEFT JOIN`. Nếu lấy `payment_totals` làm bảng bắt đầu, đơn `102` chưa có trong tập trái để được giữ.

## 4. Thế nào là kết quả đúng?

Đầu ra có đúng ba mã đơn `101`, `102`, `103`, mỗi mã một lần; đơn `102` vẫn có mặt với tiền đã trả bằng `0`. Không trùng khóa chưa có nghĩa là đủ đơn hoặc đúng tiền. Kết quả phải khớp **từng đơn** với nguồn; tổng tiền hàng **230** và tổng đã trả **120** là hai mốc đối chiếu bổ sung.

**Thực hành nhanh:** chạy riêng phần `SELECT` của từng CTE. Đối chiếu `order_id`: tổng hợp tiền hàng có đủ ba đơn, tổng hợp thanh toán không có đơn `102`. Chạy truy vấn hoàn chỉnh và giải thích vì sao `102` xuất hiện trở lại. Các bước kiểm tra báo cáo bằng SQL nằm trong [lab mở rộng về công nợ](./stretch-order-report.md).
