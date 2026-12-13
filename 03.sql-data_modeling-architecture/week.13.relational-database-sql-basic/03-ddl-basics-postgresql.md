# 03 — DDL cơ bản: tạo và thay đổi bảng trong PostgreSQL

## Mục tiêu

- Tạo bảng với kiểu dữ liệu và quy tắc phù hợp.
- Thêm, đổi tên và xóa một cột bằng `ALTER TABLE`.
- Phân biệt thay đổi cấu trúc bảng với thay đổi dữ liệu.
- Xóa đúng bảng thực hành bằng `DROP TABLE`.

**Trước bài:** hoàn thành [cài đặt](./00-install-postgresql-dbeaver.md) và đọc [tổng quan SQL](./02-sql-overview.md). Dùng connection **`DMA Course - local`**, database **`dma_course`**, user **`dma`**.

## 1. DDL làm gì?

> **Thử nghĩ trước khi đọc tiếp:** muốn lưu sản phẩm, chỉ đặt tên bảng đã đủ chưa? Làm sao quy định giá phải là số, tên không bị thiếu và mã sản phẩm không trùng?

<details>
<summary>Mở phần giải thích — vai trò của DDL</summary>

**DDL — Data Definition Language** dùng để định nghĩa và thay đổi cấu trúc đối tượng trong database. Bài này tập trung vào **bảng**:

![Vòng đời bảng thực hành: CREATE TABLE, ALTER TABLE và DROP TABLE](./images/ddl-table-lifecycle.svg)

`INSERT`, `UPDATE`, `DELETE` thao tác các dòng dữ liệu, không phải DDL. Trong demo chỉ dùng một ít `INSERT`/`SELECT` để kiểm tra bảng vừa tạo.

</details>

### Bản đồ các lệnh sẽ dùng

| Nhu cầu | Lệnh DDL | Phần thực hành |
|---|---|---|
| Tạo bảng với các cột và quy tắc | `CREATE TABLE` | Mục 3 |
| Thêm cột vào bảng đã có | `ALTER TABLE … ADD COLUMN` | Mục 5 |
| Đổi tên cột | `ALTER TABLE … RENAME COLUMN` | Mục 5 |
| Xóa cột cùng dữ liệu của cột | `ALTER TABLE … DROP COLUMN` | Mục 5 |
| Xóa cả bảng cùng dữ liệu | `DROP TABLE` | Mục 6 |

`ALTER TABLE` là lệnh thay đổi bảng; `ADD COLUMN`, `RENAME COLUMN`, `DROP COLUMN` chỉ định thao tác cụ thể. Dấu `…` đại diện phần tên bảng và chi tiết sẽ điền trong ví dụ, không gõ nguyên dấu này vào SQL. Cú pháp đầy đủ và link tài liệu nằm ở cheat sheet mục 8.

## 2. Từ yêu cầu nghiệp vụ đến kiểu dữ liệu và ràng buộc

Cửa hàng cần lưu sản phẩm với mã riêng, tên, đơn giá, tồn kho, ngày tạo và trạng thái còn bán.

### Chọn kiểu dữ liệu

