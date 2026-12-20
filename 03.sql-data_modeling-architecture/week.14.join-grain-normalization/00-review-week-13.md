# 00 — Ôn tập Tuần 13: Cơ sở dữ liệu quan hệ và SQL cơ bản

**Mục tiêu:** giải thích cách tổ chức dữ liệu, phân biệt công cụ với ngôn ngữ SQL, và dự đoán tác động của câu lệnh lên cấu trúc hoặc dữ liệu của một bảng.

**Cách ôn:** chọn **một đáp án** cho mỗi câu và tự giải thích lý do trước khi mở phần đối chiếu. Không cần chạy SQL, cài lại phần mềm hay có sẵn bài làm Tuần 13. Cả 5 câu thuộc phần **Core**; nội dung **Stretch** được nhắc riêng trong tóm tắt cuối bài.

## 5 câu hỏi trắc nghiệm

### Câu 1 — Phân loại dữ liệu và chọn cách xử lý

Một cửa hàng có bảng sản phẩm với các cột cố định, JSON sự kiện website có khóa nhưng các trường có thể khác nhau giữa các sự kiện, và ảnh hóa đơn. Cách phân loại và xử lý nào đúng nếu muốn tổng hợp số tiền từ ảnh?

- **A.** Cả ba đều là dữ liệu có cấu trúc vì đều lưu được thành file; có thể dùng SQL để cộng tiền trực tiếp từ ảnh.
- **B.** Bảng là dữ liệu có cấu trúc, JSON là bán cấu trúc, nội dung ảnh là phi cấu trúc; có thể dùng OCR/AI để trích xuất số tiền, đối chiếu với ảnh rồi lưu thành bảng để tổng hợp bằng SQL.
- **C.** Bảng và JSON đều là dữ liệu có cấu trúc dạng bảng vì đều có tên trường; ảnh là bán cấu trúc vì file có metadata.
- **D.** Bảng là dữ liệu có cấu trúc, JSON là bán cấu trúc, ảnh là phi cấu trúc; có thể đưa số tiền do OCR/AI trích xuất thẳng vào báo cáo mà không cần kiểm tra.

<details>
<summary>Mở đáp án và giải thích câu 1</summary>

**Đáp án: B.** Phân loại theo cách **nội dung được tổ chức để khai thác**, không theo việc dữ liệu có lưu được thành file hay không. JSON có khóa và có thể có cấu trúc lồng nhau nhưng không nhất thiết là bảng phẳng; metadata của ảnh không biến nội dung hóa đơn thành các trường có thể truy vấn. OCR/AI giúp đọc ảnh nhưng có thể đọc nhầm chữ số hoặc nhầm dòng thành tiền với tổng hóa đơn. Cần kiểm tra trước khi lưu số tiền và dùng SQL để tổng hợp.

</details>

### Câu 2 — Từ DBeaver đến đúng bảng

Giả sử `public.hw13_products` tồn tại và bạn gửi câu `SELECT product_id FROM public.hw13_products;` từ kết nối `DMA Course - local`. Kết nối học tập dùng `localhost:5432`, database `dma_course` và user `dma`. Mô tả nào đúng?

- **A.** DBeaver lưu bảng cục bộ; JDBC dùng để đồng bộ bảng sang PostgreSQL sau khi truy vấn.
- **B.** JDBC phân tích và thực thi câu SQL; PostgreSQL chỉ gửi dữ liệu thô về cho driver.
- **C.** PostgreSQL thực thi SQL; `public` là database, `dma_course` là schema, còn `dma` là tên bảng.
- **D.** DBeaver gửi SQL qua PostgreSQL JDBC driver; PostgreSQL thực thi trên bảng `hw13_products` thuộc schema `public` của database đang kết nối, với quyền của user `dma`.

<details>
<summary>Mở đáp án và giải thích câu 2</summary>

**Đáp án: D.** SQL là ngôn ngữ diễn đạt yêu cầu; DBeaver là client, JDBC driver là cầu nối, còn PostgreSQL là hệ quản trị lưu dữ liệu, kiểm tra câu lệnh và quyền, lập kế hoạch rồi thực thi. Server ở `localhost:5432` quản lý database; phiên này mở `dma_course`. `public.hw13_products` chỉ ghi **schema và tên bảng**, không ghi database hay user. Khi không thấy bảng, kiểm tra kết nối và schema trước khi tạo lại; có thể xem ngữ cảnh bằng `SELECT current_database(), current_user, current_schema();`.

