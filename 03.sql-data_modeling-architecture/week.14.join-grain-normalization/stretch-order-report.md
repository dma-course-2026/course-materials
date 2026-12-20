# Lab mở rộng — Sửa báo cáo công nợ theo đơn

**Mục tiêu:** luyện JOIN, kiểm tra grain và sửa một báo cáo sai số tiền. Trước khi chạy, làm theo [script tạo dữ liệu `w14_shop`](./sql/00-setup-demo.sql). Lab chỉ đọc các bảng mẫu trong `w14_shop`, không dùng dữ liệu bài làm Tuần 13.

## Luyện JOIN, grain và chuẩn hóa

1. **Đọc khóa và grain.** Chạy hai truy vấn sau. Với đơn `101`, đếm số dòng ở mỗi bảng và giải thích vì sao `order_id` không đủ để định danh một dòng hàng.

   ```sql
   SELECT order_id, customer_id FROM w14_shop.orders ORDER BY order_id;
   SELECT order_id, line_no, product_id FROM w14_shop.order_items ORDER BY order_id, line_no;
   ```

2. **Viết một JOIN mới.** Nối `order_items` với `products`, lấy `order_id`, `line_no`, `product_name`, `quantity`. Viết grain trước khi viết câu truy vấn.
3. **Đối chiếu mô hình chuẩn hóa.** Với đơn `101`, vẽ bảng trước và sau khi tách theo [bài 04](./04-normalization-1nf-to-3nf.md), ghi grain và đánh dấu PK/FK. Dựa vào kết quả SQL ở bài đó, giải thích vì sao tên khách và ngày đặt lặp trong kết quả nhưng không được lưu lặp trong `order_items`.

<details>
<summary>Mốc đối chiếu</summary>

1. Đơn `101` có một dòng ở `orders` và hai dòng ở `order_items`. Khóa của `order_items` là cặp `(order_id, line_no)`.
2. JOIN dòng hàng với sản phẩm cho 4 dòng, mỗi dòng ứng với một cặp `(order_id, line_no)`.
3. Tên khách đến từ `customers`, ngày đặt đến từ `orders`. Cả hai có thể lặp trên các dòng hàng của cùng một đơn trong kết quả JOIN.

</details>

**Stretch:** (1) Tìm khách không có đơn **từ ngày 07/01/2026 trở đi**. Gợi ý: bắt đầu từ `w14_shop.customers`, ghép `LEFT JOIN` sang `w14_shop.orders` theo mã khách và giới hạn ngày ngay trong `ON`, rồi lọc những dòng không có mã đơn. Tự kiểm tra: Bình và Chi. (2) Nếu cần giữ nguyên tên khách tại thời điểm phát hành hóa đơn, giải thích vì sao `invoice_customer_name` có quy tắc khác `customers.customer_name`.

## 1. Yêu cầu nghiệp vụ

Báo cáo phải có **một dòng mỗi đơn**, gồm `order_id`, `sales_total` (tiền hàng), `paid_total` (tiền đã trả) và `outstanding_amount` (tiền còn phải thu). Đơn chưa trả vẫn xuất hiện với `paid_total = 0`. Tiền còn phải thu bằng tiền hàng trừ tiền đã trả; case không có hoàn tiền hoặc trả thừa.

## 2. Đọc và tìm lỗi

Query sau **cố ý sai**. Chạy để quan sát, không dùng làm số liệu báo cáo:

```sql
SELECT o.order_id,
       SUM(i.quantity * i.unit_price_at_sale) AS sales_total,
       COALESCE(SUM(p.amount), 0) AS paid_total
FROM w14_shop.orders AS o
JOIN w14_shop.order_items AS i ON i.order_id = o.order_id
LEFT JOIN w14_shop.payments AS p ON p.order_id = o.order_id
GROUP BY o.order_id
ORDER BY o.order_id;
```

1. So sánh kết quả đơn `101` với dữ liệu nguồn. Ghi rõ số sai và số đúng ở cả hai cột.
2. Bỏ phần tổng hợp, xem `order_id`, `line_no`, `payment_id` của đơn `101` ngay sau JOIN. Viết grain tại bước đó.
3. Giải thích vì sao `GROUP BY o.order_id` vẫn trả đúng **số dòng báo cáo** nhưng không cứu được **tổng tiền**.

