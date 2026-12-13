# 05 — Thực hành về nhà: quản lý danh mục sản phẩm bằng PostgreSQL

## Mục tiêu

Kết hợp kiến thức từ bài 00–04 để tự hoàn thành một quy trình nhỏ:

**Hiểu dữ liệu → chuẩn bị môi trường → thiết kế bảng → thêm dữ liệu → truy vấn → sửa/xóa → kiểm tra ràng buộc và cấu trúc.**

- Chỉ dùng **một bảng**, chưa yêu cầu JOIN, subquery hoặc xử lý giao dịch.
- Làm trên PostgreSQL local, database `dma_course`, user `dma`; không dùng tài khoản quản trị để làm bài.
- Core là phần bắt buộc. Stretch là tùy chọn, không thay thế Core.

## 1. Bối cảnh và cách làm

Một cửa hàng cần quản lý danh mục sản phẩm, giá và tồn kho. Ngoài bảng sản phẩm, cửa hàng còn có JSON sự kiện từ website, ảnh hóa đơn và ghi âm chăm sóc khách hàng.

Bạn cần giải thích cách tổ chức dữ liệu, sau đó xây dựng bảng **`public.hw13_products`** để thực hành. Không dùng hoặc sửa các bảng demo `ddl_products`, `dml_products` của bài giảng.

### Thứ tự thực hiện

1. Trả lời phần hiểu bài trong `README.md`.
2. Viết và chạy `01-setup.sql`: kiểm tra kết nối, tạo bảng và thêm dữ liệu mẫu.
3. Viết và chạy `02-practice.sql` theo đúng thứ tự: **truy vấn dữ liệu ban đầu → sửa/xóa → thay đổi cột → kiểm tra cuối**.
4. Chạy riêng từng tình huống trong `03-constraint-tests.sql`; các câu này **cố ý gây lỗi**.
5. Đối chiếu kết quả, lưu minh chứng và nộp bằng Pull Request.

![Luồng hai file SQL: chuẩn bị 8 sản phẩm mẫu, truy vấn trước khi sửa/xóa, sau đó còn 7 dòng và trở lại 9 cột ban đầu](./images/homework-sql-file-flow.svg)

**Điểm cần nhớ:** Q1–Q6 đọc dữ liệu ban đầu nên bảng vẫn có 8 dòng. Sau M1–M3, bảng còn 7 dòng. Thêm, đổi tên hoặc xóa cột phụ ở Core F không làm thay đổi số dòng.

Không chạy lặp lại toàn bộ bài trên dữ liệu đã thay đổi. **Chỉ khi muốn làm lại từ đầu**, xóa riêng bảng `public.hw13_products` bằng `DROP TABLE public.hw13_products;`, rồi chạy lại `01-setup.sql` để tạo bảng và thêm lại đúng 8 sản phẩm mẫu. Thao tác này làm mất toàn bộ dữ liệu hiện có trong bảng thực hành; không xóa schema `public`, database `dma_course` hoặc các bảng khác. Trong một lượt làm bài, giữ lại bảng cho đến khi đã hoàn thành kiểm tra và chụp minh chứng.

## 2. Core A — Hiểu dữ liệu và công cụ

Trả lời ngắn trong `README.md`, bằng cách diễn đạt của bạn:

1. Phân loại **bảng sản phẩm, JSON sự kiện website, ảnh hóa đơn, ghi âm cuộc gọi** thành có cấu trúc, bán cấu trúc hoặc phi cấu trúc. Nêu lý do cho từng trường hợp.
2. Muốn tổng hợp tiền từ ảnh hóa đơn, AI/OCR có thể hỗ trợ bước nào? Vì sao cần kiểm tra kết quả trước khi lưu thành bảng và dùng SQL?
3. Phân biệt vai trò của **DBeaver, JDBC driver, PostgreSQL và SQL** trong môi trường đang dùng. Giải thích thêm `dma_course` là gì, `dma` là gì.
4. Nêu bốn thao tác CRUD và lệnh SQL tương ứng. Vì sao chữ C trong CRUD không đồng nghĩa với `CREATE TABLE`?

Mỗi câu trả lời chỉ cần vài ý ngắn hoặc một bảng nhỏ, không cần báo cáo dài hay chép lại định nghĩa trong bài giảng.

## 3. Core B — Chuẩn bị môi trường và tạo bảng

Trong `01-setup.sql`:

