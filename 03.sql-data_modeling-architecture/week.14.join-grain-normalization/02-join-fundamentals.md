# 02 — JOIN cơ bản: nối bảng bằng khóa

**Mục tiêu:** đọc quan hệ 1–nhiều, viết điều kiện `ON`, chọn `INNER JOIN`, `LEFT JOIN` hoặc `RIGHT JOIN`, và giải thích mỗi dòng trong kết quả đại diện cho gì.

## Mở đầu: đưa danh sách sản phẩm còn hàng lên website

Cửa hàng đang làm trang giới thiệu các sản phẩm còn hàng trong nhóm **Thời trang**. Tên nhóm khá chung; cửa hàng muốn hiển thị thêm mô tả **“Quần áo và phụ kiện”** bên cạnh mỗi sản phẩm.

Ở Tuần 13, ta dùng `WHERE` trên bảng sản phẩm để lọc hàng còn tồn. Với nhóm *Thời trang*, ta muốn thấy **Áo — tồn 5** và **Mũ — tồn 3**, không thấy Túi vì đã hết hàng. Trong cấu trúc Tuần 14, bảng sản phẩm lưu **mã danh mục** `category_id`; tên *Thời trang* nằm ở bảng danh mục.

Danh sách đã đúng sản phẩm, nhưng còn thiếu **mô tả danh mục**. Chỉ thêm `category_description` vào `SELECT` không giải quyết được: bảng sản phẩm không có cột đó. Mô tả được lưu ở bảng danh mục.

**Câu hỏi:** Làm sao hiển thị mô tả danh mục bên cạnh từng sản phẩm trong cùng một kết quả?

## 1. Khóa chính (PK) và khóa ngoại (FK)

Cả Áo và Mũ đều lưu `category_id = 1`. Vì sao mã `1` chỉ trỏ đến **một** dòng danh mục *Thời trang*? Hãy nhìn vào vai trò của các khóa:

| Khóa | Dùng để làm gì? | Ví dụ trong bài |
|---|---|---|
| **Khóa chính (`PRIMARY KEY`, PK)** | Định danh một dòng trong chính bảng đó. Giá trị khóa chính không trùng và không `NULL`. | `dml_products.product_id` định danh sản phẩm; `product_categories.category_id` định danh danh mục. Mã danh mục `1` chỉ có một dòng ở bảng danh mục. |
| **Khóa ngoại (`FOREIGN KEY`, FK)** | Bảo đảm giá trị được điền có dòng tương ứng ở bảng được tham chiếu. Nhiều dòng có thể cùng tham chiếu một dòng. | `dml_products.category_id` tham chiếu `product_categories.category_id`. Áo và Mũ đều có thể lưu `1`, nhưng PostgreSQL không cho lưu `99` nếu danh mục mã `99` không tồn tại. |

![Sơ đồ hai bảng: mũi tên chỉ từ dml_products.category_id (FK) sang product_categories.category_id (PK). product_id là PK riêng của bảng sản phẩm.](./images/product-pk-fk-table-link.svg)

Bài 01 **đã khai báo FK**. `category_id` của sản phẩm có thể là `NULL` khi chưa phân loại; `NULL` không phải là mã của một danh mục. Khi đã điền mã, mã đó phải tồn tại trong bảng danh mục.

![PK chỉ cho phép một dòng danh mục mã 1. Áo và Mũ có thể cùng tham chiếu mã 1. PostgreSQL từ chối mã 99 nếu không có danh mục tương ứng.](./images/product-primary-foreign-keys.svg)

**Điểm cần nhớ:** `category_id` có thể lặp ở bảng sản phẩm, nhưng không lặp ở bảng danh mục. Nếu đổi tên *Thời trang*, chỉ sửa `category_name` ở bảng danh mục; các sản phẩm vẫn trỏ đến mã `1`.

## 2. JOIN: ghép dòng từ hai bảng

`JOIN` ghép các dòng từ hai bảng trong một truy vấn. Kết quả có thể hiển thị cột từ cả hai bảng mà **không gộp hay sửa hai bảng gốc**.

- **Bảng** cung cấp các dòng nguồn. `FROM` chỉ bảng bắt đầu; `JOIN` chỉ bảng ghép vào.
- **Khóa** giúp xác định dòng nào có liên quan. Chẳng hạn, nếu một cột tham chiếu khóa chính, mỗi giá trị khớp với tối đa một dòng ở bảng được tham chiếu.
- **`ON`** ghi điều kiện để SQL quyết định hai dòng có ghép được hay không. Chỉ vì hai cột cùng tên không có nghĩa là SQL tự ghép chúng. Trong ví dụ này, FK bảo vệ dữ liệu khi ghi; `ON` nói rõ dùng cặp cột PK–FK nào khi đọc. Có FK không đồng nghĩa SQL tự điền điều kiện ghép.

