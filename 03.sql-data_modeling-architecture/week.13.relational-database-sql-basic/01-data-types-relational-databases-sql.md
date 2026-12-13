# 01 — Từ các loại dữ liệu đến cơ sở dữ liệu quan hệ và SQL

## Mục tiêu

- Phân biệt dữ liệu có cấu trúc, bán cấu trúc và phi cấu trúc qua ví dụ.
- Giải thích vì sao dữ liệu dạng bảng thường được quản lý trong hệ quản trị cơ sở dữ liệu quan hệ.
- Mô tả vai trò của SQL trong việc khai thác dữ liệu.

## 1. Dữ liệu trong thực tế có những dạng nào?

> **Thử nghĩ trước khi đọc tiếp:** một cửa hàng online có bảng đơn hàng, JSON từ website, ảnh sản phẩm và ghi âm chăm sóc khách hàng. Tất cả đều là dữ liệu, nhưng có thể xử lý theo cùng một cách không? Bạn sẽ chia chúng thành những nhóm nào?

<details>
<summary>Mở phần giải thích — phân loại dữ liệu, ví dụ và công cụ khai thác</summary>

Các nguồn này khác nhau về cách tổ chức nội dung. Cùng quan sát ba nhóm dưới đây và đối chiếu với cách phân loại của bạn.

![Ba loại dữ liệu: có cấu trúc, bán cấu trúc và phi cấu trúc](./images/data-structure-types.svg)

### Dữ liệu có cấu trúc — Structured data

Có quy tắc tổ chức rõ ràng; dạng quen thuộc là **bảng gồm các dòng và cột**, mỗi cột mang một ý nghĩa xác định.

| customer_id | customer_name | city       |
| ----------: | ------------- | ---------- |
|           1 | An            | Hà Nội   |
|           2 | Bình         | Đà Nẵng |
|           3 | Chi           | Hà Nội   |

- Mỗi dòng biểu diễn một khách hàng.
- Các cột lần lượt lưu mã, tên và thành phố.
- Có thể tìm khách hàng theo thành phố hoặc đếm số khách hàng.

### Dữ liệu bán cấu trúc — Semi-structured data

Có **khóa, thẻ hoặc cách tổ chức để nhận biết các phần dữ liệu**, nhưng không nhất thiết theo một bảng phẳng với các cột giống hệt nhau.

Ví dụ JSON từ website:

```json
[
  {"customer_id": 1, "customer_name": "An", "city": "Hà Nội"},
  {"customer_id": 2, "customer_name": "Bình", "phones": ["0900000000", "0910000000"]}
]
```

- Nhận biết được các trường như `customer_id`, `customer_name`.
- Một bản ghi có thể thiếu trường hoặc có danh sách lồng bên trong.
- Ví dụ khác: XML, một số loại log ứng dụng có định dạng.

### Dữ liệu phi cấu trúc — Unstructured data

Nội dung **không được tổ chức sẵn thành các trường dạng bảng** để truy vấn trực tiếp như danh sách khách hàng.

Ví dụ: ảnh sản phẩm, ghi âm cuộc gọi, video, đoạn phản hồi tự do của khách hàng.

Muốn đếm số khách phàn nàn về giao hàng trong các đoạn ghi âm, thường cần bước xử lý như chuyển giọng nói thành văn bản và nhận diện nội dung trước khi tổng hợp.

> **Phi cấu trúc không có nghĩa là hoàn toàn không có cấu trúc.** File ảnh vẫn có định dạng, metadata; điều đang xét là cách tổ chức nội dung phục vụ phân tích. Một nguồn cũng có thể trộn nhiều loại, ví dụ JSON chứa cả mã khách hàng và nội dung phản hồi tự do.

### Chốt cách phân biệt

| Loại           | Dấu hiệu chính                                                        | Ví dụ                           |
| --------------- | ------------------------------------------------------------------------ | --------------------------------- |
| Có cấu trúc  | Có các trường nhất quán, thường biểu diễn bằng bảng          | Bảng khách hàng, đơn hàng   |
| Bán cấu trúc | Có khóa/thẻ, có thể lồng nhau hoặc linh hoạt giữa các bản ghi | JSON, XML                         |
| Phi cấu trúc  | Nội dung không sẵn ở dạng trường/bảng phục vụ truy vấn        | Ảnh, âm thanh, văn bản tự do |

**Câu hỏi thảo luận:** bảng Excel gồm mã sản phẩm, tên và giá thuộc loại nào? Nếu thêm một cột chứa mô tả tự do hoặc ảnh thì phần nội dung đó có đặc điểm gì khác?

### Dữ liệu phát sinh từ đâu?

| Loại           | Nguồn phát sinh phổ biến                                                        | Ví dụ                                                       |
| --------------- | ----------------------------------------------------------------------------------- | ------------------------------------------------------------- |
| Có cấu trúc  | Hệ thống bán hàng, ngân hàng, kế toán, quản lý khách hàng               | Giao dịch, đơn hàng, tồn kho                             |
| Bán cấu trúc | API, ứng dụng web/mobile, hệ thống ghi nhận sự kiện                          | JSON/XML, sự kiện click, log có các trường định dạng |
| Phi cấu trúc  | Camera, microphone, người dùng, hoạt động văn phòng/chăm sóc khách hàng | Ảnh, video, ghi âm, tài liệu và phản hồi tự do        |

