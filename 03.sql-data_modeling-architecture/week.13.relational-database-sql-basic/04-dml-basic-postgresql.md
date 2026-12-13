# 04 — DML cơ bản: thao tác dữ liệu trên một bảng

## Mục tiêu

- Thêm một hoặc nhiều dòng bằng `INSERT`.
- Đọc, lọc và sắp xếp dữ liệu bằng `SELECT`, `WHERE`, `ORDER BY`, `LIMIT`.
- Sửa và xóa đúng dòng bằng `UPDATE`, `DELETE`.
- Kiểm tra phạm vi tác động trước và kết quả sau khi thay đổi dữ liệu.

**Trước bài:** hoàn thành [DDL cơ bản](./03-ddl-basics-postgresql.md). Dùng connection **`DMA Course - local`**, database **`dma_course`**, user **`dma`**.

## 1. Lưu được dữ liệu rồi, cần quản lý thế nào?

Ở bài trước, chúng ta đã biết tạo bảng và đặt quy tắc cho dữ liệu. Nhưng **chỉ có nơi lưu chưa đủ**: thông tin cần được sử dụng và thay đổi trong quá trình hoạt động.

> **Thử nghĩ trước khi đọc tiếp:** cửa hàng có một danh sách sản phẩm. Khi nhập hàng mới, tra giá, điều chỉnh tồn kho hoặc loại bỏ một bản ghi nhập nhầm, bạn cần làm những thao tác gì với danh sách đó?

<details>
<summary>Mở phần giải thích — từ nhu cầu quản lý đến CRUD và SQL</summary>

Bốn nhu cầu cơ bản xuất hiện là:

- **Thêm** thông tin khi có đối tượng mới.
- **Đọc/tìm** thông tin đã lưu để sử dụng.
- **Sửa** thông tin khi có thay đổi hoặc sai sót.
- **Xóa** bản ghi khi xác định không cần giữ theo yêu cầu quản lý.

Các nhu cầu này xuất hiện dù bạn quản lý bằng sổ, Excel hay ứng dụng. Với dữ liệu trong PostgreSQL, chúng ta dùng các câu SQL để thực hiện; nhóm thao tác dữ liệu được giới thiệu trong bài gọi là **DML — Data Manipulation Language**. Cấu trúc bảng đã tạo bằng DDL vẫn được giữ nguyên khi thêm, sửa hoặc xóa dòng.

</details>

## 2. Từ bốn nhu cầu quản lý dữ liệu đến CRUD và SQL

<details>
<summary>Mở phần giải thích — CRUD và các lệnh SQL tương ứng</summary>

Bốn thao tác vừa nêu được gọi chung là **CRUD**, viết tắt của **Create — Read — Update — Delete**. CRUD là cách gọi các thao tác cơ bản, không phải một ngôn ngữ hay một câu lệnh SQL.

Khi xây dựng màn hình quản lý sản phẩm, các chức năng thêm mới, xem danh sách, chỉnh sửa và xóa có thể được thực hiện bằng các lệnh SQL tương ứng:

![Bốn thao tác CRUD trên cùng một bảng: INSERT, SELECT, UPDATE và DELETE](./images/dml-single-table-crud.svg)

| CRUD | Ý nghĩa | Chức năng của ứng dụng | Lệnh SQL tương ứng |
|---|---|---|---|
| **C — Create** | Tạo bản ghi mới | Thêm sản phẩm | `INSERT` |
| **R — Read** | Đọc dữ liệu | Xem danh sách hoặc tìm sản phẩm | `SELECT` |
| **U — Update** | Sửa dữ liệu đã có | Đổi giá hoặc tồn kho | `UPDATE` |
| **D — Delete** | Xóa bản ghi | Xóa một sản phẩm | `DELETE` |

**Mối liên hệ:** CRUD mô tả **muốn làm gì với dữ liệu**; SQL cung cấp câu lệnh để **thực hiện các thao tác đó trong hệ quản trị**. CRUD cũng xuất hiện ở các công nghệ khác, không chỉ SQL.