- Viết query kiểm tra database và user; kết quả phải là `dma_course` và `dma`.
- Tạo bảng `public.hw13_products` theo yêu cầu dưới đây. Đây là DDL chuẩn bị, chưa phải thao tác C của CRUD.

### Cấu trúc và quy tắc

**Mỗi dòng biểu diễn một sản phẩm.** Mã nội bộ và mã sản phẩm đều phải duy nhất; tên và nhóm sản phẩm có thể lặp giữa các dòng.

| Cột | Kiểu yêu cầu | Quy tắc |
|---|---|---|
| `product_id` | `INTEGER` | Khóa chính, tự nhập mã trong bài này |
| `product_code` | `VARCHAR(20)` | Bắt buộc có giá trị, không trùng |
| `product_name` | `VARCHAR(100)` | Bắt buộc có giá trị |
| `category` | `VARCHAR(50)` | Bắt buộc có giá trị |
| `unit_price` | `NUMERIC(12, 2)` | Bắt buộc có giá trị, không âm |
| `stock_quantity` | `INTEGER` | Bắt buộc có giá trị, không âm, mặc định `0` |
| `note` | `TEXT` | Được phép `NULL` |
| `created_on` | `DATE` | Bắt buộc có giá trị, mặc định ngày hiện tại bằng `CURRENT_DATE` |
| `is_active` | `BOOLEAN` | Bắt buộc có giá trị, mặc định `TRUE` |

Viết câu đọc toàn bộ bảng ngay sau `CREATE TABLE`. **Tự kiểm tra:** bảng có 9 cột và chưa có dòng dữ liệu; không phải lỗi khi kết quả trống.

## 4. Core C — Thêm dữ liệu mẫu

Tiếp tục trong `01-setup.sql`, dùng `INSERT` có danh sách cột để thêm **đúng 8 dòng** dưới đây. Tự viết câu lệnh, không tự đổi dữ liệu mẫu.

| product_id | product_code | product_name | category | unit_price | stock_quantity | note |
|---:|---|---|---|---:|---:|---|
| 1 | P001 | Áo | Thời trang | 100000 | 5 | NULL |
| 2 | P002 | Túi | Thời trang | 150000 | 0 | Mẫu mới |
| 3 | P003 | Bút | Văn phòng phẩm | 10000 | 10 | NULL |
| 4 | P004 | Sổ | Văn phòng phẩm | 30000 | 8 | Bìa cứng |
| 5 | P005 | Mũ | Thời trang | 80000 | 3 | NULL |
| 6 | P006 | Thước | Văn phòng phẩm | 5000 | 20 | NULL |
| 7 | P007 | Bình nước | Gia dụng | 120000 | 4 | Giữ nhiệt |
| 8 | P008 | Kẹp giấy | Văn phòng phẩm | 10000 | 0 | NULL |

- Bỏ `created_on` và `is_active` khỏi danh sách cột của `INSERT` để kiểm tra giá trị mặc định.
- Ô `NULL` nghĩa là thiếu giá trị, không phải chuỗi `'NULL'`.
- Viết query đọc lại theo `product_id` tăng dần. Cần có đúng 8 dòng, ngày tạo được điền và các sản phẩm đang có `is_active = TRUE`.

<details>
<summary>Mở minh họa bố cục file 01-setup.sql</summary>

Khung dưới đây chỉ gồm **comment hướng dẫn**, không phải lời giải SQL. Viết câu lệnh của bạn dưới từng comment tương ứng; mỗi câu SQL kết thúc bằng `;`.

```sql
-- File: 01-setup.sql
-- Điều kiện bắt đầu: đã kết nối database dma_course bằng user dma;
-- chưa có bảng public.hw13_products từ một lượt làm trước.
-- Nếu làm lại, xem hướng dẫn ở mục 1; không chạy lặp INSERT.

-- ===== 1. CORE B: KIỂM TRA KẾT NỐI =====
-- Viết query kiểm tra database và user tại đây.
-- Chỉ tiếp tục khi kết quả là dma_course và dma.

-- ===== 2. CORE B: TẠO BẢNG =====
-- Viết CREATE TABLE public.hw13_products theo yêu cầu Core B.
-- Viết SELECT đọc toàn bộ bảng vừa tạo.
-- Đối chiếu: 9 cột, chưa có dòng dữ liệu.

-- ===== 3. CORE C: THÊM DỮ LIỆU MẪU =====
-- Viết INSERT có danh sách cột để thêm đúng 8 dòng mẫu.
-- Không đưa created_on và is_active vào danh sách cột INSERT.

-- ===== 4. CORE C: KIỂM TRA DỮ LIỆU BAN ĐẦU =====
-- Viết SELECT đọc lại theo product_id tăng dần.
-- Đối chiếu đủ 8 dòng, dữ liệu đúng mẫu và giá trị mặc định đúng.
-- Lưu ảnh dữ liệu ban đầu trước khi chuyển sang 02-practice.sql.
```

