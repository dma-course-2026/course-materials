# 01 — Grain: Một dòng đại diện cho gì?

Nhân viên ngân hàng cần trả lời hai câu hỏi về khách An (`C01`): **An có những tài khoản nào? An đã nộp hoặc rút tiền những lần nào?**

**Báo cáo 1 — Danh sách tài khoản của An**

| Tài khoản |
|---|
| A101 |
| A102 |

**Báo cáo 2 — Lịch sử nộp và rút tiền của An**

| Tài khoản | Lần nộp hoặc rút tiền |
|---|---|
| A101 | Nộp 500.000 đ |
| A101 | Rút 120.000 đ |
| A102 | Nộp 200.000 đ |

**Thử trả lời:** Vì sao `A101` xuất hiện một lần ở báo cáo 1 nhưng hai lần ở báo cáo 2?

## 1. Grain: Một dòng đại diện cho gì?

`A101` xuất hiện hai lần ở báo cáo 2 vì có **hai lần khác nhau**: một lần nộp và một lần rút. Đó không phải dữ liệu trùng. Báo cáo 1 có **mỗi dòng là một tài khoản**; báo cáo 2 có **mỗi dòng là một lần nộp hoặc rút tiền**, gọi là một **phát sinh** trong bài này.

**Grain** là cách mô tả **mỗi dòng đại diện cho gì**.

Hình dưới cho thấy quan hệ giữa khách hàng, tài khoản và phát sinh. `1` nghĩa là đúng một; `0..N` nghĩa là có thể không có, có một hoặc có nhiều.

![Trong một ngân hàng, khách hàng có thể có nhiều tài khoản và tài khoản có thể có nhiều phát sinh. Mỗi tài khoản thuộc đúng một khách hàng, mỗi phát sinh thuộc đúng một tài khoản.](./images/bank-customer-account-relationship.svg)

### Vì sao cần nhiều mức grain?

Vì mỗi câu hỏi cần **một mức chi tiết khác nhau**. Giả sử nhân viên ngân hàng đang kiểm tra tiền nộp và rút của An trong mẫu:

- **An đã nộp tổng cộng bao nhiêu?** Xem theo **khách hàng**: An nộp **700.000 đ** trên hai tài khoản.
- **Tiền được nộp vào tài khoản nào?** Xem theo **tài khoản**: `A101` nhận **500.000 đ**, `A102` nhận **200.000 đ**.
- **Khoản rút 120.000 đ là lần nào?** Xem theo **phát sinh**: đó là lần số `2` của `A101`.

![Cùng dữ liệu ở ba mức: tổng theo khách An, tổng theo từng tài khoản và chi tiết từng lần nộp hoặc rút tiền.](./images/bank-grain.svg)

Dòng tổng theo khách cho biết **bao nhiêu**, nhưng không cho biết tiền vào **tài khoản nào**. Dòng tổng theo tài khoản cũng không thay thế được chi tiết **từng lần**. Các số trên là tổng tiền nộp và rút trong mẫu, không phải số dư.

**Nhìn vào hình:** Nếu lưu khách hàng, tài khoản và phát sinh trong ba bảng riêng, mỗi bảng có bao nhiêu dòng? Một dòng của từng bảng đại diện cho gì?

| Bảng | Grain: Một dòng đại diện cho gì? | Số dòng trong mẫu |
|---|---|---:|
| `customers` | Một khách hàng, ví dụ khách `C01`. | 1 |
| `accounts` | Một tài khoản, ví dụ tài khoản `A101`. | 2 |
| `account_entries` | Một phát sinh trên một tài khoản, ví dụ lần nộp 500.000 đ vào `A101`. | 3 |

Ta đã biết mỗi dòng đại diện cho gì. **Vậy dùng cột nào để tìm đúng một dòng?**

## 2. Grain và khóa khác nhau thế nào?

Cùng nhìn vào **bảng `account_entries`** (chỉ hiển thị các cột cần cho ví dụ):

