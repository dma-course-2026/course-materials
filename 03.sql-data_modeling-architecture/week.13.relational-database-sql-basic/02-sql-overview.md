# 02 — Tổng quan SQL

## Mục tiêu

- Giải thích SQL là gì và được dùng để làm gì.
- Nhận diện các nhóm lệnh và bảy lệnh thường gặp.
- Đọc được các thành phần cơ bản trong một câu SQL.
- Mô tả đường đi từ câu SQL tới kết quả, chưa cần hiểu cơ chế xử lý bên trong.

**Trước bài:** đọc [từ các loại dữ liệu đến SQL](./01-data-types-relational-databases-sql.md). Nếu thực hành, dùng connection `DMA Course - local` đã tạo trong [file 00](./00-install-postgresql-dbeaver.md).

## 1. SQL là gì?

> **Thử nghĩ trước khi đọc tiếp:** trong Python, bạn có thể viết vòng lặp để tìm từng sản phẩm phù hợp. Với bảng dữ liệu trong PostgreSQL, có thể chỉ nói mình muốn lấy những sản phẩm nào mà không viết vòng lặp không?

<details>
<summary>Mở phần giải thích — SQL diễn đạt yêu cầu về dữ liệu</summary>

**SQL — Structured Query Language** là ngôn ngữ dùng để làm việc với dữ liệu, đặc biệt trong hệ quản trị cơ sở dữ liệu quan hệ.

- Dùng SQL để tạo cấu trúc, thêm/sửa/xóa và truy vấn dữ liệu.
- Khi truy vấn, chủ yếu mô tả **muốn lấy kết quả gì**; hệ quản trị lựa chọn cách thực hiện.
- SQL là ngôn ngữ; PostgreSQL là hệ quản trị; DBeaver là ứng dụng client để gửi SQL và xem kết quả.

**Vì sao học SQL?** Một câu ngắn có thể lọc hoặc tổng hợp nhiều dòng; kiến thức nền có thể áp dụng ở nhiều hệ quản trị. Tuy nhiên, không phải mọi câu SQL đều chạy nguyên vẹn trên mọi hệ: kiểu dữ liệu, hàm, cú pháp và tính năng có thể khác. Bài học dùng **PostgreSQL**.

</details>

### Một chút lịch sử — Không cần ghi nhớ mốc năm

| Mốc                 | Ý nghĩa                                                                        |
| -------------------- | -------------------------------------------------------------------------------- |
| 1970                 | E. F. Codd công bố mô hình dữ liệu quan hệ, đặt nền tảng cho RDBMS    |
| Thập niên 1970     | SQL phát triển từ nghiên cứu tại IBM, ban đầu có tên SEQUEL            |
| 1986–1987           | SQL được chuẩn hóa lần lượt bởi ANSI và ISO                            |
| Các phiên bản sau | Tiếp tục bổ sung tính năng để phục vụ nhiều nhu cầu xử lý dữ liệu |

Điểm cần nhớ là SQL có nền tảng lâu đời và tiêu chuẩn chung, đồng thời mỗi hệ quản trị có phần mở rộng riêng.

## 2. SQL có những nhóm lệnh nào?

![Các nhóm lệnh SQL: DDL, DML, DCL và TCL](./images/sql-command-groups.svg)

| Nhóm         | Tên đầy đủ              | Dùng để làm gì?                                      | Lệnh ví dụ                                  |
| ------------- | ---------------------------- | --------------------------------------------------------- | ---------------------------------------------- |
| **DDL** | Data Definition Language     | Tạo hoặc thay đổi cấu trúc đối tượng như bảng | `CREATE`, `ALTER`, `DROP`                |
| **DML** | Data Manipulation Language   | Đọc và thao tác các dòng dữ liệu                  | `SELECT`, `INSERT`, `UPDATE`, `DELETE` |
| **DCL** | Data Control Language        | Cấp hoặc thu hồi quyền truy cập                      | `GRANT`, `REVOKE`                          |
| **TCL** | Transaction Control Language | Xác nhận hoặc hủy một nhóm thay đổi dữ liệu     | `COMMIT`, `ROLLBACK`                       |

**Bài nhập môn tập trung DDL và DML.** DCL và TCL chỉ cần nhận diện, chưa thực hành phân quyền hoặc giao dịch.

### Bảy lệnh thường gặp