> **Dễ nhầm:** chữ C trong CRUD là tạo **bản ghi** bằng `INSERT`, không phải tạo **bảng** bằng `CREATE TABLE`. DDL chuẩn bị cấu trúc bảng; các thao tác CRUD làm việc với dữ liệu bên trong.

**Câu hỏi nhanh:** khi bấm “Thêm sản phẩm”, cần tạo một bảng mới hay thêm một dòng vào bảng sản phẩm đã có?

</details>

### Bản đồ các thành phần sẽ dùng

Không cần nhớ hết bảng này ngay; mỗi thành phần sẽ được giải thích trước khi chạy ví dụ.

| Nhu cầu | Thành phần SQL | Thuộc phần nào? |
|---|---|---|
| Thêm dòng vào bảng, truyền các giá trị | `INSERT INTO ... VALUES ...` | C — Create |
| Chọn cột cần đọc và bảng chứa dữ liệu | `SELECT ... FROM ...` | R — Read |
| Chỉ lấy hoặc tác động tới những dòng phù hợp | `WHERE` | Dùng trong `SELECT`, `UPDATE`, `DELETE` |
| Chỉ định cột và giá trị cần sửa | `UPDATE ... SET ...` | U — Update |
| Xóa dòng khỏi bảng | `DELETE FROM ...` | D — Delete |
| Sắp xếp kết quả | `ORDER BY` | Nhu cầu đọc bổ sung ở mục 8 |
| Lấy tối đa một số dòng | `LIMIT` | Nhu cầu đọc bổ sung ở mục 8 |
| Đặt tên cột kết quả | `AS` | Nhu cầu đọc bổ sung ở mục 8 |

**Phân biệt:** `INSERT`, `SELECT`, `UPDATE`, `DELETE` là bốn câu lệnh chính. `FROM`, `WHERE`, `ORDER BY`, `LIMIT` là các mệnh đề/thành phần đi trong câu lệnh, không chạy riêng lẻ. `AS` là từ khóa đặt tên hiển thị, không phải lệnh sửa cấu trúc bảng.

#### Hình dung tác động của các thành phần bổ sung

Bốn hình dưới dùng **dữ liệu mẫu ban đầu, trước UPDATE/DELETE**, để minh họa độc lập; chưa cần chạy SQL ở đây.

**WHERE — lọc dòng phù hợp:** trong `SELECT`, chỉ những dòng đáp ứng điều kiện xuất hiện trong kết quả; các dòng khác không bị xóa khỏi bảng.

![WHERE stock_quantity lớn hơn 0 giữ sản phẩm còn tồn trong kết quả, không xóa dữ liệu nguồn](./images/dml-where-filter.svg)

**ORDER BY — sắp xếp:** đổi thứ tự hiển thị, không lọc bớt dòng. `DESC` xếp giảm dần, `ASC` xếp tăng dần.

![ORDER BY giá giảm dần đổi thứ tự thành Túi, Áo, Mũ, Sổ, Bút và vẫn giữ đủ năm dòng](./images/dml-order-by-sort.svg)

**LIMIT — giới hạn số dòng:** lấy tối đa số dòng cần xem. Kết hợp với `ORDER BY` khi muốn lấy các dòng “cao nhất” hoặc “thấp nhất”.

![LIMIT 3 lấy ba dòng đầu của kết quả đã sắp xếp, không xóa các dòng khác khỏi bảng](./images/dml-limit-rows.svg)

**AS — đặt tên hiển thị:** đổi nhãn cột trong kết quả, không đổi tên cột gốc và không thay giá trị.

![AS đổi nhãn product_name thành ten_san_pham trong kết quả, giữ nguyên cột gốc và các giá trị](./images/dml-as-alias.svg)