**Cách chạy:** lần lượt từ phần 1 đến phần 4. Chỉ chuyển sang `02-practice.sql` khi đã xác nhận đủ 8 sản phẩm mẫu, chưa sửa/xóa.

</details>

## 5. Core D — Đọc dữ liệu theo nhu cầu

Sau khi chạy xong `01-setup.sql`, bảng `public.hw13_products` phải có **đúng 8 sản phẩm mẫu ở Core C**, giữ nguyên giá, tồn kho, ghi chú và trạng thái ban đầu. Đây là dữ liệu dùng để trả lời toàn bộ Q1–Q6 dưới đây.

Trong file **`02-practice.sql`**, viết các câu `SELECT` của Q1–Q6 ở phần đầu file. **Viết và chạy xong Q1–Q6 trước khi thực hiện bất kỳ câu `UPDATE` hoặc `DELETE` nào của Core E.** Sau đó mới viết và chạy tiếp phần sửa/xóa, thay đổi cột và kiểm tra cuối.

Không chỉ sắp xếp câu lệnh đúng vị trí trong file; khi bôi chọn chạy từng câu trong DBeaver, cũng phải giữ đúng thứ tự này. Nếu đã sửa/xóa dữ liệu rồi mới chạy Q1–Q6, kết quả không còn phản ánh dữ liệu ban đầu. Muốn làm lại từ đầu, xem hướng dẫn làm lại bảng thực hành ở mục 1.

Ghi chú mỗi câu theo mã `Q1`–`Q6` và nhu cầu cần trả lời. Không chỉ nộp ảnh; phải có SQL có thể chạy lại.

| Mã | Yêu cầu | Cột cần hiển thị / thứ tự |
|---|---|---|
| Q1 | Xem danh mục đầy đủ | Tất cả cột; mã nội bộ tăng dần |
| Q2 | Tìm sản phẩm có giá từ 80.000 đồng và còn tồn | Mã nội bộ, tên, giá, tồn; mã nội bộ tăng dần |
| Q3 | Trong khoảng giá từ 10.000 đến 100.000 đồng, gồm hai đầu mút, lấy tối đa 3 sản phẩm giá cao nhất | Mã nội bộ, tên, giá; giá giảm dần, nếu bằng nhau thì mã tăng dần |
| Q4 | Tìm sản phẩm chưa có ghi chú | Mã nội bộ, tên, ghi chú; mã nội bộ tăng dần |
| Q5 | Tính giá trị tồn kho theo đơn giá cho từng sản phẩm | Mã nội bộ, tên, giá, tồn và cột tính toán tên `inventory_value`; mã tăng dần |
| Q6 | Tìm sản phẩm thuộc nhóm Văn phòng phẩm hoặc Gia dụng, đồng thời còn tồn | Mã nội bộ, tên, nhóm, tồn; mã nội bộ tăng dần |

**Tự kiểm tra:** Q1 và Q5 vẫn có 8 dòng; Q3 trả tối đa 3 dòng. Các query chỉ đọc, không làm mất dữ liệu. Cột `inventory_value` là giá trị tồn theo đơn giá, không phải doanh thu và không phải cột mới trong bảng. Với Q6, dùng ngoặc để diễn đạt rõ điều kiện nhóm kết hợp điều kiện tồn kho.

<details>
<summary>Mở minh họa bố cục file 02-practice.sql</summary>

Khung dưới đây chỉ gồm **comment hướng dẫn**, không phải lời giải SQL. Viết câu lệnh của bạn dưới từng comment tương ứng; mỗi câu SQL kết thúc bằng `;`. Không thêm lại `CREATE TABLE` hoặc `INSERT` dữ liệu mẫu vào file này vì đã thực hiện trong `01-setup.sql`.