| Lệnh      | Hiểu ngắn gọn                | Ví dụ nhu cầu                            |
| ---------- | ------------------------------- | ------------------------------------------- |
| `CREATE` | Tạo đối tượng              | Tạo bảng sản phẩm                       |
| `ALTER` | Thay đổi cấu trúc đối tượng | Thêm, đổi tên hoặc xóa cột trong bảng |
| `INSERT` | Thêm dòng                     | Thêm sản phẩm mới                       |
| `SELECT` | Đọc/truy vấn                 | Tìm sản phẩm có giá từ 100.000 đồng |
| `UPDATE` | Sửa giá trị trong các dòng | Đổi giá một sản phẩm                  |
| `DELETE` | Xóa các dòng                 | Xóa một sản phẩm khỏi bảng            |
| `DROP`   | Xóa đối tượng              | Xóa cả bảng sản phẩm                   |

**Phân biệt quan trọng:** `DELETE` xóa dữ liệu trong bảng; `DROP TABLE` xóa cả bảng cùng dữ liệu. `UPDATE`/`DELETE` không có điều kiện có thể tác động tới toàn bộ dòng, nên luôn kiểm tra phạm vi trước khi chạy.

## 3. Một câu SQL được xử lý thế nào?

**Câu hỏi nhanh:** nếu PostgreSQL đã dừng, mở DBeaver và viết SQL có đủ để lấy dữ liệu không? Thành phần nào đang thiếu trong luồng xử lý?

<details>
<summary>Mở phần giải thích — đường đi từ câu SQL tới kết quả</summary>

![SQL được gửi từ DBeaver qua driver đến PostgreSQL, được kiểm tra, lập kế hoạch và thực thi để trả kết quả](./images/sql-query-processing.svg)

1. Bạn viết SQL trong DBeaver và chọn chạy.
2. Driver chuyển yêu cầu tới PostgreSQL.
3. PostgreSQL kiểm tra cú pháp, đối tượng được nhắc tới và quyền truy cập.
4. Hệ quản trị chọn kế hoạch thực hiện rồi đọc/xử lý dữ liệu.
5. DBeaver nhận kết quả hoặc thông báo lỗi và hiển thị cho bạn.

Đây là sơ đồ giản lược. Chưa cần học bộ tối ưu hóa, quản lý file hay quản lý giao dịch ở bước nhập môn.

</details>

## 4. Đọc một câu SQL đơn giản

**Ví dụ minh họa cú pháp, chưa yêu cầu chạy:** giả sử đã có bảng `products` với các cột như ví dụ ở [bài 01](./01-data-types-relational-databases-sql.md). Bảng này chưa được tạo trên máy; phần thực hành tạo bảng và thao tác dữ liệu nằm ở bài 03–04.

```sql
-- Xem tên và đơn giá sản phẩm
SELECT product_name, unit_price
FROM products;
```

| Thành phần | Trong ví dụ | Ý nghĩa |
|---|---|---|
| Chọn dữ liệu muốn xem | `SELECT product_name, unit_price` | Lấy hai cột tên và giá |
| Chỉ định bảng nguồn | `FROM products` | Đọc từ bảng sản phẩm |
| Tên bảng/cột | `products`, `product_name`, `unit_price` | Tên các đối tượng được nhắc tới |
| Chú thích | Dòng bắt đầu bằng `--` | Ghi chú cho người đọc, không phải lệnh cần thực thi |
| Kết thúc câu lệnh | `;` | Đánh dấu hết một câu SQL |

Đọc thành một câu: **lấy tên và đơn giá từ bảng sản phẩm**. Chưa cần thêm điều kiện, tính toán hoặc sắp xếp để hiểu cấu trúc cơ bản này.

Một vài quy ước sẽ dùng trong các ví dụ tiếp theo:

- Chuỗi ký tự dùng nháy đơn, ví dụ `'Áo'`; số viết như `100000`, không thêm dấu phân cách hàng nghìn.
- Xuống dòng và thụt lề để dễ đọc; xuống dòng không tự kết thúc câu lệnh.
- Từ khóa thường viết hoa; tên bảng/cột dùng chữ thường và dấu gạch dưới.

**Chốt bài:** SQL giúp diễn đạt yêu cầu làm việc với dữ liệu. Tiếp theo, tạo bảng bằng DDL ở [bài 03](./03-ddl-basics-postgresql.md), rồi học từng thao tác CRUD và các nhu cầu đọc bổ sung ở [bài 04](./04-dml-basic-postgresql.md). Các thành phần mới sẽ được giải thích khi cần dùng.