| **`account_id`** (thuộc khóa) | **`entry_no`** (thuộc khóa) | `entry_type` | `amount` (đ) |
|---|---:|---|---:|
| A101 | 1 | Nộp | 500.000 |
| A101 | 2 | Rút | 120.000 |
| A102 | 1 | Nộp | 200.000 |

- **Grain chỉ ý nghĩa của cả dòng:** mỗi dòng là **một phát sinh trên một tài khoản**. Ví dụ, dòng đầu là một lần nộp vào `A101`. Grain không phải một cột trong bảng.
- **Khóa chỉ đúng một dòng:** cặp **`(account_id, entry_no)`** nhận diện duy nhất một phát sinh. `A101` xuất hiện ở hai dòng, và số `1` cũng xuất hiện ở hai dòng. Nhưng cặp `(A101, 1)` chỉ xuất hiện một lần, ở dòng nộp 500.000 đ. Hai cột **cùng tạo thành một khóa ghép**, không phải hai khóa riêng.

![Trên cùng bảng phát sinh, ngoặc đánh dấu hai cột tạo thành khóa ghép. Mũi tên chỉ vào cả dòng nộp 500.000 đ để minh họa grain: một phát sinh trên một tài khoản.](./images/bank-grain-vs-key.svg)

`account_id` nhận diện một tài khoản trong bảng `accounts` và có thể lặp trong bảng phát sinh. Ta dùng cột này để nối một tài khoản với các phát sinh của nó.

Sơ đồ ER dưới đây đặt **grain, khóa chính (PK) và khóa ngoại (FK)** cạnh nhau cho cả ba bảng. Mỗi hộp là một bảng; đường nối cho biết bảng nào liên hệ với bảng nào.

![Sơ đồ ER của customers, accounts và account_entries. Mỗi bảng ghi grain, khóa chính và khóa ngoại nếu có. Hai quan hệ một–nhiều nối khách hàng với tài khoản và tài khoản với phát sinh.](./images/bank-logical-model.svg)

Sơ đồ cho biết có thể nối `accounts` với `account_entries` qua `account_id`. Sau khi nối, **mỗi dòng kết quả còn là một tài khoản hay đã là một phát sinh?**

## 3. Lý thuyết — Grain và JOIN

Ở Tuần 14, một danh mục có thể khớp với nhiều sản phẩm. Tương tự, một tài khoản có thể khớp với nhiều phát sinh. **Hai bảng không cần cùng grain để JOIN.** Muốn biết grain của kết quả, hãy xem **mỗi dòng của từng bên khớp được với bao nhiêu dòng bên kia** theo điều kiện `ON`.

Với `INNER JOIN`, **mỗi cặp khớp tạo một dòng kết quả**. Dùng quy tắc đó để phân biệt ba trường hợp:

| Quan hệ theo điều kiện `ON` | Mỗi dòng của kết quả đại diện cho gì? |
|---|---|
| **1–1:** Mỗi dòng ở cả hai bên khớp tối đa một dòng ở bên kia. | Một cặp khớp; dòng nguồn ở cả hai bên không bị nhân lên. Ví dụ: một tài khoản nối với cấu hình duy nhất của nó. |
| **1–N:** Một dòng bên `1` có thể khớp nhiều dòng bên `N`, nhưng mỗi dòng bên `N` khớp tối đa một dòng bên `1`. | Một dòng **ở grain của bên `N`** cho mỗi dòng khớp. Tài khoản `A101` khớp với hai phát sinh, nên kết quả có hai dòng, mỗi dòng là một phát sinh. |
| **N–N:** Mỗi phía có thể khớp nhiều dòng ở phía kia. | Một **cặp dòng giữa hai bảng**. Nếu `A101` có hai phát sinh và hai yêu cầu hỗ trợ, nối theo `account_id` tạo **4 cặp**, không phải hai phát sinh. |

![Ba quan hệ khi INNER JOIN: 1–1 tạo một cặp minh họa; 1–N nối tài khoản với hai phát sinh; N–N nối hai phát sinh với hai yêu cầu hỗ trợ, tạo bốn cặp.](./images/bank-join-grain-cardinalities.svg)