```sql
-- File: 02-practice.sql
-- Điều kiện bắt đầu: đã chạy 01-setup.sql;
-- bảng có đúng 8 dòng mẫu, chưa thực hiện sửa/xóa.
-- Không chạy lại toàn bộ file trên dữ liệu đã thay đổi.

-- ===== 1. CORE D: ĐỌC DỮ LIỆU BAN ĐẦU =====
-- Chưa chạy UPDATE hoặc DELETE ở giai đoạn này.

-- Q1: Xem danh mục đầy đủ.
-- Viết câu SELECT của Q1 tại đây.

-- Q2: Tìm sản phẩm có giá từ 80.000 đồng và còn tồn.
-- Viết câu SELECT của Q2 tại đây.

-- Q3: Lấy tối đa 3 sản phẩm giá cao nhất trong khoảng yêu cầu.
-- Viết câu SELECT của Q3 tại đây.

-- Q4: Tìm sản phẩm chưa có ghi chú.
-- Viết câu SELECT của Q4 tại đây.

-- Q5: Tính giá trị tồn kho cho từng sản phẩm.
-- Viết câu SELECT của Q5 tại đây.

-- Q6: Lọc theo nhóm sản phẩm và điều kiện còn tồn.
-- Viết câu SELECT của Q6 tại đây.

-- ===== 2. CORE E: SỬA/XÓA SAU KHI ĐÃ XONG Q1–Q6 =====

-- M1: Viết SELECT xem trước → UPDATE → SELECT kiểm tra sau.
-- Điền các câu SQL của M1 tại đây.

-- M2: Viết SELECT xem trước → UPDATE → SELECT kiểm tra sau.
-- Điền các câu SQL của M2 tại đây.

-- M3: Viết SELECT xem trước → DELETE → SELECT kiểm tra sau.
-- Điền các câu SQL của M3 tại đây.

-- ===== 3. CORE F: THAY ĐỔI CỘT VÀ KIỂM TRA CUỐI =====
-- Thêm description → kiểm tra → đổi tên thành internal_note
-- → kiểm tra → xóa internal_note.
-- Điền các câu SQL theo yêu cầu Core F tại đây.

-- Đọc toàn bộ bảng theo product_id tăng dần.
-- Đối chiếu 7 dòng, 9 cột và lưu ảnh kết quả Core.

-- ===== 4. STRETCH: TÙY CHỌN =====
-- Nếu làm, đặt các query tại đây; dùng dữ liệu cuối 7 sản phẩm.
```

**Cách chạy:** sau `01-setup.sql`, chạy phần 1 từ Q1 đến Q6 → phần 2 từ M1 đến M3 → phần 3 → phần 4 nếu làm. Các câu cố ý gây lỗi T1–T4 nằm ở file riêng `03-constraint-tests.sql`, không đặt vào khung trên.

</details>

## 6. Core E — Sửa và xóa đúng phạm vi

Viết tiếp trong `02-practice.sql`, sau Q1–Q6. Thực hiện đúng thứ tự `M1`–`M3`:

| Mã | Nhu cầu |
|---|---|
| M1 | Với sản phẩm mã nội bộ `1`, đổi giá thành `120000` và tồn kho thành `7` |
| M2 | Sản phẩm mã nội bộ `2` tạm ngừng bán: đổi `is_active` thành `FALSE`, **không xóa dòng** |
| M3 | Sản phẩm mã nội bộ `8` là bản ghi thử: chỉ xóa khi mã là `8` **và** tồn kho bằng `0` |

**Với mỗi thao tác:**

1. Viết `SELECT` xem trước, dùng cùng điều kiện dự kiến sửa/xóa.
2. Xác nhận chỉ có đúng 1 dòng cần tác động.
3. Chạy `UPDATE` hoặc `DELETE` có điều kiện.
4. Viết `SELECT` kiểm tra sau thao tác.

Hết hàng không tự động đồng nghĩa với xóa sản phẩm. M2 và M3 là hai nhu cầu khác nhau: một dòng cần giữ để quản lý, một dòng được xác định là dữ liệu thử cần xóa.

**Trạng thái cần đạt:** còn 7 dòng; mã 1 đã đổi giá/tồn, mã 2 vẫn còn nhưng ngừng bán, mã 8 không còn. Các sản phẩm còn lại không đổi.

## 7. Core F — Thay đổi cấu trúc và kiểm tra cuối