**Mạch demo:** chuẩn bị bảng → C: thêm → R: đọc và lọc → U: sửa → D: xóa → mở rộng theo nhu cầu đọc dữ liệu.

## 3. Chuẩn bị một bảng thực hành riêng

Kiểm tra kết nối:

```sql
SELECT current_database(), current_user;
```

Kết quả cần là `dma_course` và `dma`. Tạo bảng mới:

```sql
CREATE TABLE public.dml_products (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    unit_price NUMERIC(12, 2) NOT NULL CHECK (unit_price >= 0),
    stock_quantity INTEGER NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    note TEXT
);
```

Dùng câu đọc đơn giản nhất để kiểm tra bảng: `SELECT` chỉ định dữ liệu muốn xem, `*` là tất cả các cột, `FROM` chỉ định bảng nguồn.

```sql
SELECT *
FROM public.dml_products;
```

Kết quả có **6 cột, 0 dòng**. Mỗi dòng sẽ là một sản phẩm; `product_id` duy nhất. Các cột bắt buộc có giá trị trừ `note`, được phép `NULL`. Tên hoặc nhóm sản phẩm có thể lặp giữa các dòng nếu mã khác nhau.

`public` là schema chứa bảng trong database đang kết nối. Bảng này là bảng thường, vẫn còn khi đóng DBeaver. Nếu tên bảng đã tồn tại, kiểm tra dữ liệu trước, không tự xóa hoặc chèn lại dữ liệu mẫu.

## 4. C — Create: thêm dòng bằng INSERT

**Nhu cầu:** cửa hàng có sản phẩm mới, cần thêm một dòng vào bảng đã tạo. Dùng `INSERT INTO` để chỉ định bảng đích và `VALUES` để truyền các giá trị.

### Thêm một dòng

```sql
INSERT INTO public.dml_products
    (product_id, product_name, category, unit_price, stock_quantity)
VALUES
    (1, 'Áo', 'Thời trang', 100000, 5);
```

Đọc theo thứ tự: **bảng đích → danh sách cột → giá trị tương ứng**. `note` không được chỉ định và không có mặc định nên nhận `NULL`.

### Thêm nhiều dòng

```sql
INSERT INTO public.dml_products
    (product_id, product_name, category, unit_price, stock_quantity, note)
VALUES
    (2, 'Túi', 'Thời trang', 150000, 0, 'Mẫu mới'),
    (3, 'Bút', 'Văn phòng phẩm', 10000, 10, NULL),
    (4, 'Sổ', 'Văn phòng phẩm', 30000, 8, 'Bìa cứng'),
    (5, 'Mũ', 'Thời trang', 80000, 3, NULL);
```

Mỗi cặp ngoặc là một dòng. Chuỗi dùng nháy đơn; `NULL` không đặt trong dấu nháy. Luôn ghi danh sách cột để tránh nhầm thứ tự giá trị.

Kiểm tra bằng câu đọc đã biết, chưa thêm sắp xếp hoặc điều kiện:

```sql
SELECT *
FROM public.dml_products;
```

Bảng dưới trình bày theo mã để đối chiếu; câu SQL chưa có sắp xếp nên thứ tự hiển thị thực tế có thể khác. Điều cần kiểm tra lúc này là **đủ và đúng 5 dòng**.

| product_id | product_name | category          | unit_price | stock_quantity | note       |
| ---------: | ------------ | ----------------- | ---------: | -------------: | ---------- |
|          1 | Áo          | Thời trang       |  100000.00 |              5 | NULL       |
|          2 | Túi         | Thời trang       |  150000.00 |              0 | Mẫu mới  |
|          3 | Bút         | Văn phòng phẩm |   10000.00 |             10 | NULL       |
|          4 | Sổ          | Văn phòng phẩm |   30000.00 |              8 | Bìa cứng |
|          5 | Mũ          | Thời trang       |   80000.00 |              3 | NULL       |