### Từ dữ liệu đến công cụ khai thác: RDBMS, SQL và AI

- **Dữ liệu có cấu trúc:** lưu trữ, truy vấn và tổng hợp là bài toán truyền thống đã có các công nghệ trưởng thành như **RDBMS và SQL**. Ví dụ: tính doanh thu từ bảng đơn hàng.
- **Dữ liệu phi cấu trúc:** cần xử lý nội dung để tìm thông tin. AI hiện nay mở rộng khả năng **đọc ảnh hóa đơn, chuyển ghi âm thành văn bản, tìm kiếm và hỏi đáp trên tài liệu**.
- **Hai hướng có thể kết hợp:** AI trích xuất thông tin → kiểm tra kết quả → lưu thành bảng → SQL tổng hợp và phân tích.

Ví dụ với hóa đơn của cửa hàng:

![Ảnh hóa đơn qua AI/OCR trích xuất, kiểm tra, lưu vào PostgreSQL và tổng hợp bằng SQL](./images/invoice-ai-to-sql.svg)

Kết quả trích xuất có thể sai, nên cần kiểm tra trước khi dùng để tính toán. AI cũng có thể phân tích dữ liệu có cấu trúc; xử lý phi cấu trúc không phải lúc nào cũng cần AI. Đây là hai hướng bổ trợ, không phải hai nhóm công cụ loại trừ nhau.

</details>

> **Trong bài này, chúng ta bắt đầu từ nền tảng:** khi dữ liệu đã được tổ chức thành bảng, làm thế nào quản lý và khai thác nó bằng cơ sở dữ liệu quan hệ và SQL?

## 2. Từ bảng dữ liệu đến hệ quản trị quan hệ

> **Thử nghĩ trước khi đọc tiếp:** với 20 khách hàng, một file Excel có thể đủ. Khi nhiều người cùng cập nhật, mã khách bị trùng và cần biết mỗi đơn hàng thuộc về ai, cửa hàng cần quản lý thêm những gì?

<details>
<summary>Mở phần giải thích — từ nhu cầu quản lý đến RDBMS</summary>

Với bảng khách hàng ở trên, có thể bắt đầu bằng Excel hoặc CSV. Khi dữ liệu nhiều hơn và nhiều người cùng sử dụng, cần quản lý thêm:

- Quy tắc dữ liệu: mã khách hàng không trùng, các giá trị lưu đúng kiểu.
- Liên kết: đơn hàng này thuộc về khách hàng nào?
- Quyền truy cập và việc đọc/ghi dữ liệu của nhiều người.

**Hệ quản trị cơ sở dữ liệu quan hệ — RDBMS** tổ chức dữ liệu thành các bảng, kiểm soát các quy tắc dữ liệu và quản lý mối liên hệ giữa các bảng. PostgreSQL là hệ quản trị chúng ta dùng trong khóa học.

</details>

### Bảng, dòng, cột và khóa là gì?

Giả sử cửa hàng có bảng sản phẩm tên `products`:

| product_id | product_name | unit_price |
|---:|---|---:|
| 1 | Áo | 100000 |
| 2 | Túi | 150000 |

- **Bảng — table:** tập hợp dữ liệu về một nhóm đối tượng; `products` lưu danh sách sản phẩm.
- **Dòng/bản ghi — row/record:** một đối tượng cụ thể; dòng có mã `1` là sản phẩm Áo.
- **Cột — column:** một thuộc tính có ý nghĩa xác định; `unit_price` lưu đơn giá của từng sản phẩm.
- **Khóa chính — primary key:** cột hoặc nhóm cột dùng để nhận diện duy nhất một dòng, không được trùng hoặc `NULL`. Trong ví dụ, chọn `product_id`, không dùng tên vì nhiều sản phẩm có thể cùng tên.

Bảng trên chỉ minh họa khái niệm, chưa được tạo trong database. Ở bài DDL sẽ khai báo các cột, kiểu dữ liệu và quy tắc bằng SQL.

### Nếu có nhiều bảng thì sao?

Các bảng có thể liên hệ qua mã, ví dụ đơn hàng lưu mã khách hàng:

```text
Bảng customers                  Bảng orders
customer_id = 1  ←─────────────  customer_id = 1
Tên: An                         Đơn hàng của khách An
```

Các cột cùng tên chưa tự động tạo thành quan hệ: cần xác định ý nghĩa và khai báo quy tắc phù hợp. Buổi này tập trung vào nền tảng bảng và thao tác trên **một bảng**; khóa ngoại và kết hợp nhiều bảng sẽ học sau.

> Dữ liệu có cấu trúc **không chỉ** được lưu trong RDBMS: Excel/CSV cũng có thể chứa dữ liệu dạng bảng. Ngược lại, PostgreSQL còn có thể lưu JSON. Bài học tập trung vào trường hợp phổ biến: **dữ liệu dạng bảng → quản lý bằng RDBMS → khai thác bằng SQL**.