### Ví dụ: lấy mô tả Thời trang cho Áo và Mũ

Thử ghép bằng tay: đọc `category_id` của **Áo** thấy mã `1`, rồi tìm dòng có mã `1` trong bảng danh mục. Dòng đó có tên *Thời trang* và mô tả *Quần áo và phụ kiện*. Làm tương tự với **Mũ**, ta tìm được **cùng một dòng danh mục**. Hai sản phẩm không bị gộp thành một dòng; mỗi dòng sản phẩm được ghép riêng.

![Áo và Mũ cùng có category_id bằng 1. Cả hai ghép với danh mục mã 1, Thời trang. Hai dòng kết quả cùng hiển thị mô tả Quần áo và phụ kiện.](./images/join-product-category.svg)

Chạy ví dụ này trên [dữ liệu sản phẩm và danh mục của Bài 01](./01-setup-week-14.md). `p` và `c` là tên viết tắt của hai bảng trong truy vấn:

```sql
SELECT p.product_name, p.stock_quantity, c.category_description
FROM public.dml_products AS p
INNER JOIN public.product_categories AS c
    ON p.category_id = c.category_id
WHERE c.category_name = 'Thời trang'
  AND p.stock_quantity > 0
ORDER BY p.product_id;
```

> **Đọc bằng lời:** Bắt đầu **từ bảng sản phẩm** (`FROM`). Với mỗi sản phẩm, **ghép với bảng danh mục** (`INNER JOIN`) **khi mã danh mục ở hai bảng giống nhau** (`ON`). Sau đó **chỉ giữ sản phẩm thuộc Thời trang và còn hàng** (`WHERE`). Từ các dòng còn lại, **lấy tên sản phẩm, số lượng tồn và mô tả danh mục** (`SELECT`), rồi **sắp theo mã sản phẩm từ nhỏ đến lớn** (`ORDER BY`).

### Đọc truy vấn theo từng bước

Dù `SELECT` được viết đầu tiên, để hiểu truy vấn này hãy bắt đầu từ `FROM`: xác định dữ liệu nguồn, rồi xem cách ghép, lọc và hiển thị.

| Bước | Câu SQL làm gì? | Kết quả trong ví dụ |
|---|---|---|
| **1. `FROM` — Lấy dữ liệu nguồn** | Đọc bảng `dml_products`, gọi tắt là `p`. | Bắt đầu với 5 sản phẩm. |
| **2. `INNER JOIN` và `ON` — Ghép danh mục** | Ghép với bảng `product_categories` (gọi tắt là `c`) khi `p.category_id = c.category_id`. Chỉ giữ các cặp khớp. | Áo, Túi và Mũ đều ghép được với cùng dòng *Thời trang*. |
| **3. `WHERE` — Lọc dòng** | Lọc theo tên danh mục `c.category_name` và tồn kho `p.stock_quantity`: chỉ giữ *Thời trang* còn hàng. | Chỉ còn Áo và Mũ. Túi **ghép được**, nhưng bị lọc vì tồn kho bằng `0`. |
| **4. `SELECT` — Chọn cột hiển thị** | Lấy tên và tồn kho từ `p`; lấy mô tả danh mục từ `c`. | Mỗi dòng có đủ 3 cột website cần. |
| **5. `ORDER BY` — Sắp xếp** | Sắp theo mã sản phẩm tăng dần. | Áo (mã `1`) đứng trước Mũ (mã `5`), dù cột mã không được hiển thị. |

**Điểm cần nhớ:** `ON` trả lời **“hai dòng nào ghép được?”**; `WHERE` trả lời **“sau khi ghép, dòng nào được giữ lại?”**

Kết quả còn **Áo (tồn 5)** và **Mũ (tồn 3)**. Mô tả *Quần áo và phụ kiện* xuất hiện hai lần trong kết quả, nhưng chỉ lưu một lần trong bảng danh mục.

## 3. Các loại JOIN chính: INNER, LEFT và RIGHT

Cùng một điều kiện `ON`, các loại JOIN khác nhau ở câu hỏi: **nếu một dòng không tìm được dòng phù hợp ở bảng kia, có giữ nó không?** Trong các ví dụ dưới đây, `product_categories` là **bảng trái** (sau `FROM`) và `dml_products` là **bảng phải** (sau `JOIN`). Riêng `CROSS JOIN` ghép mọi cặp, nên không có điều kiện `ON`.