**Mốc kiểm tra:** Query sai có 3 dòng báo cáo, nhưng đơn `101` ra `240` và `160`. Nếu bạn ra số khác, hãy kiểm tra có đang dùng đúng dữ liệu mẫu `w14_shop` và có bỏ sót dòng nào trong bước đọc chi tiết không.

## 3. Sửa query

- Tính tiền hàng từ `order_items` ở grain đơn và tiền đã trả từ `payments` ở grain đơn **riêng biệt**. Có thể dùng hai CTE như [bài 03](./03-grain-and-join-fanout.md).
- Nối các kết quả với `orders`; giữ đơn chưa thanh toán. Thêm `outstanding_amount` từ hai tổng đã sửa, không tính trên các dòng ghép chi tiết.
- Sắp theo `order_id`. Không dùng `DISTINCT` để che lỗi nhân dòng.

### Chạy theo từng chặng, đừng lắp toàn bộ ngay

| Chặng | Bạn cần chạy hoặc viết gì? | Dừng lại kiểm tra |
|---|---|---|
| A. Tiền hàng | Nhóm `order_items` theo `order_id`, cộng `quantity * unit_price_at_sale`. | Có 3 dòng; riêng `101` là 120. |
| B. Tiền đã trả | Nhóm `payments` theo `order_id`, cộng `amount`. | Chỉ có 2 dòng; không có `102`. |
| C. Lắp báo cáo | Dùng `orders` làm bảng bắt đầu và nối hai kết quả đã gom. | Có đủ `101`–`103`; riêng `102` có giá trị thanh toán thiếu trước khi xử lý bằng `COALESCE`. |
| D. Tính còn phải thu | Tính từ hai cột tổng, thay giá trị đã trả thiếu bằng 0. | `101` còn 40; `102` còn 70; `103` còn 0. |

Nếu ở chặng C mất đơn `102`, xem lại loại JOIN ở phía thanh toán. Nếu còn ba đơn nhưng `101` ra sai, quay lại kiểm tra xem hai CTE có đang trả **một dòng mỗi đơn** hay đã nối chi tiết trước khi gom.

## 4. Đối chiếu trước khi kết luận

![Từ báo cáo công nợ, kiểm tra độc lập ba lỗi: trùng mã đơn, thiếu đơn và sai số tiền](./images/report-validation.svg)

| `order_id` | `sales_total` | `paid_total` | `outstanding_amount` |
|---:|---:|---:|---:|
| 101 | 120.00 | 80.00 | 40.00 |
| 102 | 70.00 | 0.00 | 70.00 |
| 103 | 40.00 | 40.00 | 0.00 |

1. **Đúng grain:** đưa query đã sửa vào CTE `report` (bỏ dấu `;` ở cuối query bên trong), rồi chạy `SELECT order_id, COUNT(*) FROM report GROUP BY order_id HAVING COUNT(*) > 1;`. Kết quả phải rỗng.
2. **Đủ và đúng mã đơn:** bảng trên phải có đúng ba mã đơn. Dùng lại CTE `report` trong cùng câu lệnh với `SELECT order_id FROM w14_shop.orders EXCEPT SELECT order_id FROM report` để tìm đơn thiếu. Đảo hai phía của `EXCEPT` để tìm mã thừa. Cả hai kết quả phải rỗng.
3. **Đúng số tiền:** tính `SUM(quantity * unit_price_at_sale)` từ `order_items` và `SUM(amount)` từ `payments` bằng hai truy vấn độc lập. Đối chiếu với tổng báo cáo: **230**, **120**, chênh **110**. Tổng khớp là một kiểm tra bổ sung, không thay thế đối chiếu từng đơn.

## 5. Giải thích kết quả cho người kiểm tra

Kết thúc lab, dùng ba câu để mô tả: (1) báo cáo có grain gì; (2) vì sao query đầu tính sai dù không lặp mã đơn ở đầu ra; (3) bạn đã kiểm tra đủ đơn và đúng tiền bằng cách nào. Thử đổi vai: một người trình bày, một người chọn đơn `101` hoặc `102` rồi đối chiếu lại từ bảng nguồn.

**Stretch:** Chỉ cộng các khoản thanh toán đến hết ngày `2026-01-05`, vẫn giữ đủ ba đơn. Đặt điều kiện ngày trong phần tổng hợp thanh toán. Tự kiểm tra `paid_total` của `101`, `102`, `103` lần lượt là **50**, **0**, **0**; tiền hàng không thay đổi.