Bảng cần có **5 dòng** trước khi sang mục 5. Không chạy lại `INSERT` để xem kết quả; dùng `SELECT`. DBeaver có thể hiển thị `NULL` khác hình thức bảng mẫu, nhưng đó không phải chuỗi chữ `'NULL'`.

## 5. R — Read: đọc dữ liệu bằng SELECT

> **Thử nghĩ trước khi chạy:** muốn xem tên và giá sản phẩm, có cần lấy toàn bộ các cột không? Nếu chỉ quan tâm sản phẩm từ 80.000 đồng thì mô tả yêu cầu đó thế nào?

<details>
<summary>Mở phần giải thích và demo — đọc, chọn cột và lọc dòng</summary>

### Nhu cầu 1 — Xem tất cả dữ liệu

Đọc lại toàn bộ bảng bằng mẫu đã dùng:

```sql
SELECT *
FROM public.dml_products;
```

Kết quả vẫn có **6 cột, 5 dòng**. `SELECT` chỉ đọc, không làm thay đổi dữ liệu trong bảng.

### Nhu cầu 2 — Chỉ xem một số cột

Thay `*` bằng danh sách cột cần lấy, cách nhau bởi dấu phẩy:

```sql
SELECT product_id, product_name, unit_price, stock_quantity
FROM public.dml_products;
```

Kết quả còn **4 cột, vẫn 5 dòng**. Không lấy một cột trong query không có nghĩa là xóa cột đó khỏi bảng.

### Nhu cầu 3 — Chỉ xem những dòng phù hợp: WHERE

Thêm `WHERE` sau phần `FROM` để đặt điều kiện. Ở đây `>=` nghĩa là lớn hơn hoặc bằng:

```sql
SELECT product_id, product_name, unit_price, stock_quantity
FROM public.dml_products
WHERE unit_price >= 80000;
```

Kết quả có **3 sản phẩm: Áo, Túi, Mũ**, không yêu cầu thứ tự. Các dòng khác vẫn còn trong bảng, chỉ không xuất hiện trong kết quả này.

### Nhu cầu 4 — Đồng thời đáp ứng hai điều kiện: AND

Muốn giữ cả điều kiện **giá từ 80.000 đồng** và **tồn kho lớn hơn 0**, nối chúng bằng `AND`:

```sql
SELECT product_id, product_name, unit_price, stock_quantity
FROM public.dml_products
WHERE unit_price >= 80000 AND stock_quantity > 0;
```

Kết quả có **2 sản phẩm: Áo và Mũ**. Túi bị loại khỏi kết quả vì tồn kho bằng 0. Bảng nguồn vẫn có 5 dòng.

**Đọc câu SQL theo nhu cầu:** lấy bốn cột đã chọn → từ bảng sản phẩm → chỉ giữ dòng đủ giá và còn tồn. Đây là cách hiểu câu lệnh, không phải mô tả thứ tự xử lý vật lý của PostgreSQL.

Ngoài `AND`, `OR` dùng khi chỉ cần một điều kiện đúng. Khi kết hợp hai loại, dùng ngoặc cho rõ ý, ví dụ `(category = 'Thời trang' OR category = 'Văn phòng phẩm') AND stock_quantity > 0`.

Đến đây đã đủ để đọc và xác định dòng cần sửa/xóa. Các nhu cầu sắp xếp, giới hạn kết quả hoặc tính toán sẽ được giới thiệu riêng ở mục 8.

</details>

## 6. U — Update: sửa dòng bằng UPDATE

> **Thử nghĩ trước khi đọc tiếp:** muốn đổi giá của Áo, có nên lọc theo tên hay theo mã duy nhất? Điều gì xảy ra nếu quên điều kiện khi sửa?

<details>
<summary>Mở phần giải thích và demo — sửa đúng dòng, kiểm tra trước và sau</summary>

**Nhu cầu:** đổi giá và tồn kho của sản phẩm đã có, không thêm dòng mới. Dùng `UPDATE` chọn bảng, `SET` chỉ định giá trị mới, `WHERE` giới hạn dòng cần sửa.