**Cách đọc hình:** cả năm hình dùng cùng một bộ minh họa nhỏ gồm 2 danh mục và 3 sản phẩm. *Gia dụng* không có sản phẩm; *Đèn* chưa được phân loại (giá trị `category_id` là `NULL`), nên không có mã để ghép. Trong bốn sơ đồ Venn, vùng tô cho biết phía khớp hoặc không khớp nào được giữ, **không phải số dòng kết quả**. Ví dụ, mã `1` chỉ xuất hiện một lần trong vùng giao nhưng ghép thành hai dòng: Áo và Mũ. Hình `CROSS JOIN` dùng đường nối để biểu diễn từng cặp dòng. **Đèn chỉ có trong hình**, không được chèn vào database học tập. Các số dòng bên cạnh câu SQL dùng dữ liệu thật của Bài 01, gồm 3 danh mục và 5 sản phẩm.

### 3.1. `INNER JOIN` — chỉ giữ các cặp khớp (Core)

Dùng khi chỉ muốn thấy những sản phẩm có danh mục tương ứng. Trong hình, Áo và Mũ ghép được với *Thời trang*. *Gia dụng* và Đèn đều không có dòng khớp ở phía đối diện nên không xuất hiện.

![INNER JOIN giữ hai cặp Thời trang–Áo và Thời trang–Mũ; không có Gia dụng hoặc Đèn.](./images/join-type-inner.svg)

```sql
SELECT c.category_name, p.product_name
FROM public.product_categories AS c
INNER JOIN public.dml_products AS p ON p.category_id = c.category_id
ORDER BY c.category_name, p.product_id;
```

Dữ liệu Bài 01 trả **5 dòng** vì cả 5 sản phẩm đều có danh mục khớp. Không có dòng nào cho *Gia dụng*.

### 3.2. `LEFT JOIN` — giữ mọi dòng bảng trái (Core)

Dùng khi cần liệt kê **tất cả danh mục**, kể cả danh mục chưa có sản phẩm. Với dòng trái không khớp, các cột lấy từ bảng phải nhận `NULL`.

![LEFT JOIN giữ hai cặp khớp và thêm dòng Gia dụng có sản phẩm là NULL.](./images/join-type-left.svg)

```sql
SELECT c.category_name, p.product_name
FROM public.product_categories AS c
LEFT JOIN public.dml_products AS p ON p.category_id = c.category_id
ORDER BY c.category_name, p.product_id;
```

Dữ liệu Bài 01 trả **6 dòng**: 5 sản phẩm và 1 dòng *Gia dụng* có `product_name = NULL`. Giữ mọi danh mục **không** có nghĩa mỗi danh mục chỉ xuất hiện một lần: nếu danh mục có ba sản phẩm khớp, nó xuất hiện trong ba dòng kết quả.

### 3.3. `RIGHT JOIN` — giữ mọi dòng bảng phải (Core)

Khi cần giữ tất cả sản phẩm, `RIGHT JOIN` giữ cả sản phẩm chưa có danh mục khớp. Khi đó, các cột lấy từ bảng trái nhận `NULL`. Có thể viết lại bằng `LEFT JOIN` nếu đổi vị trí hai bảng.

![RIGHT JOIN giữ hai cặp khớp và thêm dòng Đèn có danh mục phía trái là NULL.](./images/join-type-right.svg)

```sql
SELECT c.category_name, p.product_name
FROM public.product_categories AS c
RIGHT JOIN public.dml_products AS p ON p.category_id = c.category_id
ORDER BY c.category_name, p.product_id;
```

Dữ liệu Bài 01 trả **5 dòng**: giống `INNER JOIN` vì tất cả sản phẩm đều có danh mục. Dòng Đèn trong hình cho thấy trường hợp hai loại khác nhau.

## 4. Thực hành nhanh

Dùng dữ liệu Bài 01. Điền các chỗ `___` trong từng truy vấn, dự đoán kết quả rồi chạy để đối chiếu.

### Câu 1 — Lên danh sách sản phẩm còn hàng

Website cần tên, số lượng tồn và mô tả danh mục của các sản phẩm **còn hàng và có danh mục khớp**. Điền loại JOIN, điều kiện ghép và điều kiện lọc tồn kho.

