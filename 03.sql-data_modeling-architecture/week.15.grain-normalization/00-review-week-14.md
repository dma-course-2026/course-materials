# 00 — Ôn tập Tuần 14: JOIN hai bảng

## Dữ liệu dùng chung

![Sơ đồ ER: dml_products.category_id là khóa ngoại tham chiếu product_categories.category_id. Một danh mục có thể có nhiều sản phẩm; một sản phẩm có thể chưa có danh mục.](./images/review-product-category-er.svg)

**`dml_products` — Sản phẩm**

| `product_id` | `product_name` | `category_id` |
|---:|---|---:|
| 1 | Áo | 1 |
| 2 | Túi | 1 |
| 3 | Bút | 2 |
| 4 | Sổ | 2 |
| 5 | Mũ | 1 |

**`product_categories` — Danh mục**

| `category_id` | `category_name` |
|---:|---|
| 1 | Thời trang |
| 2 | Văn phòng phẩm |
| 3 | Gia dụng |

## Câu 1 — Nối bằng cột nào?

Cửa hàng muốn hiển thị tên sản phẩm kèm tên danh mục. Điền điều kiện còn thiếu:

```sql
SELECT p.product_name, c.category_name
FROM dml_products AS p
INNER JOIN product_categories AS c
    ON ___;
```

- **A.** `p.product_id = c.category_id`
- **B.** `p.category_id = c.category_id`
- **C.** `p.category_id = p.product_id`

<details>
<summary>Gợi ý câu 1</summary>

**Đáp án: B.** `p.category_id` là khóa ngoại trỏ đến khóa chính `c.category_id`. Ví dụ, Bút có `product_id = 3` nhưng `category_id = 2`, nên thuộc *Văn phòng phẩm*, không phải *Gia dụng*.

![Bút có mã danh mục 2, khớp với Văn phòng phẩm qua category_id.](./images/review-join-q1-match.svg)

</details>

## Câu 2 — `LEFT JOIN` giữ dòng nào?

```sql
SELECT c.category_name, p.product_name
FROM product_categories AS c
LEFT JOIN dml_products AS p
    ON c.category_id = p.category_id;
```

Truy vấn trả bao nhiêu dòng và hiển thị *Gia dụng* thế nào?

- **A.** 5 dòng; không có *Gia dụng*.
- **B.** 3 dòng; mỗi danh mục chỉ xuất hiện một lần.
- **C.** 6 dòng; *Gia dụng* có `product_name` là `NULL`.

<details>
<summary>Gợi ý câu 2</summary>

**Đáp án: C.** *Thời trang* khớp 3 dòng, *Văn phòng phẩm* khớp 2 dòng, còn *Gia dụng* không có sản phẩm nhưng vẫn được giữ vì nằm bên trái. Tổng cộng **6 dòng**.

![LEFT JOIN tạo 3 dòng cho Thời trang, 2 dòng cho Văn phòng phẩm và 1 dòng cho Gia dụng với tên sản phẩm là NULL.](./images/review-join-q2-left.svg)

</details>

## Câu 3 — Đổi chỗ hai bảng thì chọn JOIN nào?

Vẫn cần giữ **mọi danh mục**, kể cả *Gia dụng*. Lần này, bảng danh mục nằm bên phải:

```sql
SELECT c.category_name, p.product_name
FROM dml_products AS p
___ product_categories AS c
    ON p.category_id = c.category_id;
```

- **A.** `RIGHT JOIN`
- **B.** `INNER JOIN`
- **C.** `LEFT JOIN`

<details>
<summary>Gợi ý câu 3</summary>

**Đáp án: A.** `RIGHT JOIN` giữ mọi dòng của bảng bên phải, ở đây là `product_categories`. Đổi chỗ hai bảng và đổi `LEFT JOIN` thành `RIGHT JOIN` vẫn cho cùng các dòng kết quả như ở câu 2.

![Đổi danh mục từ trái sang phải và dùng RIGHT JOIN vẫn giữ Gia dụng; cả hai truy vấn có cùng 6 dòng kết quả.](./images/review-join-q3-right.svg)

</details>

## Câu 4 — Tìm danh mục chưa có sản phẩm

Cửa hàng muốn tìm các danh mục **chưa có sản phẩm nào**. Giữ nguyên `LEFT JOIN` ở câu 2. Điền điều kiện để chỉ giữ những danh mục không khớp với sản phẩm:

```sql
SELECT c.category_name
FROM product_categories AS c
LEFT JOIN dml_products AS p
    ON c.category_id = p.category_id
WHERE ___;
```

- **A.** `c.category_id IS NULL`
- **B.** `p.product_id IS NULL`
- **C.** `p.product_id IS NOT NULL`

<details>
<summary>Gợi ý câu 4</summary>

**Đáp án: B.** Kết quả chỉ có **Gia dụng**. `LEFT JOIN` giữ dòng danh mục đó dù không tìm được sản phẩm khớp, nên `p.product_id` nhận `NULL`. Mã danh mục `c.category_id` vẫn có giá trị.

![Sau LEFT JOIN có 6 dòng. Lọc theo p.product_id IS NULL chỉ còn một dòng Gia dụng.](./images/review-join-q4-is-null.svg)

</details>

## Tóm tắt nhanh kiến thức Tuần 14

- **PK và FK:** Khóa chính (PK) định danh duy nhất một dòng. Khóa ngoại (FK) tham chiếu sang khóa của bảng liên quan. Trong ví dụ, `dml_products.category_id` tham chiếu `product_categories.category_id`.
- **Điều kiện `ON`:** Xác định hai dòng nào khớp. Nối theo ý nghĩa của cột, không chỉ vì hai cột có cùng kiểu dữ liệu hoặc tình cờ có giá trị giống nhau.

| Loại JOIN | Giữ những dòng nào? |
|---|---|
| `INNER JOIN` | Chỉ các cặp dòng khớp điều kiện `ON`. |
| `LEFT JOIN` | Các cặp khớp và mọi dòng không khớp của bảng bên trái. Cột lấy từ bảng phải nhận `NULL` khi không có dòng khớp. |
| `RIGHT JOIN` | Các cặp khớp và mọi dòng không khớp của bảng bên phải. Cột lấy từ bảng trái nhận `NULL` khi không có dòng khớp. |

Sau `LEFT JOIN`, có thể dùng `IS NULL` trên khóa chính của bảng phải để tìm những dòng bên trái không có dòng khớp. Một danh mục có thể khớp với nhiều sản phẩm, nên tên danh mục có thể xuất hiện trên nhiều dòng kết quả mà không phải lỗi trùng. [Bài 01](./01-bank-data-grain.md) dùng ví dụ ngân hàng để tiếp tục câu hỏi: **Một dòng kết quả đại diện cho gì?**