![Quy trình an toàn: xem trước các dòng, kiểm tra phạm vi, thay đổi có điều kiện và xem lại kết quả](./images/dml-safe-update-delete.svg)

### Xem trước dòng sẽ sửa

```sql
SELECT product_id, product_name, unit_price, stock_quantity
FROM public.dml_products
WHERE product_id = 1;
```

Chỉ có **1 dòng**, Áo, giá `100000.00`, tồn `5`. Nếu kết quả không đúng, dừng lại để sửa điều kiện.

### Sửa giá và tồn kho

```sql
UPDATE public.dml_products
SET unit_price = 120000,
    stock_quantity = 7
WHERE product_id = 1;
```

Chạy lại câu `SELECT` xem trước: vẫn mã **1**, giá mới **120000.00**, tồn mới **7**. Bảng vẫn có 5 dòng, các sản phẩm khác không thay đổi.

`SET` chỉ định cột cần sửa; `WHERE` xác định dòng. Dùng dấu phẩy giữa các phép gán, không dùng `AND`. Không có `WHERE`, `UPDATE` có thể sửa tất cả các dòng — không thử thao tác đó trên dữ liệu thật.

</details>

## 7. D — Delete: xóa dòng bằng DELETE

**Nhu cầu:** bỏ một dòng khỏi bảng nhưng giữ nguyên cấu trúc. Dùng `DELETE FROM` chọn bảng và `WHERE` giới hạn dòng cần xóa.

Yêu cầu minh họa: xóa riêng sản phẩm mã **2** nếu tồn kho đang bằng **0**. Đây là giả định của demo, không phải quy tắc phải xóa mọi sản phẩm hết hàng.

### Xem trước dòng sẽ xóa

```sql
SELECT product_id, product_name, stock_quantity
FROM public.dml_products
WHERE product_id = 2 AND stock_quantity = 0;
```

Kết quả phải là **1 dòng Túi**. Sau đó chạy với **cùng điều kiện**:

```sql
DELETE FROM public.dml_products
WHERE product_id = 2 AND stock_quantity = 0;
```

### Kiểm tra kết quả cuối demo CRUD

```sql
SELECT product_id, product_name, unit_price, stock_quantity
FROM public.dml_products;
```

Đối chiếu theo mã, chưa yêu cầu thứ tự hiển thị:

| product_id | product_name | unit_price | stock_quantity |
| ---------: | ------------ | ---------: | -------------: |
|          1 | Áo          |  120000.00 |              7 |
|          3 | Bút         |   10000.00 |             10 |
|          4 | Sổ          |   30000.00 |              8 |
|          5 | Mũ          |   80000.00 |              3 |

Bảng vẫn còn, có **4 dòng**; mã 2 không còn. `DELETE` không xóa cột hoặc cấu trúc bảng như `DROP TABLE`. Không có `WHERE`, `DELETE` có thể xóa tất cả các dòng — đừng dùng cách này để “thử xem”.

Nếu câu sửa/xóa không tác động dòng nào, kiểm tra điều kiện và trạng thái dữ liệu; có thể đã chạy thao tác trước đó. Trên bảng demo chỉ có mình bạn thao tác, quy trình xem trước giúp kiểm tra phạm vi; với hệ thống nhiều người dùng còn cần biện pháp kiểm soát đồng thời sẽ học sau.

## 8. Các nhu cầu đọc dữ liệu bổ sung

CRUD đã giúp thêm, đọc, sửa và xóa dòng. Những thành phần dưới đây giúp câu `SELECT` đáp ứng các yêu cầu đọc cụ thể hơn, **không phải các thao tác CRUD mới**.

Các ví dụ ở mục này dùng **trạng thái sau khi hoàn thành CRUD**: 4 sản phẩm, Áo có giá 120.000 đồng và tồn 7, Túi đã bị xóa. Mỗi bước chỉ thêm một thành phần mới để dễ theo dõi.