### Thay đổi một cột phụ

Tiếp tục `02-practice.sql`:

1. Thêm cột `description` kiểu `VARCHAR(200)`.
2. Viết query xem cột mới cùng `product_id`; kiểm tra các dòng cũ vẫn còn, cột mới đang `NULL`.
3. Đổi tên cột `description` thành `internal_note`, rồi viết query kiểm tra tên mới.
4. Xóa riêng cột `internal_note`. Không xóa cột `note` gốc, không xóa bảng.

### Kiểm tra trạng thái kết thúc

Viết query cuối để đọc toàn bộ bảng theo `product_id` tăng dần. Đối chiếu:

- Bảng trở lại đúng 9 cột ban đầu, có 7 dòng với mã 1–7.
- Giá/tồn của mã 1 và trạng thái mã 2 đúng yêu cầu mục 6.
- Ngày tạo và ghi chú ban đầu được giữ nguyên; `is_active` chỉ đổi thành `FALSE` ở mã 2 theo M2, các dòng còn lại vẫn là `TRUE`.
- Không có cột `description` hoặc `internal_note`.

Lưu ảnh kết quả này **trước khi làm các phần tùy chọn hoặc dọn bảng**.

## 8. Core G — Thử quy tắc bảo vệ dữ liệu

Viết trong file riêng **`03-constraint-tests.sql`**, chạy sau khi hoàn thành `02-practice.sql`. Không trộn các câu cố ý gây lỗi vào script chạy luồng chính.

Tự viết **4 câu `INSERT` độc lập**, mỗi câu chỉ vi phạm một quy tắc. Trong từng câu, phải điền hợp lệ tất cả cột bắt buộc không có giá trị mặc định: `product_id`, `product_code`, `product_name`, `category`, `unit_price`, **ngoại trừ đúng giá trị cố ý làm sai theo tình huống**. Có thể bỏ các cột có giá trị mặc định khỏi danh sách cột của `INSERT`.

| Mã | Tình huống cần tạo | Các giá trị còn lại |
|---|---|---|
| T1 | Trùng `product_id` của một dòng còn tồn tại | Mã sản phẩm mới, tên và nhóm sản phẩm không `NULL`, giá hợp lệ |
| T2 | Trùng `product_code` của một dòng còn tồn tại | Mã nội bộ mới, tên và nhóm sản phẩm không `NULL`, giá hợp lệ |
| T3 | `product_name` là `NULL` | Cả hai mã mới, giá và các trường khác hợp lệ |
| T4 | `unit_price` âm | Cả hai mã mới, tên và các trường khác hợp lệ |

- Bôi chọn và chạy **từng câu riêng**, dự kiến cả 4 đều bị từ chối.
- Trước mỗi câu, ghi loại quy tắc dự kiến bị vi phạm. Sau khi chạy, ghi lại thông báo lỗi thực tế vào comment hoặc `README.md`.
- Sau mỗi thử nghiệm, xác nhận không có dòng mới được thêm. Khi kết thúc vẫn phải có 7 dòng.
- Nếu một câu không báo lỗi như dự kiến, dừng và kiểm tra cấu trúc/nội dung trước khi làm tiếp; không xóa hoặc sửa dữ liệu để che kết quả.
- Nếu phiên không cho chạy tiếp sau lỗi, nhờ giảng viên hỗ trợ trạng thái kết nối; không chuyển sang user quản trị để bỏ qua ràng buộc.

Không yêu cầu nhớ mã lỗi hoặc tên ràng buộc do hệ quản trị tự sinh. Cần hiểu nguyên nhân và chứng minh dữ liệu không hợp lệ bị từ chối.

## 9. Stretch — Tùy chọn, vẫn chỉ một bảng

Làm sau khi đã lưu kết quả Core, ghi rõ dữ liệu sử dụng là trạng thái cuối 7 sản phẩm. Chỉ cần chọn một hoặc vài yêu cầu:

- Tìm mã trong một danh sách bằng `IN`, hoặc tìm tên theo mẫu bằng `ILIKE`.
- Dùng `DISTINCT` liệt kê các nhóm sản phẩm không lặp.
- Đếm số sản phẩm, tổng tồn kho theo nhóm bằng `COUNT`, `SUM`, `GROUP BY`. Nêu rõ đang tổng hợp tất cả sản phẩm hay chỉ những dòng còn bán.