| Chi tiết trong đề | Chỗ trống trong SQL | Cần điền |
|---|---|---|
| Chỉ lấy sản phẩm có danh mục khớp | (1) Loại JOIN | `___` |
| Lấy mô tả đúng danh mục của từng sản phẩm | (2) Điều kiện sau `ON` | `___` |
| Chỉ lấy sản phẩm còn hàng | (3) Điều kiện sau `WHERE` | `___` |

```sql
SELECT p.product_name, p.stock_quantity, c.category_description
FROM public.dml_products AS p
___ /* (1) */ public.product_categories AS c
    ON ___ /* (2) */
WHERE ___ /* (3) */
ORDER BY p.product_id;
```

<details>
<summary>Mở đáp án và giải thích câu 1</summary>

| Cụm từ trong đề | Điền vào chỗ trống | Vì sao? |
|---|---|---|
| “Có danh mục khớp” | `INNER JOIN` | Chỉ giữ sản phẩm có dòng danh mục tương ứng. |
| “Mô tả danh mục của các sản phẩm” | `p.category_id = c.category_id` | Dùng mã danh mục trên sản phẩm để tìm đúng dòng mô tả. Từ khóa `ON` đã có trong khung. |
| “Còn hàng” | `p.stock_quantity > 0` | Chỉ giữ sản phẩm có tồn kho lớn hơn 0. Từ khóa `WHERE` đã có trong khung. |

```sql
SELECT p.product_name, p.stock_quantity, c.category_description
FROM public.dml_products AS p
INNER JOIN public.product_categories AS c
    ON p.category_id = c.category_id
WHERE p.stock_quantity > 0
ORDER BY p.product_id;
```

**Đối chiếu:** 4 dòng — Áo, Bút, Sổ, Mũ. Túi ghép được với *Thời trang* nhưng bị lọc vì tồn kho bằng 0.

</details>

### Câu 2 — Tìm danh mục chưa có sản phẩm

Cửa hàng muốn biết danh mục nào **chưa có sản phẩm nào**, không phải danh mục có sản phẩm đã hết hàng. Giữ danh mục ở bảng trái, rồi lọc các dòng không ghép được với sản phẩm.

| Chi tiết trong đề | Chỗ trống trong SQL | Cần điền |
|---|---|---|
| Xét cả danh mục chưa có sản phẩm; danh mục nằm bên trái | (1) Loại JOIN | `___` |
| Chỉ giữ dòng không có sản phẩm khớp | (2) Phần sau `p.product_id` trong `WHERE` | `___` |

```sql
SELECT c.category_name
FROM public.product_categories AS c
___ /* (1) */ public.dml_products AS p
    ON p.category_id = c.category_id
WHERE p.product_id ___ /* (2) */
ORDER BY c.category_name;
```

<details>
<summary>Mở đáp án và giải thích câu 2</summary>

| Cụm từ trong đề | Điền vào chỗ trống | Vì sao? |
|---|---|---|
| “Giữ danh mục ở bảng trái”, kể cả danh mục chưa có sản phẩm | `LEFT JOIN` | Giữ danh mục không ghép được để có thể tìm nó ở bước lọc sau đó. `INNER JOIN` sẽ loại dòng này ngay khi ghép. |
| “Lọc các dòng không ghép được với sản phẩm” | `IS NULL` | `p.product_id` là PK nên một dòng sản phẩm thật luôn có mã. Sau `LEFT JOIN`, mã này là `NULL` khi không có dòng sản phẩm khớp. |

```sql
SELECT c.category_name
FROM public.product_categories AS c
LEFT JOIN public.dml_products AS p
    ON p.category_id = c.category_id
WHERE p.product_id IS NULL
ORDER BY c.category_name;
```

**Đối chiếu:** chỉ có *Gia dụng*. Không dùng `stock_quantity = 0`: điều kiện đó tìm sản phẩm có tồn kho bằng 0, không tìm danh mục chưa có sản phẩm.

</details>

### Câu 3 — Kiểm kê toàn bộ sản phẩm

Báo cáo phải hiển thị **mọi sản phẩm**, kể cả nếu sau này có sản phẩm chưa được phân loại. Giữ thứ tự hai bảng như trong khung: danh mục ở trái, sản phẩm ở phải. Điền loại JOIN và điều kiện ghép.

| Chi tiết trong đề | Chỗ trống trong SQL | Cần điền |
|---|---|---|
| Giữ mọi sản phẩm kể cả khi chưa khớp; sản phẩm nằm bên phải | (1) Loại JOIN | `___` |
| Khi có danh mục khớp, lấy đúng mô tả của danh mục đó | (2) Từ khóa và điều kiện ghép | `___` |