![Luồng gửi SQL từ DBeaver qua JDBC đến PostgreSQL và nhận kết quả](../week.13.relational-database-sql-basic/images/sql-query-processing.svg)

</details>

### Câu 3 — Kiểu dữ liệu, khóa và ràng buộc

Trong `public.hw13_products`, mỗi dòng là một sản phẩm. Cần mã nội bộ định danh duy nhất, mã sản phẩm dạng `001A` bắt buộc có và không trùng, đơn giá bắt buộc có, chính xác đến hai chữ số thập phân và không âm; tồn kho bắt buộc có và mặc định bằng `0`. Cách khai báo nào đáp ứng đủ?

| Phương án | `product_id` | `product_code` | `unit_price` | `stock_quantity` |
|---|---|---|---|---|
| **A** | `INTEGER PRIMARY KEY` | `VARCHAR(20) UNIQUE NOT NULL` | `NUMERIC(12, 2) NOT NULL CHECK (unit_price >= 0)` | `INTEGER NOT NULL DEFAULT 0` |
| **B** | `INTEGER PRIMARY KEY` | `VARCHAR(20) UNIQUE` | `NUMERIC(12, 2) NOT NULL CHECK (unit_price >= 0)` | `INTEGER NOT NULL DEFAULT 0` |
| **C** | `INTEGER PRIMARY KEY` | `VARCHAR(20) UNIQUE NOT NULL` | `DOUBLE PRECISION NOT NULL CHECK (unit_price >= 0)` | `INTEGER NOT NULL DEFAULT 0` |
| **D** | `INTEGER PRIMARY KEY` | `VARCHAR(20) UNIQUE NOT NULL` | `NUMERIC(12, 2) CHECK (unit_price >= 0)` | `INTEGER DEFAULT 0` |

<details>
<summary>Mở đáp án và giải thích câu 3</summary>

**Đáp án: A.** Khóa chính `product_id` không trùng và không `NULL`. `product_code` cần cả `UNIQUE` và `NOT NULL`: `UNIQUE` một mình không cấm `NULL` trong PostgreSQL, nên B thiếu điều kiện. Mã là chuỗi, không phải đại lượng để tính toán. `NUMERIC(12, 2)` lưu giá thập phân chính xác; `DOUBLE PRECISION` ở C là kiểu số gần đúng. Ở D, `CHECK (unit_price >= 0)` chặn giá âm nhưng không tự chặn `NULL`; `DEFAULT 0` điền khi bỏ qua cột lúc `INSERT`, không thay thế `NOT NULL` nếu truyền `NULL` trực tiếp.

Câu này chỉ trích bốn cột của bảng. Trong đề Tuần 13, `stock_quantity` còn có `CHECK (stock_quantity >= 0)` để chặn tồn âm. Các cột như `category` có thể lặp vì nhiều sản phẩm cùng nhóm; điều này không vi phạm khóa chính.

</details>

### Câu 4 — Đọc kết quả truy vấn trên một bảng

Giả sử `public.hw13_products` chỉ có **bốn dòng minh họa** dưới đây. `product_id` là khóa chính, `note` được phép `NULL` và giá tính bằng đồng. Không dùng trạng thái bài làm trên máy để trả lời.

| `product_id` | `unit_price` | `stock_quantity` | `note` |
|---:|---:|---:|---|
| 1 | 80000 | 2 | `NULL` |
| 2 | 80000 | 5 | `NULL` |
| 3 | 100000 | 3 | Chuỗi rỗng `''` |
| 4 | 120000 | 0 | `NULL` |

```sql
SELECT product_id, unit_price * stock_quantity AS inventory_value
FROM public.hw13_products
WHERE stock_quantity > 0 AND note IS NULL
ORDER BY unit_price DESC, product_id ASC
LIMIT 1;
```

Kết quả là gì?

- **A.** Mã `2`, giá trị `400000`, vì giá trị tồn kho của mã `2` cao hơn mã `1`.
- **B.** Mã `3`, giá trị `300000`, vì chuỗi rỗng được tính là `NULL`.
- **C.** Mã `1`, giá trị `160000`; bảng nguồn không thay đổi.
- **D.** Mã `4`, giá trị `0`, vì sản phẩm giá cao nhất được lấy trước khi lọc tồn kho.

