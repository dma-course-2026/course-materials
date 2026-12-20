# 04 — Chuẩn hóa dữ liệu từ 1NF đến 3NF

**Optional — Bài đọc tùy chọn.** Không cần hoàn thành bài này để làm Bài 05.

**Mục tiêu:** phát hiện nhóm lặp, phụ thuộc vào một phần khóa và phụ thuộc bắc cầu trong một ví dụ; giải thích cách tách bảng và khóa để nối lại. Chuẩn hóa ở đây áp dụng cho các **bảng lưu giao dịch**, không cấm một query báo cáo hiển thị thông tin từ nhiều bảng.

## Vì sao phải chuẩn hóa dữ liệu?

Nhớ lại [ví dụ bảng sản phẩm phẳng ở Bài 01](./01-setup-week-14.md). Cửa hàng mở rộng danh mục *Thời trang* và đổi mô tả từ **“Quần áo”** thành **“Quần áo và phụ kiện”**. Nhân viên cập nhật dòng Áo nhưng sót dòng Mũ. Website giờ hiển thị hai mô tả khác nhau cho cùng một danh mục. **Vậy mô tả nào mới đúng?**

Thiết kế này còn làm khó hai việc: **thêm** danh mục khi chưa có sản phẩm, và **xóa** sản phẩm cuối cùng mà vẫn giữ được thông tin danh mục. Vấn đề không phải là chữ *Thời trang* xuất hiện trên nhiều dòng sản phẩm. Tên danh mục có thể lặp để chỉ từng sản phẩm thuộc nhóm nào. Vấn đề là **mô tả của cùng một danh mục được lưu ở nhiều dòng**, nên các bản sao có thể lệch nhau.

**Chuẩn hóa** giúp tổ chức dữ liệu để mỗi thông tin được lưu ở nơi phù hợp. Trong ví dụ trên, mỗi dòng sản phẩm cho biết nó thuộc danh mục nào; mô tả lưu ở bảng danh mục và chỉ cần sửa một lần. Khi xem một bảng mới, hãy hỏi: **Thông tin này mô tả đối tượng nào, và nên được lưu ở dòng nào của bảng nào?**

## 1. Dữ liệu nào cần tổ chức?

Cửa hàng cần lưu **mã và ngày đặt đơn**, **mã và tên khách hiện tại**, cùng **mã sản phẩm, số lượng và đơn giá lúc bán** của từng món. Trong ví dụ, sản phẩm `1` là Sổ và `3` là Bút; đơn giá tính theo nghìn đồng. `customer_name` là tên hiện tại, không phải tên in trên hóa đơn lúc bán.

Nguồn ban đầu ghi **một đơn trên một dòng**. Mỗi món chiếm một nhóm ba cột: mã sản phẩm, số lượng và giá lúc bán.

| `order_id` | `order_date` | `customer_id` | `customer_name` | `product_1` | `quantity_1` | `price_1` | `product_2` | `quantity_2` | `price_2` |
|---:|---|---:|---|---:|---:|---:|---:|---:|---:|
| 101 | 2026-01-05 | 1 | An | 1 | 2 | 40 | 3 | 2 | 20 |
| 103 | 2026-01-07 | 1 | An | 1 | 1 | 40 | — | — | — |

**Chuẩn hóa là tổ chức lại dữ liệu đang có, không phải bổ sung dữ liệu nghiệp vụ ở mỗi bước.** Ta vẫn theo dõi cùng hai đơn và ba dòng hàng, cùng số lượng và giá. Thay đổi là **mỗi dòng đại diện cho gì**, thông tin nằm ở bảng nào và dùng khóa gì để tìm lại. Chẳng hạn, `line_no` ghi lại vị trí món vốn đã có trong các nhóm cột, không phải một món mới.

## 2. 1NF — Bỏ nhóm cột lặp