### Muốn xem giá cao trước — ORDER BY

Thêm `ORDER BY` vào câu đọc. `DESC` là giảm dần; `ASC` là tăng dần và cũng là mặc định nếu không ghi chiều sắp xếp.

```sql
SELECT product_id, product_name, unit_price
FROM public.dml_products
ORDER BY unit_price DESC, product_id ASC;
```

Kết quả theo thứ tự **Áo → Mũ → Sổ → Bút**. Nếu giá bằng nhau, mã tăng dần giúp thứ tự ổn định. Không có `ORDER BY` thì không được đảm bảo thứ tự, dù đôi khi giao diện trông như đã sắp xếp.

### Muốn lấy tối đa 3 sản phẩm giá cao nhất — LIMIT

Giữ câu sắp xếp vừa có, chỉ thêm `LIMIT 3`:

```sql
SELECT product_id, product_name, unit_price
FROM public.dml_products
ORDER BY unit_price DESC, product_id ASC
LIMIT 3;
```

| product_id | product_name | unit_price |
|---:|---|---:|
| 1 | Áo | 120000.00 |
| 5 | Mũ | 80000.00 |
| 4 | Sổ | 30000.00 |

`LIMIT` lấy tối đa số dòng chỉ định, không xóa các dòng còn lại. Muốn “cao nhất” cần kết hợp với sắp xếp, không chỉ viết `LIMIT`.

### Muốn tính giá trị tồn kho và đặt tên cột kết quả — Biểu thức, AS

Biểu thức `unit_price * stock_quantity` nhân giá với tồn kho; `AS inventory_value` đặt tên cho cột kết quả tính toán:

```sql
SELECT product_name, unit_price, stock_quantity,
       unit_price * stock_quantity AS inventory_value
FROM public.dml_products
ORDER BY product_id;
```

Ví dụ Áo cho kết quả `120000 × 7 = 840000`. `inventory_value` là **giá trị tồn theo đơn giá**, không phải doanh thu. `AS` không thêm hoặc đổi tên cột thật trong bảng.

### Muốn tìm sản phẩm chưa có ghi chú — IS NULL

Giữ cấu trúc `SELECT ... FROM ... WHERE ...` đã biết, thay điều kiện bằng `note IS NULL`:

```sql
SELECT product_id, product_name, note
FROM public.dml_products
WHERE note IS NULL
ORDER BY product_id;
```

Kết quả gồm mã **1, 3, 5**. Dùng `IS NULL` / `IS NOT NULL`, không dùng `= NULL`. `NULL` khác chuỗi rỗng `''` và số `0`.

**Bản đồ nhu cầu → cú pháp:** chọn cột → `SELECT`; chọn bảng → `FROM`; lọc dòng → `WHERE`; sắp xếp → `ORDER BY`; giới hạn dòng → `LIMIT`. Chỉ ghép thêm thành phần khi yêu cầu cần tới, không phải query nào cũng phải có đủ tất cả.

## 9. Thực hành và tự kiểm tra

### Core — Bắt buộc

1. Chạy demo đúng thứ tự và đối chiếu kết quả ở từng mục. Lưu một ảnh bảng 5 dòng sau `INSERT` và một ảnh bảng 4 dòng sau `DELETE`.
2. Trên **trạng thái cuối demo**, viết query lấy sản phẩm có giá không quá 80.000 đồng và tồn kho lớn hơn 0. Chỉ hiển thị mã, tên, giá và tồn, sắp giá tăng dần rồi mã tăng dần.
3. Viết query tìm sản phẩm đã có ghi chú, không thay đổi dữ liệu.
4. Giải thích `WHERE` trong `SELECT` khác với `WHERE` trong `UPDATE`/`DELETE` ở kết quả tác động thế nào.

