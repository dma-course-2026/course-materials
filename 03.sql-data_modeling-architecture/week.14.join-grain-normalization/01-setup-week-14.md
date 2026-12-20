# 01 — Từ một bảng đến nhiều bảng

**Mục tiêu:** giải thích vì sao dữ liệu cửa hàng được lưu ở hai bảng, đọc quan hệ giữa sản phẩm và danh mục, rồi chuẩn bị dữ liệu cho bài tiếp theo. Bài này dùng lại dữ liệu demo trong bài DML Tuần 13, nhưng bổ sung khóa ngoại `category_id` vào bảng sản phẩm. **Không dùng bảng bài tập về nhà.**

## 1. Một bảng trả lời được gì?

Tuần 13, ta dùng `public.dml_products` để lưu sản phẩm. Mỗi dòng là một sản phẩm; cột `stock_quantity` cho biết số lượng tồn. Để trả lời “Sản phẩm nào còn hàng?”, chỉ cần đọc một bảng. Nếu bảng chưa có, đọc ví dụ trước và chỉ chạy sau khi hoàn tất mục 4:

```sql
SELECT product_id, product_name, stock_quantity
FROM public.dml_products
WHERE stock_quantity > 0
ORDER BY product_id;
```

Bây giờ cửa hàng muốn **liệt kê sản phẩm còn hàng kèm mô tả danh mục**. Trong cấu trúc Tuần 13, cột `category` cho biết Áo và Mũ thuộc *Thời trang*, nhưng bảng sản phẩm chưa lưu mô tả của danh mục đó. Ta nên lưu mô tả ở đâu?

## 2. Có thể lưu mọi thứ vào một bảng không?

**Có thể.** Một bảng phẳng tiện để xem hoặc xuất báo cáo. Nhưng nếu dùng nó để lưu và cập nhật dữ liệu gốc, hãy xem điều gì xảy ra khi thêm `category_description` ngay vào bảng sản phẩm. Ba hình sau chỉ hiển thị các cột cần thiết để minh họa.

### Sửa: một thay đổi, nhiều dòng phải cập nhật

Cửa hàng mở rộng danh mục *Thời trang* từ “Quần áo” thành “Quần áo và phụ kiện”. Nếu chỉ sửa dòng Áo mà sót dòng Mũ, hai sản phẩm cùng danh mục sẽ có mô tả không nhất quán.

![Bảng phẳng tô nổi hai ô “Quần áo” ở dòng Áo và Mũ: phải cập nhật cả hai ô khi đổi mô tả Thời trang.](./images/flat-product-table.svg)

### Thêm: chưa có sản phẩm thì không có dòng để lưu danh mục

Cửa hàng muốn thêm danh mục *Gia dụng* trước khi nhập hàng. Bảng phẳng đòi mỗi dòng là một sản phẩm, nên không thể chỉ điền danh mục và để trống mã, tên sản phẩm.

![Dòng dự định thêm đã có danh mục Gia dụng và mô tả, nhưng thiếu mã và tên sản phẩm bắt buộc.](./images/flat-table-insert-anomaly.svg)

### Xóa: mất thông tin danh mục khi xóa sản phẩm cuối cùng

Giả sử Bút là sản phẩm cuối cùng của *Văn phòng phẩm*. Xóa dòng Bút thì bảng không còn dòng nào ghi tên và mô tả của danh mục đó.

![Trước khi xóa, dòng Bút lưu danh mục Văn phòng phẩm và mô tả. Sau khi xóa Bút, chỉ còn dòng Áo; thông tin Văn phòng phẩm biến mất.](./images/flat-table-delete-anomaly.svg)

Trong dữ liệu thực tế, **thực thể** là một loại đối tượng mà ta cần theo dõi. *Sản phẩm* và *danh mục* là hai thực thể khác nhau: sản phẩm có giá và tồn kho, còn danh mục có mô tả riêng và có thể tồn tại trước khi có sản phẩm. Vì vậy, ta lưu **mỗi sản phẩm một dòng** trong bảng sản phẩm và **mỗi danh mục một dòng** trong bảng danh mục.

**Tách bảng để mỗi thông tin được lưu và cập nhật đúng chỗ.** Khi cần xem tên sản phẩm cùng mô tả danh mục, ta sẽ lấy thông tin từ cả hai bảng.

## 3. Thêm bảng danh mục và đọc sơ đồ ER

Ta dùng lại tên bảng `public.dml_products` và 5 sản phẩm mẫu, rồi thêm **một bảng mới**: `public.product_categories`. **Điểm mới so với Tuần 13:** bảng sản phẩm chuyển từ cột `category` lưu tên sang cột `category_id` lưu mã danh mục. Tên và mô tả nằm ở bảng danh mục, không lưu lại trên từng dòng sản phẩm. Ví dụ, Áo và Mũ lưu cùng mã `1`, trỏ đến danh mục *Thời trang*. Nếu chỉ đổi tên danh mục, mã `1` không đổi.