| Kiểu PostgreSQL     | Đặc điểm                                                                              | Khi nào chọn?                                                                | Ví dụ giá trị               |
| -------------------- | ----------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------ | ------------------------------- |
| `INTEGER`          | Số nguyên, khoảng −2,1 tỷ đến +2,1 tỷ                                             | Số lượng hoặc mã nội bộ trong phạm vi phù hợp                        | `150`                         |
| `BIGINT`           | Số nguyên có phạm vi lớn hơn `INTEGER`                                            | Mã hoặc bộ đếm có thể vượt phạm vi `INTEGER`                       | `3000000000`                  |
| `VARCHAR(n)`       | Chuỗi tối đa `n` ký tự                                                             | Mã sản phẩm, tên hoặc số điện thoại có giới hạn độ dài          | `'P001'`, `'0900000000'`    |
| `TEXT`             | Văn bản không đặt giới hạn ký tự như `VARCHAR(n)`                             | Mô tả, ghi chú có độ dài linh hoạt                                     | `'Túi vải màu xanh'`       |
| `NUMERIC(p, s)`    | Số thập phân chính xác, tổng `p` chữ số và `s` chữ số sau dấu thập phân | Giá tiền và tính toán cần độ chính xác thập phân                   | `150000.50`                   |
| `DOUBLE PRECISION` | Số thực gần đúng                                                                     | Phép đo, tính toán chấp nhận sai số số thực                           | `36.75`                       |
| `DATE`             | Chỉ lưu ngày                                                                           | Ngày sinh, ngày tạo khi không cần giờ                                    | `'2026-12-10'`                |
| `TIMESTAMP`        | Lưu ngày và giờ, không có thông tin múi giờ                                      | Giờ địa phương khi quy ước không cần chuyển đổi múi giờ          | `'2026-12-10 09:30:00'`       |
| `TIMESTAMPTZ`      | Lưu một thời điểm, hiển thị theo múi giờ của phiên kết nối                   | Thời điểm đặt hàng hoặc sự kiện có người dùng ở nhiều múi giờ | `'2026-12-10 09:30:00+07:00'` |
| `BOOLEAN`          | Giá trị đúng/sai; có thể `NULL` nếu không đặt `NOT NULL`                    | Cờ trạng thái như còn bán hay không                                     | `TRUE`, `FALSE`             |

**Mẹo chọn nhanh:**

- **Có chữ số chưa chắc là số:** số điện thoại, mã có số `0` ở đầu nên lưu bằng chuỗi để giữ nguyên giá trị; thường không dùng chúng để cộng/trừ.
- **Giá tiền cần chính xác:** chọn `NUMERIC`, không dùng `DOUBLE PRECISION` chỉ vì giá có phần thập phân. `NUMERIC(12, 2)` cho tối đa 10 chữ số trước và 2 chữ số sau dấu thập phân.
- **Đếm số lượng:** thường bắt đầu bằng `INTEGER`; chỉ chọn `BIGINT` khi phạm vi dữ liệu cần thiết.
- **Chỉ cần ngày:** chọn `DATE`. Nếu cần một thời điểm dùng chung giữa nhiều múi giờ, cân nhắc `TIMESTAMPTZ`. Kiểu này không giữ lại tên múi giờ gốc; cùng một thời điểm có thể hiển thị khác khi đổi múi giờ của phiên.

Demo bên dưới chỉ dùng `INTEGER`, `VARCHAR`, `NUMERIC`, `DATE` và `BOOLEAN`; các kiểu còn lại để nhận diện, chưa cần thực hành hết.