**Sản phẩm:** file `.sql` gồm demo và các query tự viết, kèm ảnh kiểm tra đã che thông tin riêng. Đạt khi trạng thái cuối đúng bảng mẫu, query đáp ứng điều kiện và không sửa/xóa ngoài phạm vi yêu cầu. Nộp theo quy định hiện hành nếu được yêu cầu.

### Stretch — Tùy chọn, vẫn chỉ một bảng

- Dùng `IN`, `BETWEEN` hoặc `ILIKE` viết thêm một query đọc dữ liệu và dự đoán kết quả trước khi chạy.
- Tìm hiểu tổng hợp trên một bảng: đếm sản phẩm và tính tổng tồn kho theo `category` bằng `COUNT`, `SUM`, `GROUP BY`. Chạy trên trạng thái cuối demo; tổng tồn kho không phải doanh thu.
- Đọc cách dùng `RETURNING` để xem dòng vừa được sửa/xóa trong PostgreSQL. Chỉ thử trên bảng demo và kiểm tra lại dữ liệu sau thao tác.

### Khi gặp lỗi hoặc muốn làm lại

- **Trùng khóa chính:** có thể đã chạy lại `INSERT`; xem dữ liệu trước, không đổi mã ngẫu nhiên để chèn trùng nội dung.
- **Không tìm thấy bảng:** kiểm tra đúng database, schema và đã chạy bước chuẩn bị chưa. Không dùng bảng `ddl_products` của bài trước thay thế.
- **Câu lệnh chạy nhưng bảng đang mở chưa đổi:** chạy `SELECT` lại hoặc Refresh phần dữ liệu; đừng gửi lại `INSERT` chỉ để làm mới giao diện.
- **Sửa/xóa sai phạm vi:** dừng, không tiếp tục chạy bù bằng các lệnh chưa kiểm tra. Thông báo thành công không có nghĩa là điều kiện nghiệp vụ đã đúng.

Giữ bảng để làm bài tập. **Chỉ khi hoàn thành và muốn tạo lại dữ liệu mẫu**, kiểm tra đúng bảng rồi dọn bằng:

```sql
DROP TABLE public.dml_products;
```

Sau đó chạy lại từ mục 3. Không xóa database, không dọn bảng khác.

**Chốt bài:** thao tác đúng không chỉ là câu SQL chạy được, mà còn là **đúng bảng, đúng dòng, đúng giá trị và có kiểm tra kết quả**.

## 10. Cheat sheet — DML trên một bảng

Các ví dụ tra cứu độc lập, giả định bảng `public.dml_products` đã có. Không chạy cả bảng như script; thao tác ghi có thể làm khác trạng thái demo. Link `/current/` là tài liệu PostgreSQL bản ổn định hiện hành, có thể chọn phiên bản tương ứng trên trang tài liệu.

### Thêm, đọc, sửa, xóa

