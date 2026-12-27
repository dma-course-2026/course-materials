# 02 — Chuẩn hóa từ 1NF đến 3NF

## Mở đầu — Nên tổ chức dữ liệu này thế nào?

Nhân viên ngân hàng nhận một file Excel có đủ thông tin để tra cứu: mã và tên khách hàng, mã tài khoản, ngày, loại và số tiền của từng phát sinh. File gom tất cả vào **một bảng phẳng**: mỗi dòng là **một tài khoản**, các lần nộp và rút được xếp ngang theo nhóm cột “phát sinh 1”, “phát sinh 2”.

Đây vẫn là dữ liệu của An (`C01`), với hai tài khoản và ba phát sinh ở [Bài 01](./01-bank-data-grain.md):

| Mã khách | Tên khách | Mã tài khoản | `txn_1_date` | `txn_1_type` | `txn_1_amount` | `txn_2_date` | `txn_2_type` | `txn_2_amount` |
|---|---|---|---|---|---:|---|---|---:|
| C01 | An | A101 | 2026-01-05 | Nộp | 500.000 | 2026-01-08 | Rút | 120.000 |
| C01 | An | A102 | 2026-01-07 | Nộp | 200.000 | — | — | — |

Số tiền tính bằng đồng. Dấu `—` nghĩa là không có phát sinh thứ hai, không phải số tiền bằng 0.

Bảng này dùng được để xem báo cáo. Nhưng nếu dùng nó để **lưu và cập nhật dữ liệu**, ba câu hỏi xuất hiện:

1. Nếu `A101` có phát sinh thứ ba, ta thêm một nhóm cột hay thêm một dòng?
2. Nếu An đổi tên, phải sửa ở đâu để cả hai tài khoản đều hiển thị đúng?
3. Nếu An mở thêm tài khoản `A103` nhưng chưa nộp hay rút tiền, nên lưu tài khoản đó ở đâu?

![Ba tình huống với bảng phẳng: A101 có phát sinh thứ ba, tên An lặp ở hai tài khoản và A103 chưa có phát sinh.](./images/bank-flat-export-problems.svg)

**Thử đề xuất:** Thông tin nào mô tả **khách hàng**, thông tin nào mô tả **tài khoản**, và thông tin nào thuộc về **từng phát sinh**? Ta sẽ lần lượt tổ chức lại cùng dữ liệu để trả lời.

## 1. 1NF — Bỏ nhóm cột lặp

### Vấn đề: Thêm phát sinh phải thêm cột

Ở bản Excel, `A101` dùng hai nhóm cột `txn_1_*` và `txn_2_*`. Nếu có lần thứ ba, phải thêm cả nhóm `txn_3_date`, `txn_3_type`, `txn_3_amount`, dù các tài khoản khác chưa dùng đến nhóm này.

### Cách giải quyết: Mỗi phát sinh một dòng

Bỏ các nhóm cột lặp. Dùng chung các cột ngày, loại và số tiền cho tất cả phát sinh; **mỗi phát sinh nằm trên một dòng**, mỗi ô chứa một giá trị.

![Trước 1NF, hai phát sinh của A101 chiếm hai nhóm cột. Sau 1NF, chúng nằm trên hai dòng riêng; lần mới chỉ cần thêm một dòng.](./images/bank-normalization-1nf.svg)

Khi làm tương tự cho cả `A101` và `A102`, ta vẫn có một bảng, nhưng mỗi phát sinh nằm trên một dòng:

| `account_id` | `entry_no` | `customer_id` | `customer_name` | `entry_date` | `entry_type` | `amount` (đ) |
|---|---:|---|---|---|---|---:|
| A101 | 1 | C01 | An | 2026-01-05 | Nộp | 500.000 |
| A101 | 2 | C01 | An | 2026-01-08 | Rút | 120.000 |
| A102 | 1 | C01 | An | 2026-01-07 | Nộp | 200.000 |

Bảng sau bước 1NF có grain **một phát sinh trên một tài khoản**. Khóa là `(account_id, entry_no)`; số thứ tự lấy từ vị trí nhóm cột trong bản xuất. `A102` không có dòng số `2` vì không có phát sinh tương ứng. Mã và tên khách vẫn lặp trên các dòng phát sinh.

**Chốt 1NF:** Bỏ nhóm cột lặp để thêm phát sinh bằng **một dòng mới**, không phải thêm cột.

## 2. 2NF — Tách thông tin tài khoản khỏi từng phát sinh

### Vấn đề: Thông tin tài khoản lặp ở từng phát sinh

Giữ `account_id = A101` và đổi `entry_no` từ `1` sang `2`: lần nộp 500.000 đ đổi thành lần rút 120.000 đ, nhưng chủ tài khoản vẫn là `C01` (An). Nếu chỉ muốn biết chủ tài khoản, **không cần biết số phát sinh**.

Để tìm đúng một phát sinh, cần cả mã tài khoản và số phát sinh. Nhưng để biết ai là chủ, chỉ cần mã tài khoản, vì trong bài mỗi tài khoản có đúng một chủ.

### Cách giải quyết: Tách thông tin tài khoản ra khỏi phát sinh