**1–1 — Xem cấu hình của từng tài khoản.** Giả sử mỗi tài khoản có tối đa một dòng cấu hình thông báo. Nối hai bảng theo `account_id` cho kết quả sau đối với `A101`:

| Tài khoản | Cấu hình thông báo |
|---|---|
| `A101` | Bật |

`A101` khớp một dòng cấu hình nên tạo một dòng kết quả. Grain vẫn là **một tài khoản có cấu hình khớp**.

**1–N — Xem lịch sử phát sinh của tài khoản.** Nối tài khoản với các phát sinh theo `account_id` cho kết quả sau:

| Tài khoản | Phát sinh | Nội dung |
|---|---|---|
| `A101` | `PS1` | Nộp 500.000 đ |
| `A101` | `PS2` | Rút 120.000 đ |

`A101` khớp hai dòng phát sinh nên xuất hiện hai lần. Mỗi dòng là **một phát sinh**, không phải một tài khoản.

**N–N — Vì sao không nên nối hai danh sách chỉ để đếm?** Giả sử `A101` còn có hai yêu cầu hỗ trợ: `YC1` là yêu cầu sao kê, `YC2` là câu hỏi về hạn mức rút tiền. Các yêu cầu được ghi theo tài khoản, không gắn với một lần nộp hoặc rút cụ thể. Nếu chỉ nối qua `account_id`, kết quả gồm bốn cặp:

| Phát sinh | Ghép với `YC1` (xin sao kê) | Ghép với `YC2` (hỏi hạn mức) |
|---|---|---|
| `PS1` — Nộp 500.000 đ | `PS1–YC1` | `PS1–YC2` |
| `PS2` — Rút 120.000 đ | `PS2–YC1` | `PS2–YC2` |

Bốn cặp chỉ có nghĩa là các dòng **cùng thuộc tài khoản `A101`**. Chúng không cho biết yêu cầu nào liên quan đến phát sinh nào.

Với `LEFT JOIN`, ngoài các cặp khớp, kết quả còn có **một dòng cho mỗi dòng bên trái không khớp**, với cột bên phải là `NULL`. Ví dụ, một tài khoản chưa phát sinh vẫn có một dòng kết quả, nhưng dòng đó không đại diện cho một phát sinh.

**Cách xác định grain của JOIN:** Viết trước **“Kết quả cần một dòng cho mỗi…”**, đọc `ON` để dự đoán các cặp khớp, rồi so sánh grain thực tế với grain cần có. Một truy vấn có thể ghép đúng tài khoản với phát sinh nhưng vẫn không phù hợp nếu báo cáo yêu cầu **một dòng mỗi tài khoản**.

## 4. Thực hành — Dự đoán grain và kiểm chứng bằng SQL

Mở SQL Editor trong DBeaver trên database học tập. Nếu chưa có schema `w15_bank`, chạy [script tạo dữ liệu mẫu](./sql/00-setup-bank-demo.sql) một lần.

Với mỗi câu, hãy dự đoán **một dòng đại diện cho gì** và **có bao nhiêu dòng**, rồi mở gợi ý để chạy truy vấn của chính câu đó.

### Tình huống 1 — Danh sách tài khoản

**Tình huống:** Nhân viên ngân hàng muốn biết An có những tài khoản nào.

**Câu hỏi:** Có cần nối với bảng phát sinh không? Nếu lấy số dòng của báo cáo lịch sử nộp/rút để đếm tài khoản, sai ở đâu?

<details>
<summary>Gợi ý</summary>

Chỉ cần đọc `accounts`, không cần JOIN.

```sql
SELECT account_id
FROM w15_bank.accounts
WHERE customer_id = 'C01'
ORDER BY account_id;
```

**Kết quả — 2 dòng, mỗi dòng là một tài khoản:**

| `account_id` |
|---|
| `A101` |
| `A102` |

![Danh sách tài khoản có hai dòng A101 và A102; lịch sử có ba dòng vì A101 có hai phát sinh.](./images/bank-practice-count-accounts.svg)