| Thao tác       | Mô tả                                           | Ví dụ PostgreSQL                                                                                                                     | Tài liệu chính thức                                                          |
| --------------- | ------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------- |
| Thêm dòng     | Ghi rõ cột và giá trị                        | `INSERT INTO public.dml_products (product_id, product_name, category, unit_price) VALUES (6, 'Thước', 'Văn phòng phẩm', 5000);` | [INSERT](https://www.postgresql.org/docs/current/sql-insert.html)                 |
| Đọc mọi cột | Quan sát nhanh bảng                             | `SELECT * FROM public.dml_products ORDER BY product_id;`                                                                             | [SELECT](https://www.postgresql.org/docs/current/sql-select.html)                 |
| Chọn cột      | Chỉ lấy thông tin cần dùng                   | `SELECT product_name, unit_price FROM public.dml_products ORDER BY product_id;`                                                      | [Select lists](https://www.postgresql.org/docs/current/queries-select-lists.html) |
| Sửa một dòng | Kiểm tra bằng SELECT cùng điều kiện trước | `UPDATE public.dml_products SET unit_price = 50000 WHERE product_id = 6;`                                                            | [UPDATE](https://www.postgresql.org/docs/current/sql-update.html)                 |
| Xóa một dòng | Bảng vẫn tồn tại                              | `DELETE FROM public.dml_products WHERE product_id = 6;`                                                                              | [DELETE](https://www.postgresql.org/docs/current/sql-delete.html)                 |

### Lọc và trình bày kết quả

| Nhu cầu                      | Mô tả                                                              | Ví dụ PostgreSQL                                                                                                               | Tài liệu chính thức                                                                                                                  |
| ----------------------------- | -------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------- |
| Hai điều kiện cùng đúng | Dùng `AND`                                                        | `SELECT * FROM public.dml_products WHERE unit_price >= 80000 AND stock_quantity > 0;`                                          | [Logical operators](https://www.postgresql.org/docs/current/functions-logical.html)                                                       |
| Một trong hai điều kiện   | Dùng ngoặc khi kết hợp `OR` và `AND`                        | `SELECT * FROM public.dml_products WHERE (category = 'Thời trang' OR category = 'Văn phòng phẩm') AND stock_quantity > 0;` | [Logical operators](https://www.postgresql.org/docs/current/functions-logical.html)                                                       |
| Thuộc danh sách             | Dùng `IN`                                                         | `SELECT * FROM public.dml_products WHERE product_id IN (1, 3, 5);`                                                             | [Comparisons](https://www.postgresql.org/docs/current/functions-comparisons.html)                                                         |
| Nằm trong khoảng            | `BETWEEN` gồm cả hai đầu mút                                  | `SELECT * FROM public.dml_products WHERE unit_price BETWEEN 10000 AND 80000;`                                                  | [Comparison predicates](https://www.postgresql.org/docs/current/functions-comparison.html)                                                |
| Tìm chuỗi                   | `ILIKE` không phân biệt hoa/thường; `%` là chuỗi bất kỳ | `SELECT * FROM public.dml_products WHERE product_name ILIKE '%túi%';`                                                         | [Pattern matching](https://www.postgresql.org/docs/current/functions-matching.html)                                                       |
| Chưa có giá trị           | Không dùng `= NULL`                                              | `SELECT * FROM public.dml_products WHERE note IS NULL;`                                                                        | [Comparison predicates](https://www.postgresql.org/docs/current/functions-comparison.html)                                                |
| Có giá trị                 | Khác NULL, nhưng vẫn có thể là chuỗi rỗng                    | `SELECT * FROM public.dml_products WHERE note IS NOT NULL;`                                                                    | [Comparison predicates](https://www.postgresql.org/docs/current/functions-comparison.html)                                                |
| Danh sách không lặp        | `DISTINCT` loại các dòng kết quả trùng nhau                  | `SELECT DISTINCT category FROM public.dml_products ORDER BY category;`                                                         | [Select lists](https://www.postgresql.org/docs/current/queries-select-lists.html)                                                         |
| Lấy giá cao nhất trước   | Sắp xếp rồi lấy tối đa 3 dòng                                 | `SELECT * FROM public.dml_products ORDER BY unit_price DESC, product_id ASC LIMIT 3;`                                          | [Sorting](https://www.postgresql.org/docs/current/queries-order.html), [LIMIT](https://www.postgresql.org/docs/current/queries-limit.html) |

Những ví dụ không có `ORDER BY` chỉ minh họa điều kiện lọc, không đảm bảo thứ tự dòng. Trên trạng thái cuối demo, query tìm Túi có thể trả **0 dòng** vì sản phẩm đó đã bị xóa.

**Đọc thêm, chưa bắt buộc:** [Aggregate functions](https://www.postgresql.org/docs/current/functions-aggregate.html) và [GROUP BY](https://www.postgresql.org/docs/current/queries-table-expressions.html#QUERIES-GROUP). Chưa cần subquery, upsert hoặc thao tác nhiều bảng trong bài này.