Trong bảng trên, nếu đơn `101` có món thứ ba, ta phải thêm cả nhóm cột `product_3`, `quantity_3`, `price_3`. Với **1NF (dạng chuẩn thứ nhất)**, ta bỏ kiểu tổ chức theo nhóm cột lặp và giữ một giá trị ở mỗi ô. Trong case này, ta chuyển các món đã có thành **mỗi món một dòng** trong bảng trung gian `sales_lines`.

![1NF: hai nhóm cột chứa Sổ và Bút của đơn 101 trở thành hai dòng; mã sản phẩm, số lượng và giá lúc bán không đổi.](./images/normalization-1nf-step.svg)

| `order_id` | `line_no` | `order_date` | `customer_id` | `customer_name` | `product_id` | `quantity` | `unit_price_at_sale` |
|---:|---:|---|---:|---|---:|---:|---:|
| 101 | 1 | 2026-01-05 | 1 | An | 1 | 2 | 40 |
| 101 | 2 | 2026-01-05 | 1 | An | 3 | 2 | 20 |
| 103 | 1 | 2026-01-07 | 1 | An | 1 | 1 | 40 |

Khóa chính là cặp `(order_id, line_no)`, vì `line_no` có thể lặp giữa các đơn. Không giả định một sản phẩm chỉ xuất hiện một lần trong một đơn.

**Lợi ích:** lần sau có món thứ ba thì chỉ cần thêm một dòng, không đổi cấu trúc bảng. **Vấn đề còn lại:** ngày đặt và thông tin khách của đơn `101` vẫn lặp trên hai dòng.

## 3. 2NF — Tách thông tin của cả đơn khỏi từng món

Với **2NF (dạng chuẩn thứ hai)**, bảng đã ở 1NF, và thuộc tính ngoài khóa không được phụ thuộc vào chỉ một phần của khóa ghép. Trong `sales_lines`, `order_date` và `customer_id` chỉ cần `order_id` để xác định; đổi `line_no` trong cùng một đơn không đổi ngày hay khách. Ta viết `order_id → order_date` để nói rằng cùng mã đơn thì phải có cùng ngày đặt.

![2NF: ngày đặt và khách của đơn 101 được đưa vào một dòng orders, còn hai dòng hàng với số lượng và giá ban đầu nằm trong order_items.](./images/normalization-2nf-step.svg)

Tách các thông tin đã có thành:

- `orders(order_id, order_date, customer_id, customer_name)` — một dòng mỗi đơn, PK `order_id`.
- `order_items(order_id, line_no, product_id, quantity, unit_price_at_sale)` — một dòng mỗi dòng hàng, PK `(order_id, line_no)`, FK `order_id` tham chiếu `orders`.

Để phân biệt hai loại cột, thử giữ cố định `order_id = 101` rồi đổi `line_no`:

| Cột | `line_no = 1` | `line_no = 2` | Thuộc về |
|---|---|---|---|
| `order_date` | 2026-01-05 | 2026-01-05 | Đầu đơn: ngày phải giống nhau trong một đơn theo nghiệp vụ. |
| `product_id` | 1 | 3 | Dòng hàng: đổi dòng có thể đổi sản phẩm. |
| `unit_price_at_sale` | 40 | 20 | Dòng hàng: giá ghi nhận cho dòng đó. |

Giá tại lúc bán **đã có từ đầu** và vẫn thuộc dòng hàng; không lấy giá hiện tại để tính lại tiền trên đơn cũ. Xác định phụ thuộc dựa vào quy tắc nghiệp vụ, không phải vì hai giá trị tình cờ giống nhau trong mẫu.

**Lợi ích:** sửa ngày đặt của đơn `101` chỉ cần sửa một dòng trong `orders`. **Vấn đề còn lại:** tên An vẫn xuất hiện ở cả đơn `101` lẫn đơn `103`.

## 4. 3NF — Tách thông tin khách khỏi đơn hàng

Với **3NF (dạng chuẩn thứ ba)**, ta xử lý trường hợp thuộc tính như `customer_name` phụ thuộc vào khóa của đơn **qua một cột không phải khóa**. Trong `orders`, `order_id` xác định `customer_id`, và `customer_id` xác định `customer_name`. Đó là **phụ thuộc bắc cầu**: `order_id → customer_id → customer_name`.