<details>
<summary>Mở đáp án và giải thích câu 4</summary>

**Đáp án: C.** `WHERE` loại mã `3` vì `''` không phải `NULL` và loại mã `4` vì tồn kho bằng `0`. Hai mã còn lại có cùng đơn giá nên `product_id ASC` đưa mã `1` lên trước. `LIMIT 1` giữ tối đa một dòng kết quả; giá trị tính được là `80000 × 2 = 160000`. Truy vấn sắp theo **đơn giá**, không phải theo giá trị tồn. `AS inventory_value` chỉ đặt tên cho cột kết quả, không thêm cột thật. Mỗi dòng trả về vẫn đại diện cho một sản phẩm, không phải một nhóm.

</details>

### Câu 5 — Phân biệt DDL, CRUD và phạm vi tác động

Hai yêu cầu độc lập trên `public.hw13_products`: **(1)** tạm ngừng bán sản phẩm có `product_id = 2` nhưng giữ bản ghi; **(2)** bỏ cột thử nghiệm `internal_note` đã có, không đụng tới cột `note` hay xóa dòng. Kế hoạch nào đúng?

- **A.** Dùng `DELETE` với điều kiện `product_id = 2`, sau đó dùng `ALTER TABLE … DROP COLUMN internal_note`.
- **B.** Dùng `SELECT` với điều kiện `product_id = 2` để kiểm tra phạm vi, rồi `UPDATE` đặt `is_active = FALSE` với cùng điều kiện và kiểm tra lại. Với cột thử nghiệm, dùng `ALTER TABLE … DROP COLUMN internal_note`.
- **C.** Dùng `SELECT` để tìm mã `2`, rồi `UPDATE` đặt `is_active = FALSE` mà không cần `WHERE` vì đã chọn dòng ở câu trước. Sau đó dùng `ALTER TABLE … DROP COLUMN internal_note`.
- **D.** Dùng `UPDATE` đặt `is_active = FALSE` cho mã `2`, rồi `UPDATE` đặt `internal_note = NULL` cho mọi dòng để bỏ cột.

<details>
<summary>Mở đáp án và giải thích câu 5</summary>

**Đáp án: B.** Tạm ngừng bán là sửa giá trị của một dòng, không phải xóa dòng như ở A. Câu `SELECT` xem trước không giới hạn phạm vi cho câu `UPDATE` tiếp theo; bỏ `WHERE` như ở C sẽ cập nhật tất cả dòng. Đặt giá trị thành `NULL` như ở D không làm cột biến mất. `ALTER TABLE … DROP COLUMN` thay đổi cấu trúc và làm mất dữ liệu của cột đó, nhưng không xóa dòng; `DROP TABLE` thì xóa cả bảng cùng dữ liệu. Trước khi ghi dữ liệu hoặc sửa cấu trúc, kiểm tra đúng bảng; riêng với `UPDATE`/`DELETE`, dùng `SELECT` cùng điều kiện để xem trước rồi kiểm tra lại sau khi chạy.

</details>

## Tóm tắt cuối bài