Đặt các query đọc tùy chọn sau phần kiểm tra cuối trong `02-practice.sql`, có nhãn Stretch. Không thêm bảng, không JOIN và không thay đổi dữ liệu Core.

## 10. Tổ chức bài nộp và minh chứng

Trong repo cá nhân, dùng cấu trúc:

```text
assignments/w13-sql-basic/
├── README.md
├── 01-setup.sql
├── 02-practice.sql
├── 03-constraint-tests.sql
└── images/
    ├── 01-initial-data.png
    ├── 02-final-data.png
    └── 03-constraint-error.png
```

- `README.md`: trả lời Core A; hệ điều hành, phiên bản PostgreSQL; thứ tự chạy; kết quả kiểm tra và khai báo AI nếu có. Với T1–T4, ghi lỗi thực tế trong README hoặc dẫn tới comment tương ứng trong `03-constraint-tests.sql`; không cần chép lại lỗi ở cả hai nơi.
- `01-setup.sql`: query kiểm tra kết nối, DDL tạo bảng, `INSERT` dữ liệu và query xác nhận ban đầu.
- `02-practice.sql`: Q1–Q6 → M1–M3 kèm kiểm tra trước/sau → thay đổi cột → xác nhận cuối → Stretch nếu làm. Đầu file ghi comment: **“Điều kiện bắt đầu: bảng có đúng 8 dòng mẫu từ 01-setup.sql, chưa thực hiện sửa/xóa. Không chạy lại toàn bộ file trên trạng thái đã thay đổi.”**
- `03-constraint-tests.sql`: 4 câu cố ý gây lỗi, có nhãn và giải thích dự kiến. Đầu file ghi comment: **“Điều kiện bắt đầu: đã hoàn thành Core trong 02-practice.sql, bảng có đúng 7 dòng với mã 1–7. Chạy riêng từng câu; dự kiến báo lỗi.”** Không yêu cầu file này chạy hết tự động không lỗi.
- Minh chứng tối thiểu: bảng ban đầu, bảng cuối và một lỗi ràng buộc. T1–T4 đều phải có ghi nhận lỗi thực tế, không bắt buộc chụp 4 ảnh lỗi. Có thể đổi tên/định dạng ảnh nếu liên kết trong README vẫn đúng.

Không nộp password, thông tin đăng nhập, thư mục dữ liệu PostgreSQL, database dump hoặc tài liệu tham khảo tải về. Không cần nộp DBeaver connection để người khác chạy bài; SQL phải đủ rõ để thực hiện trên môi trường học tập đã chuẩn bị.

### Nộp bài theo quy định trong course-home

Làm và nộp trong **repo cá nhân của học viên trong GitHub Organization**, không nộp PR vào repo `course-materials`.

| Thành phần | Giá trị cho bài tuần 13 |
|---|---|
| Thư mục bài | `assignments/w13-sql-basic/` |
| Branch làm bài | `hw/w13-sql-basic` |
| PR base | `main` của repo cá nhân |
| PR compare | `hw/w13-sql-basic` |
| PR title | `[W13] SQL Basic - <Student ID>` — thay bằng mã học viên thật |

**Quy trình:**

1. Kiểm tra `git status`; khi working tree sạch, chuyển về `main` và cập nhật bằng `git pull --ff-only`. Nếu có thay đổi chưa lưu hoặc đồng bộ thất bại, xử lý/nhờ hỗ trợ trước, không reset để bỏ bài đang làm.
2. Tạo branch `hw/w13-sql-basic`, tạo thư mục bài rồi làm bài trên branch này; không làm trực tiếp trên `main`.
3. Kiểm tra `git status`, `git diff`, stage đúng các file của bài và commit theo những mốc có ý nghĩa. Message mô tả nội dung, ví dụ `feat: add week 13 DDL and CRUD exercises`; tránh `final`, `done`, `update`.
4. Push branch bằng `git push -u origin hw/w13-sql-basic`, sau đó mở PR theo bảng trên. **Chỉ push hoặc gửi ảnh chưa được coi là nộp bài; bài được nộp bằng PR.**
5. Nhận feedback và sửa trên **cùng branch, cùng PR**; commit và push tiếp, không tạo PR mới trừ khi giảng viên yêu cầu.
6. Chỉ merge vào `main` sau khi được review/approve. Sau khi merge có thể xóa branch đã hoàn thành.