```sql
SELECT p.product_id, p.product_name, c.category_description
FROM public.product_categories AS c
___ /* (1) */ public.dml_products AS p
    ___ /* (2) */
ORDER BY p.product_id;
```

<details>
<summary>Mở đáp án và giải thích câu 3</summary>

| Cụm từ trong đề | Điền vào chỗ trống | Vì sao? |
|---|---|---|
| “Mọi sản phẩm”, kể cả khi chưa khớp danh mục; sản phẩm nằm ở bên phải | `RIGHT JOIN` | Giữ tất cả dòng bên phải, dù bảng bên trái không có danh mục tương ứng. |
| “Khi có danh mục khớp, lấy đúng mô tả” | `ON p.category_id = c.category_id` | Ghép khi mã danh mục giống nhau. `ON` quyết định dòng nào khớp; `RIGHT JOIN` vẫn giữ sản phẩm chưa có mã. |

```sql
SELECT p.product_id, p.product_name, c.category_description
FROM public.product_categories AS c
RIGHT JOIN public.dml_products AS p
    ON p.category_id = c.category_id
ORDER BY p.product_id;
```

**Đối chiếu:** có đủ 5 sản phẩm. Với dữ liệu hiện tại, `INNER JOIN` tình cờ cũng trả 5 dòng vì mọi sản phẩm đều khớp. Chọn loại JOIN theo **yêu cầu giữ mọi sản phẩm**, không chỉ theo số dòng của bộ mẫu.

</details>

## 5. Chốt bài: Một dòng kết quả đại diện cho gì?

Quay lại truy vấn `LEFT JOIN` ở mục 3.2: bảng danh mục chỉ có **một** dòng *Thời trang*, nhưng kết quả có **ba** dòng *Thời trang*. Vì sao? Cùng một danh mục ghép với ba sản phẩm khác nhau: Áo, Túi và Mũ. Đây không phải ba dòng dữ liệu bị nhập trùng. *Gia dụng* thì có một dòng riêng với sản phẩm `NULL`, vì không có sản phẩm nào khớp.

**Grain** là mức chi tiết của một bảng hoặc kết quả, nói đơn giản là **“Một dòng đại diện cho gì?”** Trong kết quả này, một dòng là **một sản phẩm trong danh mục**, hoặc **một danh mục chưa có sản phẩm** do `LEFT JOIN` giữ lại.

**Tự kiểm tra:** truy vấn ở mục 3.2 phù hợp nếu muốn liệt kê sản phẩm theo danh mục. Nhưng nếu đề bài yêu cầu **mỗi danh mục đúng một dòng**, vì sao kết quả đó chưa đạt? Hãy trả lời bằng lời trước khi nghĩ đến cách sửa câu SQL.

## 6. Mở rộng (Stretch)

### 6.1. `FULL OUTER JOIN` — giữ dòng không khớp ở cả hai phía

Dùng để đối chiếu hai nguồn khi muốn thấy cả dòng khớp lẫn dòng thiếu đối ứng ở **bất kỳ phía nào**. Các cột ở phía không có dòng khớp nhận `NULL`.

![FULL OUTER JOIN giữ hai cặp khớp, thêm Gia dụng không có sản phẩm và Đèn không có danh mục.](./images/join-type-full.svg)

```sql
SELECT c.category_name, p.product_name
FROM public.product_categories AS c
FULL OUTER JOIN public.dml_products AS p ON p.category_id = c.category_id
ORDER BY c.category_name, p.product_id;
```

Dữ liệu Bài 01 trả **6 dòng**: giống `LEFT JOIN` vì chỉ có danh mục không khớp, không có sản phẩm thiếu danh mục.

### 6.2. `CROSS JOIN` — ghép mọi cặp dòng

Mỗi dòng trái ghép với **mọi** dòng phải, bất kể danh mục có khớp hay không. Hữu ích khi cần liệt kê tất cả tổ hợp, chẳng hạn mọi cặp màu–kích cỡ. Không dùng cách này để tìm danh mục thật của sản phẩm.

![CROSS JOIN ghép mỗi danh mục với cả Áo, Mũ và Đèn, tạo sáu cặp từ hai danh mục và ba sản phẩm.](./images/join-type-cross.svg)

```sql
SELECT c.category_name, p.product_name
FROM public.product_categories AS c
CROSS JOIN public.dml_products AS p
ORDER BY c.category_name, p.product_id;
```

Dữ liệu Bài 01 trả **3 × 5 = 15 dòng**. Số dòng tăng theo phép nhân, không phải phép cộng.