| Mảng kiến thức | Điểm cần nhớ |
|---|---|
| [Dữ liệu và mô hình quan hệ](../week.13.relational-database-sql-basic/01-data-types-relational-databases-sql.md) | Phân biệt bảng có trường nhất quán, JSON/XML có khóa hoặc thẻ linh hoạt, và nội dung như ảnh/ghi âm. Nếu dùng AI/OCR để trích xuất, đối chiếu nguồn trước khi lưu và tổng hợp. Trong RDBMS, mỗi dòng là một bản ghi, mỗi cột là một thuộc tính, khóa chính định danh duy nhất một dòng. Các bảng có thể liên hệ qua khóa; cột cùng tên không tự tạo ra quan hệ. |
| [Môi trường PostgreSQL](../week.13.relational-database-sql-basic/00-install-postgresql-dbeaver.md) | **DBeaver → JDBC driver → PostgreSQL**. Phân biệt **server → database → schema → table**; user là tài khoản có quyền, không phải một cấp chứa bảng. Kiểm tra kết nối học tập `dma_course` / `dma` và schema đích trước khi chạy lệnh. |
| [SQL và các nhóm lệnh](../week.13.relational-database-sql-basic/02-sql-overview.md) | SQL là ngôn ngữ, không phải hệ quản trị. DDL thay đổi cấu trúc (`CREATE`, `ALTER`, `DROP`); DML đọc/thao tác dữ liệu (`SELECT`, `INSERT`, `UPDATE`, `DELETE`). DCL quản lý quyền (`GRANT`, `REVOKE`); TCL điều khiển giao dịch (`COMMIT`, `ROLLBACK`); Tuần 13 chỉ cần nhận diện hai nhóm sau. |
| [DDL và thiết kế bảng](../week.13.relational-database-sql-basic/03-ddl-basics-postgresql.md) | `CREATE TABLE` khai báo cột, kiểu và quy tắc; `ALTER TABLE` thêm/đổi tên/xóa cột; `DROP TABLE` xóa cả bảng. Chọn kiểu theo ý nghĩa: `INTEGER`/`BIGINT` cho số nguyên, `VARCHAR`/`TEXT` cho chuỗi, `NUMERIC` cho tiền, `DOUBLE PRECISION` cho số gần đúng, `BOOLEAN` cho cờ; phân biệt `DATE`, `TIMESTAMP` và `TIMESTAMPTZ` theo nhu cầu thời gian. `PRIMARY KEY`, `UNIQUE`, `NOT NULL`, `CHECK` và `DEFAULT` phục vụ các mục đích khác nhau. |
| [CRUD và truy vấn một bảng](../week.13.relational-database-sql-basic/04-dml-basic-postgresql.md) | CRUD là **`INSERT` → `SELECT` → `UPDATE` → `DELETE`** tương ứng với thêm, đọc, sửa, xóa dòng; chữ C không phải `CREATE TABLE`. Khi đọc: `FROM` chỉ nguồn, `WHERE` lọc dòng (`AND`/`OR`, dùng ngoặc khi cần), `SELECT` chọn cột hoặc tính biểu thức và `AS` đặt tên kết quả. Dùng `IS NULL`/`IS NOT NULL` để kiểm tra giá trị thiếu; dùng `ORDER BY` với khóa phụ khi cần phân thứ tự đồng hạng, rồi `LIMIT` để lấy tối đa số dòng yêu cầu. |
| [Kiểm tra theo trạng thái dữ liệu](../week.13.relational-database-sql-basic/05-homework-sql-foundations.md) | Đọc dữ liệu mẫu trước khi thay đổi; xem trước và kiểm tra lại mỗi lần sửa/xóa. Kiểm tra cả số dòng, cấu trúc cột và giá trị, không chỉ thông báo chạy thành công. Thử từng vi phạm ràng buộc riêng để biết lỗi do khóa chính, mã trùng, thiếu giá trị hay giá âm. |

**Stretch — chỉ cần nhận diện khi ôn:** `IN` lọc theo danh sách, `BETWEEN` gồm cả hai đầu mút, `ILIKE` tìm theo mẫu không phân biệt hoa thường và `DISTINCT` loại dòng kết quả trùng. Với `GROUP BY category`, mỗi dòng kết quả là **một nhóm sản phẩm** thay vì một sản phẩm; `COUNT(*)` đếm số dòng và `SUM(stock_quantity)` cộng số lượng tồn trong nhóm, không phải doanh thu. `RETURNING` có thể hiển thị dòng vừa được sửa hoặc xóa trong PostgreSQL.

> **Nhớ lại trước khi sang Bài 01**
>
> - `SELECT` chọn các cột muốn xem, chẳng hạn tên sản phẩm và số lượng tồn.
> - `FROM` chỉ bảng đang đọc. Các truy vấn Tuần 13 đọc từ một bảng.
> - `WHERE` lọc các dòng trả về. `WHERE stock_quantity > 0` giữ sản phẩm còn hàng trong kết quả, chứ không xóa sản phẩm hết hàng khỏi bảng.
>
> **Tự nhẩm:** Áo tồn 5, Mũ tồn 3, Túi tồn 0. Cả ba đều thuộc *Thời trang*. Khi lọc bằng `stock_quantity > 0`, sản phẩm nào xuất hiện?

**Chuyển sang [Bài 01 — Từ một bảng đến nhiều bảng](./01-setup-week-14.md):** Nếu muốn xem thêm mô tả danh mục mà bảng sản phẩm không có cột đó, thông tin ấy nên được lưu ở đâu?