![3NF: tên An được chuyển từ hai đơn sang một dòng của khách 1 trong customers. Hai đơn vẫn giữ customer_id bằng 1.](./images/normalization-3nf-step.svg)

Chuyển tên đã có sang `customers(customer_id, customer_name)` và chỉ giữ `customer_id` làm FK trong `orders`. Bảng `order_items` không đổi.

**Lợi ích:** nếu An đổi tên, sửa một dòng trong `customers`, không phải tìm và sửa từng đơn. Hai đơn vẫn thuộc khách `1`; ta chỉ thay đổi **nơi lưu tên khách**.

## 5. Tổng kết — Cùng dữ liệu, cách tổ chức khác

![Từ bảng phẳng đến 1NF, 2NF rồi 3NF: chuyển các món xuống dòng, chuyển ngày đặt vào orders và chuyển tên khách vào customers.](./images/normalization-1nf-to-3nf.svg)

**Tự kiểm tra:** sau cả ba bước, đơn `101` vẫn có **2 Sổ giá 40** và **2 Bút giá 20**, đặt ngày **05/01/2026** bởi **An**. Nếu cần xem lại cùng một chỗ, ta nối các bảng qua khóa. Việc tên khách hoặc ngày đặt lặp trong **kết quả báo cáo** là bình thường; chúng không cần được sao chép vào từng dòng hàng khi lưu.

## 6. Mở rộng — Kiểm chứng bằng SQL (tùy chọn)

Phần 1–5 chỉ cần đọc bảng và sơ đồ, không cần setup thêm. Phần này minh họa cách đọc lại dữ liệu từ nhiều bảng.

### Sau khi tách, JOIN lại bằng gì?

| Muốn đưa thông tin nào vào báo cáo dòng hàng? | Nối bằng | Vì sao không nhân dòng hàng? |
|---|---|---|
| Ngày đặt | `order_items.order_id = orders.order_id` | `orders.order_id` là PK. |
| Tên khách hiện tại | `orders.customer_id = customers.customer_id` | `customers.customer_id` là PK. |
| Tên sản phẩm hiện tại | `order_items.product_id = products.product_id` | `products.product_id` là PK. |

Trong mô hình cửa hàng này, các FK tương ứng đều bắt buộc có giá trị. Mỗi dòng hàng khớp đúng một dòng ở mỗi bảng trong bảng trên. Nhưng nối thêm `payments` theo đơn có thể nhân dòng vì `payments.order_id` **không** duy nhất. Tách bảng đúng và JOIN đúng grain là hai việc khác nhau.

### Ví dụ: đọc lại hai dòng hàng của đơn `101`

Dùng `order_items` làm điểm xuất phát và nối đến thông tin đầu đơn, khách và sản phẩm. Dự đoán số dòng rồi chạy query trên [bộ dữ liệu `w14_shop`](./sql/00-setup-demo.sql) để đối chiếu:

```sql
SELECT o.order_id, i.line_no, o.order_date,
       c.customer_name, p.product_name, i.quantity, i.unit_price_at_sale
FROM w14_shop.orders AS o
JOIN w14_shop.order_items AS i ON i.order_id = o.order_id
JOIN w14_shop.customers AS c ON c.customer_id = o.customer_id
JOIN w14_shop.products AS p ON p.product_id = i.product_id
WHERE o.order_id = 101
ORDER BY i.line_no;
```

**Kết quả:** 2 dòng, định danh bằng `(order_id, line_no)`: dòng `1` là 2 Sổ, dòng `2` là 2 Bút. Tên khách An và ngày `2026-01-05` lặp trong **kết quả truy vấn** là đúng ở grain dòng hàng; chúng không bị sao chép vào bảng `order_items`.

Bài vẽ mô hình nằm trong [lab mở rộng](./stretch-order-report.md#luyện-join-grain-và-chuẩn-hóa).