```mermaid
erDiagram
    product_categories |o..o{ dml_products : "phân loại qua category_id"
    product_categories {
        integer category_id PK
        varchar category_name UK
        text category_description
    }
    dml_products {
        integer product_id PK
        varchar product_name
        integer category_id FK
        numeric unit_price
        integer stock_quantity
        text note
    }
```

- **PK** là khóa chính. `product_categories.category_id` định danh một danh mục; `dml_products.product_id` định danh một sản phẩm. `UK` đánh dấu tên danh mục không được trùng.
- **FK** là khóa ngoại. `dml_products.category_id` tham chiếu `product_categories.category_id`. PostgreSQL chặn mã không tồn tại. Nếu sản phẩm chưa được phân loại, `category_id` có thể là `NULL`.
- Một danh mục có thể có **không, một hoặc nhiều** sản phẩm. Ví dụ: *Thời trang* có Áo và Mũ; *Gia dụng* chưa có sản phẩm nào trong bộ dữ liệu demo.

## 4. Chuẩn bị dữ liệu

Nếu chưa có môi trường, xem [hướng dẫn cài đặt và kết nối PostgreSQL/DBeaver](../week.13.relational-database-sql-basic/00-install-postgresql-dbeaver.md). Mở SQL Editor trên kết nối học tập và kiểm tra đúng database `dma_course` và user `dma`:

```sql
SELECT current_database(), current_user;
```

### Bước 1 — Tạo lại bộ dữ liệu demo với khóa mới

Dùng lại **5 sản phẩm ban đầu** của [bài DML Tuần 13](../week.13.relational-database-sql-basic/04-dml-basic-postgresql.md), trước khi `UPDATE` và `DELETE`. Tạo và nạp bảng danh mục **trước** để các mã danh mục tồn tại khi nạp sản phẩm. Cột `category_id` trong bảng sản phẩm là **cột mới của Tuần 14**, thay cho cột tên `category` của Tuần 13.

> **Lưu ý:** chỉ chạy trên database học tập `dma_course`. Đoạn SQL đặt lại hai bảng demo `public.dml_products` và `public.product_categories`; mọi thay đổi đã lưu trong hai bảng này sẽ mất. Lưu bản sao trước nếu cần giữ dữ liệu. Không đụng tới `public.hw13_products` và không thêm `CASCADE`.

Chạy toàn bộ đoạn dưới như một script. Nếu đã tạo `public.stock_receipts` ở [Bài 05](./05-homework-stock-receipts.md), **không reset khi vẫn cần giữ bài làm**: bảng đó tham chiếu sản phẩm. Nếu gặp lỗi, dừng và chạy `ROLLBACK;` nếu giao dịch còn mở; không xóa bảng phụ thuộc để ép chạy.

```sql
BEGIN;

DROP TABLE IF EXISTS public.dml_products;
DROP TABLE IF EXISTS public.product_categories;

CREATE TABLE public.product_categories (
    category_id INTEGER PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE,
    category_description TEXT NOT NULL
);

INSERT INTO public.product_categories (category_id, category_name, category_description)
VALUES
    (1, 'Thời trang', 'Quần áo và phụ kiện'),
    (2, 'Văn phòng phẩm', 'Đồ dùng học tập và làm việc'),
    (3, 'Gia dụng', 'Đồ dùng trong nhà');

CREATE TABLE public.dml_products (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category_id INTEGER REFERENCES public.product_categories (category_id),
    unit_price NUMERIC(12, 2) NOT NULL CHECK (unit_price >= 0),
    stock_quantity INTEGER NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    note TEXT
);

INSERT INTO public.dml_products
    (product_id, product_name, category_id, unit_price, stock_quantity, note)
VALUES
    (1, 'Áo', 1, 100000, 5, NULL),
    (2, 'Túi', 1, 150000, 0, 'Mẫu mới'),
    (3, 'Bút', 2, 10000, 10, NULL),
    (4, 'Sổ', 2, 30000, 8, 'Bìa cứng'),
    (5, 'Mũ', 1, 80000, 3, NULL);

COMMIT;
```

### Bước 2 — Đọc riêng từng bảng

```sql
SELECT product_id, product_name, category_id
FROM public.dml_products
ORDER BY product_id;

SELECT category_id, category_name, category_description
FROM public.product_categories
ORDER BY category_id;
```

**Tự kiểm tra:** bảng sản phẩm có **5 dòng**; Áo, Túi, Mũ mang mã danh mục `1`, Bút và Sổ mang mã `2`. Bảng danh mục có **3 dòng**: `1` là *Thời trang*, `2` là *Văn phòng phẩm* và `3` là *Gia dụng*. Không có sản phẩm nào mang mã `3`.

Chọn sản phẩm Áo và chỉ ra dòng danh mục tương ứng. Câu hỏi để đi tiếp sang [Bài 02](./02-join-fundamentals.md): làm sao lấy tên sản phẩm và mô tả danh mục trong **cùng một kết quả SQL**?