**Đọc thêm, chưa bắt buộc:** [UUID](https://www.postgresql.org/docs/current/datatype-uuid.html), [JSON/JSONB](https://www.postgresql.org/docs/current/datatype-json.html), [Array](https://www.postgresql.org/docs/current/arrays.html). Toàn bộ danh sách ở [PostgreSQL — Data types](https://www.postgresql.org/docs/current/datatype.html).

### Đặt quy tắc cho dữ liệu

| Quy tắc                     | Cách khai báo | Ý nghĩa trong bài                                        |
| ---------------------------- | --------------- | ----------------------------------------------------------- |
| Mỗi dòng có mã duy nhất | `PRIMARY KEY` | `product_id` không trùng và không được `NULL`    |
| Bắt buộc có giá trị     | `NOT NULL`    | Không bỏ trống tên hoặc giá dưới dạng `NULL`     |
| Giá trị không trùng      | `UNIQUE`      | `product_code` không trùng giữa các sản phẩm        |
| Giá trị hợp lệ           | `CHECK`       | Giá và tồn kho không âm                                |
| Giá trị mặc định        | `DEFAULT`     | Tự điền khi câu `INSERT` không chỉ định cột đó |

`DEFAULT` không phải điều kiện kiểm tra dữ liệu. `NOT NULL` cũng không cấm chuỗi rỗng `''`; ví dụ này chưa kiểm tra tên chỉ chứa khoảng trắng. Cột mã sản phẩm sẽ có cả `UNIQUE` và `NOT NULL` để vừa không trùng, vừa bắt buộc có mã.

Một bảng có một khóa chính; khóa đó có thể gồm một hoặc nhiều cột. Demo chỉ dùng khóa chính một cột. Khóa ngoại để liên kết bảng sẽ được thực hành sau, không cần JOIN trong bài DDL này.

## 3. Demo bước 1 — Tạo bảng sản phẩm

**Phạm vi an toàn:** chỉ tạo và chỉnh bảng mới tên **`public.ddl_products`**. Đây là bảng thường, dữ liệu vẫn còn sau khi đóng/mở lại DBeaver cho đến khi bạn chủ động xóa bảng.

`public` là schema có sẵn trong database, có thể hình dung như một ngăn chứa bảng. `public.ddl_products` nghĩa là bảng `ddl_products` trong ngăn `public` của database đang kết nối. Chưa cần tạo hoặc quản trị schema riêng.

Mở SQL Editor của `DMA Course - local`, kiểm tra trước:

```sql
SELECT current_database(), current_user;
```

Kết quả phải là `dma_course` và `dma`. Sau đó chạy:

```sql
CREATE TABLE public.ddl_products (
    product_id INTEGER PRIMARY KEY,
    product_code VARCHAR(20) UNIQUE NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    unit_price NUMERIC(12, 2) NOT NULL CHECK (unit_price >= 0),
    stock_quantity INTEGER NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    created_on DATE NOT NULL DEFAULT CURRENT_DATE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);
```

Đọc câu lệnh: **tạo bảng** → liệt kê **tên cột, kiểu dữ liệu, quy tắc** → đóng ngoặc và kết thúc bằng `;`.

| Tên cột | Kiểu dữ liệu | Quy tắc |
|---|---|---|
| `product_id` | `INTEGER` | `PRIMARY KEY`: duy nhất, không `NULL` |
| `product_code` | `VARCHAR(20)` | `UNIQUE`, `NOT NULL` |
| `product_name` | `VARCHAR(100)` | `NOT NULL` |
| `unit_price` | `NUMERIC(12, 2)` | `NOT NULL`, `CHECK (unit_price >= 0)` |
| `stock_quantity` | `INTEGER` | `NOT NULL`, `DEFAULT 0`, `CHECK (stock_quantity >= 0)` |
| `created_on` | `DATE` | `NOT NULL`, `DEFAULT CURRENT_DATE` |
| `is_active` | `BOOLEAN` | `NOT NULL`, `DEFAULT TRUE` |

Chạy tiếp để xem bảng vừa tạo:

```sql
SELECT *
FROM public.ddl_products;
```

`*` nghĩa là lấy tất cả các cột. Kết quả hiển thị **7 cột nhưng 0 dòng** vì bảng mới chỉ có cấu trúc, chưa được thêm dữ liệu. Đây là kết quả bình thường, không phải lỗi; sau bước `INSERT` ở mục 4 sẽ có dữ liệu để xem.

**Kiểm tra trong DBeaver:** mở connection → **Schemas → public → Tables**, chọn Refresh nếu chưa thấy bảng. Mở bảng và xem phần **Columns**; cần thấy 7 cột như câu lệnh. Vị trí menu có thể khác theo phiên bản.

> Nếu báo bảng đã tồn tại, kiểm tra bảng đó trước khi làm tiếp. Không thêm `IF NOT EXISTS` chỉ để bỏ qua lỗi: bảng có sẵn có thể khác cấu trúc bạn đang định tạo. Không tự xóa bảng không rõ nguồn gốc.

## 4. Demo bước 2 — Thêm dữ liệu để kiểm tra cấu trúc

Chạy riêng từng câu, đợi hoàn thành rồi mới chạy tiếp.

```sql
INSERT INTO public.ddl_products
    (product_id, product_code, product_name, unit_price, stock_quantity)
VALUES
    (1, 'P001', 'Áo', 100000, 5),
    (2, 'P002', 'Túi', 150000, 0),
    (3, 'P003', 'Bút', 10000, 10);
```

```sql
SELECT *
FROM public.ddl_products;
```

Kết quả mong đợi có **3 dòng**. Bảng dưới chỉ liệt kê các cột chính và trình bày theo mã để đối chiếu; query lấy cả 7 cột, chưa yêu cầu thứ tự vì phần sắp xếp sẽ học ở bài DML:

| product_id | product_code | product_name | unit_price | stock_quantity |
| ---------: | ------------ | ------------ | ---------: | -------------: |
|          1 | P001         | Áo          |  100000.00 |              5 |
|          2 | P002         | Túi         |  150000.00 |              0 |
|          3 | P003         | Bút         |   10000.00 |             10 |

Hai cột còn lại được điền mặc định: `created_on` là ngày hiện tại của phiên database, `is_active` là `TRUE` (DBeaver có thể hiển thị dưới dạng ô tích). `stock_quantity` ở ví dụ này được điền trực tiếp; nếu bỏ cột đó khi thêm sản phẩm mới thì mặc định là `0`.

### Ràng buộc là cổng kiểm tra dữ liệu

> **Thử nghĩ trước khi chạy:** sản phẩm có giá âm có được lưu không? Nếu bị từ chối thì do quy tắc nào đã khai báo?

<details>
<summary>Mở phần giải thích và demo — kiểm tra dữ liệu không hợp lệ</summary>

![PostgreSQL chấp nhận dữ liệu hợp lệ và từ chối giá âm, mã trùng hoặc tên NULL](./images/ddl-constraint-validation.svg)

Các quy tắc được PostgreSQL kiểm tra khi ghi dữ liệu. Sơ đồ là các tình huống minh họa độc lập, không phải bước thêm dữ liệu mới của demo.

### Thử một dữ liệu không hợp lệ

Chỉ bôi chọn câu dưới và chạy riêng; **dự kiến sẽ báo lỗi**:

```sql
INSERT INTO public.ddl_products
    (product_id, product_code, product_name, unit_price)
VALUES
    (4, 'P004', 'Sản phẩm lỗi', -1000);
```

Kết quả mong đợi: lỗi vi phạm **check constraint**, không thêm dòng mới. Đây là quy tắc bảo vệ dữ liệu hoạt động, không phải lỗi cài đặt. Nếu phiên không cho chạy tiếp sau lỗi, nhờ giảng viên kiểm tra trạng thái trước khi tiếp tục.

</details>

## 5. Demo bước 3 — Thay đổi bảng bằng ALTER TABLE

### Thêm một cột

```sql
ALTER TABLE public.ddl_products
ADD COLUMN description VARCHAR(200);
```

```sql
SELECT *
FROM public.ddl_products;
```

Bảng có thêm cột `description`. Ba dòng cũ vẫn còn, giá trị cột mới là `NULL` vì chưa có dữ liệu hoặc giá trị mặc định.

### Đổi tên cột

```sql
ALTER TABLE public.ddl_products
RENAME COLUMN description TO note;
```

```sql
SELECT *
FROM public.ddl_products;
```

Kết quả có cột `note` thay cho `description`, không tạo thêm cột thứ hai. Nếu viết query chỉ định cột này sau khi đổi tên, phải dùng tên mới `note`.

### Xóa cột

```sql
ALTER TABLE public.ddl_products
DROP COLUMN note;
```

Refresh phần Columns trong DBeaver để thấy bảng trở lại 7 cột ban đầu. **Xóa cột làm mất cả dữ liệu của cột đó** nếu đã có; demo chỉ xóa cột vừa thêm.

## 6. Demo bước 4 — Xóa bảng thực hành

Chỉ chạy sau khi hoàn thành demo và lưu các câu SQL cần giữ:

```sql
DROP TABLE public.ddl_products;
```

Refresh cây dữ liệu: bảng không còn trong danh sách.

| Lệnh                               | Sau khi chạy                   |
| ----------------------------------- | ------------------------------- |
| `DELETE FROM ...`                 | Xóa dòng; bảng vẫn còn     |
| `ALTER TABLE ... DROP COLUMN ...` | Xóa một cột; bảng vẫn còn |
| `DROP TABLE ...`                  | Xóa cả bảng cùng dữ liệu  |

## 7. Thực hành và tự kiểm tra

### Core — Bắt buộc

1. Chạy lần lượt demo tạo bảng → thêm dữ liệu → thử dữ liệu sai → thay đổi cột → xóa bảng.
2. Giải thích vì sao chọn `INTEGER` cho tồn kho và `NUMERIC` cho giá tiền.
3. Phân biệt `DROP COLUMN`, `DROP TABLE` và `DELETE`.

**Sản phẩm:** file `.sql` lưu các câu của demo, ghi rõ câu kiểm tra giá âm **cố ý gây lỗi**. Đạt khi tạo đúng 7 cột, có 3 dòng hợp lệ, dữ liệu sai bị từ chối, cột thêm/đổi tên/xóa đúng và chỉ dọn bảng thực hành. Nộp theo quy định hiện hành nếu được yêu cầu; tài liệu không đặt deadline riêng.

### Stretch — Tùy chọn, làm trước bước xóa bảng

Chọn một hướng, không cần làm hết:

- Tìm cú pháp đổi tên bảng bằng `ALTER TABLE ... RENAME TO ...`; nếu đổi tên, cập nhật đúng tên trong câu dọn bảng.
- Phác thảo bảng danh mục có mã riêng và cách dùng **FOREIGN KEY** để mỗi sản phẩm thuộc một danh mục tồn tại. Chưa cần viết JOIN.
- Tìm hiểu **CREATE TABLE AS SELECT (CTAS)**: tạo `public.ddl_products_copy` từ kết quả đọc bảng demo. Không mặc định khóa chính, `UNIQUE`, `DEFAULT` hoặc các ràng buộc được sao chép theo. Dọn cả bảng copy nếu đã tạo.

### Khi gặp lỗi

- **Bảng đã tồn tại / mã trùng:** có thể đã chạy lại một phần demo; xem bảng và dữ liệu hiện có, không thêm lại 3 dòng liên tục.
- **Không thấy bảng/cột trong giao diện:** kiểm tra đúng database/schema và Refresh cây dữ liệu.
- **Không đủ quyền:** xác nhận connection dùng user `dma` trong `dma_course`; không chuyển sang superuser chỉ để bỏ qua lỗi.
- **Không tìm thấy cột:** có thể đã đổi tên hoặc xóa cột ở bước trước. Chạy theo thứ tự, không chạy lại query dùng tên cũ.

**Chốt bài:** DDL định nghĩa cấu trúc và quy tắc; dữ liệu nhập vào phải tuân thủ các quy tắc đó. Tiếp theo, dùng CRUD để thêm, đọc, sửa và xóa các dòng trên một bảng ở [bài 04](./04-dml-basic-postgresql.md).

## 8. Cheat sheet — Các lệnh DDL thường dùng

### Tạo, thay đổi và xóa bảng

| Thao tác                 | Mô tả                                                        | Ví dụ PostgreSQL                                                                        | Tài liệu chính thức                                                          |
| ------------------------- | -------------------------------------------------------------- | ----------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------- |
| Tạo bảng                | Khai báo tên, cột, kiểu và ràng buộc                    | `CREATE TABLE public.ddl_example (id INTEGER PRIMARY KEY, name VARCHAR(100) NOT NULL);` | [CREATE TABLE](https://www.postgresql.org/docs/current/sql-createtable.html)      |
| Thêm cột                | Bổ sung cột mới                                             | `ALTER TABLE public.ddl_products ADD COLUMN description TEXT;`                          | [ALTER TABLE](https://www.postgresql.org/docs/current/sql-altertable.html)        |
| Đổi tên cột           | Đổi tên, giữ dữ liệu trong cột                          | `ALTER TABLE public.ddl_products RENAME COLUMN description TO note;`                    | [ALTER TABLE](https://www.postgresql.org/docs/current/sql-altertable.html)        |
| Đổi kiểu cột          | Thay đổi kiểu khi dữ liệu hiện có chuyển đổi được | `ALTER TABLE public.ddl_products ALTER COLUMN product_name TYPE VARCHAR(200);`          | [ALTER TABLE](https://www.postgresql.org/docs/current/sql-altertable.html)        |
| Xóa cột                 | Xóa cột cùng dữ liệu của cột                            | `ALTER TABLE public.ddl_products DROP COLUMN note;`                                     | [ALTER TABLE](https://www.postgresql.org/docs/current/sql-altertable.html)        |
| Đổi tên bảng          | Tên cũ không còn dùng để truy vấn bảng này           | `ALTER TABLE public.ddl_products RENAME TO ddl_products_demo;`                          | [ALTER TABLE](https://www.postgresql.org/docs/current/sql-altertable.html)        |
| Tạo bảng từ query      | Tạo bảng mới chứa kết quả truy vấn                      | `CREATE TABLE public.ddl_products_copy AS SELECT * FROM public.ddl_products;`           | [CREATE TABLE AS](https://www.postgresql.org/docs/current/sql-createtableas.html) |
| Xóa bảng                | Xóa cả bảng và dữ liệu                                   | `DROP TABLE public.ddl_products;`                                                       | [DROP TABLE](https://www.postgresql.org/docs/current/sql-droptable.html)          |
| Xóa nếu bảng tồn tại | Không báo lỗi chỉ vì bảng không tồn tại               | `DROP TABLE IF EXISTS public.ddl_example;`                                              | [DROP TABLE](https://www.postgresql.org/docs/current/sql-droptable.html)          |

**Lưu ý:** `IF EXISTS` không bảo vệ khỏi xóa nhầm bảng. Đổi tên bảng xong phải dùng tên mới cho các câu sau. CTAS không tự sao chép toàn bộ khóa, ràng buộc và giá trị mặc định của bảng nguồn.

### Giá trị mặc định và ràng buộc — Tra cứu thêm

| Thao tác                    | Mô tả                                                           | Ví dụ PostgreSQL                                                                                           | Tài liệu chính thức                                                    |
| ---------------------------- | ----------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------ | -------------------------------------------------------------------------- |
| Đặt mặc định            | Dùng khi thêm dòng mới mà không chỉ định cột này       | `ALTER TABLE public.ddl_products ALTER COLUMN stock_quantity SET DEFAULT 0;`                               | [ALTER TABLE](https://www.postgresql.org/docs/current/sql-altertable.html)  |
| Bỏ mặc định              | Không tự điền giá trị mặc định cho lần thêm tiếp theo | `ALTER TABLE public.ddl_products ALTER COLUMN stock_quantity DROP DEFAULT;`                                | [ALTER TABLE](https://www.postgresql.org/docs/current/sql-altertable.html)  |
| Bắt buộc có giá trị     | Không cho phép cột chứa `NULL`                              | `ALTER TABLE public.ddl_products ALTER COLUMN product_name SET NOT NULL;`                                  | [ALTER TABLE](https://www.postgresql.org/docs/current/sql-altertable.html)  |
| Thêm điều kiện kiểm tra | Đặt tên để thuận tiện quản lý ràng buộc                | `ALTER TABLE public.ddl_products ADD CONSTRAINT ddl_products_stock_limit CHECK (stock_quantity <= 10000);` | [Constraints](https://www.postgresql.org/docs/current/ddl-constraints.html) |
| Bỏ ràng buộc có tên     | Loại bỏ đúng quy tắc đã chỉ định                        | `ALTER TABLE public.ddl_products DROP CONSTRAINT ddl_products_stock_limit;`                                | [ALTER TABLE](https://www.postgresql.org/docs/current/sql-altertable.html)  |

Đổi mặc định không sửa dữ liệu cũ. Thêm `NOT NULL` hoặc `CHECK` có thể thất bại nếu dữ liệu đang có không đáp ứng quy tắc; không xóa dữ liệu chỉ để làm lệnh chạy thành công.

Nếu đã thử tạo bảng `ddl_example` hoặc `ddl_products_copy`, nhớ dọn đúng các bảng đó. Nếu đổi tên bảng demo, dùng tên mới khi dọn; không dùng `CASCADE` để ép xóa.

**Đọc thêm:** [PostgreSQL — Data definition](https://www.postgresql.org/docs/current/ddl.html), [Data types](https://www.postgresql.org/docs/current/datatype.html). Các liên kết `/current/` trỏ tới tài liệu bản ổn định hiện hành; có thể chọn phiên bản tương ứng với PostgreSQL đang cài trên trang tài liệu.