**Dễ nhầm:** Lấy 3 dòng lịch sử làm 3 tài khoản. Số 3 đúng nếu đang đếm **phát sinh**, nhưng sai nếu đang đếm **tài khoản**: `A101` bị đếm hai lần.

</details>

### Tình huống 2 — Lịch sử nộp và rút tiền

**Tình huống:** Nhân viên muốn xem từng lần An nộp hoặc rút tiền, kèm mã tài khoản.

**Câu hỏi:** Nếu `INNER JOIN` tài khoản với phát sinh, `A101` xuất hiện mấy lần? Hai dòng có cùng mã `A101` có phải dữ liệu trùng không?

<details>
<summary>Gợi ý</summary>

Nối `accounts` với `account_entries` theo `account_id` để lấy từng phát sinh.

```sql
SELECT a.account_id, e.entry_no, e.entry_type, e.amount
FROM w15_bank.accounts AS a
INNER JOIN w15_bank.account_entries AS e
    ON a.account_id = e.account_id
WHERE a.customer_id = 'C01'
ORDER BY a.account_id, e.entry_no;
```

**Kết quả — 3 dòng, mỗi dòng là một phát sinh:**

| `account_id` | `entry_no` | `entry_type` | `amount` (đ) |
|---|---:|---|---:|
| `A101` | 1 | Nộp | 500000 |
| `A101` | 2 | Rút | 120000 |
| `A102` | 1 | Nộp | 200000 |

![A101 nối với lần nộp số 1 và lần rút số 2; A102 nối với lần nộp số 1.](./images/bank-practice-join-history.svg)

**Dễ nhầm:** Thấy `A101` lặp rồi bỏ một dòng cho “hết trùng”. Hai dòng có cùng mã tài khoản nhưng khác `entry_no`. Bỏ một dòng sẽ làm mất một lần nộp hoặc rút có thật trong mẫu.

</details>

### Tình huống 3 — Tài khoản chưa có lần rút

**Tình huống:** Báo cáo cần hiển thị tất cả tài khoản của An và các lần **rút tiền** nếu có. `A102` đã có một lần nộp nhưng chưa có lần rút.

**Câu hỏi:** Dùng `INNER JOIN` hay `LEFT JOIN` để giữ `A102`? Dòng của `A102` sẽ hiển thị gì?

<details>
<summary>Gợi ý</summary>

Dùng `LEFT JOIN` để giữ tất cả tài khoản. Thêm `e.entry_type = 'Rút'` vào `ON` để chỉ ghép các lần rút; `WHERE` chọn tài khoản của An.

```sql
SELECT a.account_id, e.entry_no, e.amount
FROM w15_bank.accounts AS a
LEFT JOIN w15_bank.account_entries AS e
    ON a.account_id = e.account_id
   AND e.entry_type = 'Rút'
WHERE a.customer_id = 'C01'
ORDER BY a.account_id, e.entry_no;
```

**Kết quả — 2 dòng:** một lần rút của `A101` và một dòng giữ `A102`.

| `account_id` | `entry_no` | `amount` (đ) |
|---|---:|---:|
| `A101` | 2 | 120000 |
| `A102` | `NULL` | `NULL` |

![INNER JOIN chỉ trả lần rút của A101. LEFT JOIN giữ thêm A102, dù không có lần rút khớp.](./images/bank-practice-keep-empty-account.svg)

**Dễ nhầm:** `NULL` nghĩa là `A102` **không có lần rút khớp**, không phải là tài khoản chưa từng phát sinh hay có lần rút bằng 0.

</details>

Các câu `JOIN` trên dùng bảng đã có **mỗi phát sinh một dòng**. Nếu Excel lại lưu phát sinh theo nhóm cột “phát sinh 1”, “phát sinh 2”, **làm sao thêm phát sinh thứ ba mà không thêm cột?** [Bài 02 — Chuẩn hóa từ 1NF đến 3NF](./02-bank-normalization-1nf-to-3nf.md) bắt đầu từ câu hỏi này.