Sau khi đạt 1NF, để đạt **2NF** trong ví dụ này, ta chuyển các cột chỉ cần `account_id` sang `accounts`. Các cột mô tả từng phát sinh như ngày, loại và số tiền ở lại trong `account_entries`.

![Trước 2NF, C01 và An lặp ở hai dòng phát sinh của A101. Sau khi tách, accounts giữ chủ tài khoản một lần, còn account_entries giữ nguyên hai dòng phát sinh.](./images/bank-normalization-2nf.svg)

Hai bảng có grain và khóa khác nhau:

| Bảng | Grain và khóa | Cột còn lại |
|---|---|---|
| `accounts` | Một tài khoản; PK `account_id` | `customer_id`, `customer_name` |
| `account_entries` | Một phát sinh trên một tài khoản; PK `(account_id, entry_no)` | `entry_date`, `entry_type`, `amount`; `account_id` cũng là FK tới `accounts` |

Nếu An mở `A103` nhưng chưa nộp hay rút tiền, có thể lưu `A103` trong `accounts` mà không tạo dòng giả trong `account_entries`. Tuy nhiên, `A101` và `A102` vẫn lưu tên An ở hai dòng tài khoản.

**Chốt 2NF:** Nếu chỉ cần mã tài khoản để biết ai là chủ, hãy lưu mã khách ở bảng tài khoản, không lặp ở từng phát sinh.

## 3. 3NF — Tách tên khách khỏi tài khoản

### Vấn đề: Tên một khách lặp ở nhiều tài khoản

Sau 2NF, `accounts` vẫn lưu tên An trên cả `A101` và `A102`. Nếu sửa tên ở `A101` mà quên `A102`, hai tài khoản của cùng một khách sẽ hiển thị hai tên khác nhau.

Cả `A101` và `A102` đều thuộc khách `C01`. Tên An mô tả **khách `C01`**, không mô tả riêng tài khoản nào.

### Cách giải quyết: Lưu tên trong bảng khách hàng

Để đạt **3NF** trong ví dụ này, chuyển `customer_name` sang `customers`, với PK `customer_id`. `accounts` chỉ giữ `customer_id` làm FK để tìm khách. `account_entries` không đổi.

![Trước 3NF, A101 và A102 đều lưu tên An. Sau khi tách, hai tài khoản chỉ giữ mã C01, còn tên An được lưu ở một dòng trong customers.](./images/bank-normalization-3nf.svg)

Hai tài khoản vẫn trỏ đến cùng mã khách `C01`.

**Chốt 3NF:** Tên khách lưu một lần ở `customers`. Khi An đổi tên, chỉ sửa dòng của `C01`, không sửa từng tài khoản.

## 4. Kiểm chứng sau khi tách

![Mô hình cuối: khách hàng có nhiều tài khoản; tài khoản có nhiều phát sinh. Hai khóa ngoại nối ba bảng; khóa phát sinh gồm mã tài khoản và số phát sinh.](./images/bank-logical-model.svg)

1. Hai tài khoản vẫn thuộc `C01`; `customer_name` chỉ lưu một lần.
2. `A101` vẫn có hai phát sinh với số tiền **500.000 đ** và **120.000 đ**; `A102` vẫn có một phát sinh **200.000 đ**.
3. Khi `JOIN` để xem lịch sử, tên An có thể xuất hiện trên cả ba dòng. Đó là **lặp khi hiển thị**, không phải lưu tên khách ba lần.

## 5. Tóm tắt — Từ một bảng phẳng đến ba bảng

![Luồng chuẩn hóa: bảng Excel phẳng thành một bảng theo phát sinh ở 1NF, tách thành accounts và account_entries ở 2NF, rồi thêm customers ở 3NF để lưu tên khách một lần.](./images/bank-normalization-summary.svg)

| Bước | Có những bảng nào? | Lợi ích trong ví dụ |
|---|---|---|
| **Ban đầu** | Một bảng Excel: mỗi dòng là một tài khoản; các phát sinh nằm trong nhóm cột `txn_1_*`, `txn_2_*`. | Đọc nhanh trong một bảng. Tuy nhiên, phát sinh thứ ba cần thêm cột và tên An được lưu ở hai dòng tài khoản. |
| **1NF** | Vẫn **một bảng**, nhưng mỗi phát sinh là một dòng. Chưa tách bảng. | Có phát sinh mới thì **thêm dòng**, không thêm nhóm cột. |
| **2NF** | **Hai bảng:** `accounts` lưu thông tin tài khoản và chủ tài khoản; `account_entries` lưu từng phát sinh. | Thông tin chủ không lặp ở từng lần nộp/rút. Có thể lưu tài khoản mới **mà không cần tạo phát sinh giả**. |
| **3NF** | **Ba bảng:** `customers` lưu tên khách; `accounts` lưu tài khoản và mã khách; `account_entries` giữ nguyên. | Mỗi khách chỉ lưu tên **một lần**. Khi An đổi tên, chỉ sửa dòng `C01`, dù An có nhiều tài khoản. |

**Chốt bài:** Chuẩn hóa giúp thêm và sửa dữ liệu đúng chỗ, giảm lưu lặp và tránh các bản sao lệch nhau. Khi cần báo cáo, dùng `JOIN` để đọc lại cùng dữ liệu ở mức chi tiết phù hợp.