**Mốc submission:** mặc định là thời điểm tạo PR đầu tiên, trừ khi giảng viên thông báo khác. Deadline theo thông báo của giảng viên.

### Sử dụng AI và nội dung PR

Được dùng AI để giải thích, gợi ý debug, review hoặc hỗ trợ tài liệu. Học viên phải **hiểu, giải thích được bài nộp, tự kiểm tra kết quả và chịu trách nhiệm cuối cùng**. Không chép toàn bộ lời giải mà không hiểu, không tạo minh chứng giả, không gửi mật khẩu/API key/dữ liệu nhạy cảm cho AI.

Nếu sử dụng AI cho bài nộp, khai báo trong **PR** theo mẫu của khóa học; ghi trong README không thay thế phần khai báo này:

```text
Tool:
AI hỗ trợ phần nào:
Em đã kiểm tra kết quả như thế nào:
```

Trong mô tả PR, nêu ngắn phần Core/Stretch đã làm, thứ tự chạy và vấn đề còn gặp nếu có. Đặc biệt chỉ rõ `03-constraint-tests.sql` có các câu **cố ý gây lỗi** để kiểm tra ràng buộc, không phải lỗi chưa sửa của luồng chính.

### Tự kiểm tra trước khi nộp

- Script luồng chính chạy theo đúng thứ tự đã mô tả; output đã được kiểm tra, không chỉ dựa vào thông báo chạy thành công.
- Các lỗi dự kiến T1–T4 được ghi nhãn, kiểm chứng và giải thích; không trộn vào script luồng chính.
- Không commit mật khẩu, API key, thông tin riêng, môi trường local hoặc file rác; xem cả file mới và ảnh chụp trước khi stage.
- Commit message có ý nghĩa, file bài đúng thư mục, PR đúng repo/branch và có khai báo AI nếu sử dụng.

Nguồn quy định: [Quy định nộp bài](https://github.com/dma-course-2026/course-home/blob/main/policies/submission-policy.md), [Git workflow](https://github.com/dma-course-2026/course-home/blob/main/policies/git-workflow.md), [Hướng dẫn nộp assignment](https://github.com/dma-course-2026/course-home/blob/main/guides/assignment-submission.md), [Weekly Assignment](https://github.com/dma-course-2026/course-home/blob/main/assessment/weekly-assignment.md) và [Chính sách AI](https://github.com/dma-course-2026/course-home/blob/main/policies/ai-usage-policy.md). Nếu có thông báo mới từ giảng viên, áp dụng theo thông báo và quy định hiện hành.

## 11. Checklist hoàn thành

- [ ] Có câu trả lời về loại dữ liệu, AI, môi trường, SQL và CRUD.
- [ ] Tạo đúng bảng 9 cột và các quy tắc yêu cầu; có kiểm tra bảng rỗng.
- [ ] Thêm đúng 8 dòng, kiểm tra được giá trị mặc định.
- [ ] Có Q1–Q6 trên dữ liệu ban đầu, cột và thứ tự kết quả đúng yêu cầu.
- [ ] M1–M3 có điều kiện, có query xem trước và kiểm tra sau.
- [ ] Thêm/đổi tên/xóa đúng cột phụ, không mất dữ liệu gốc.
- [ ] Kết quả cuối đúng 9 cột, 7 dòng và các thay đổi yêu cầu.
- [ ] T1–T4 bị từ chối đúng nguyên nhân; không thêm dữ liệu sai.
- [ ] Có SQL, README, minh chứng thật, khai báo AI nếu có; PR đúng quy trình.

Trước khi nộp, đối chiếu câu SQL và kết quả chạy với checklist trên; không chỉ kiểm tra số lượng file hoặc ảnh.

## Tài liệu được phép tra cứu

- [00 — Cài đặt và môi trường](./00-install-postgresql-dbeaver.md).
- [01 — Dữ liệu, hệ quản trị quan hệ và SQL](./01-data-types-relational-databases-sql.md).
- [02 — Tổng quan SQL](./02-sql-overview.md).
- [03 — DDL cơ bản và cheat sheet](./03-ddl-basics-postgresql.md).
- [04 — DML cơ bản và cheat sheet](./04-dml-basic-postgresql.md).

Tự viết câu SQL cho yêu cầu, chạy và giải thích được kết quả; không cần dùng cú pháp nâng cao chỉ để bài trông phức tạp.
