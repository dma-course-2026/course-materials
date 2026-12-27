# 04 — Đọc thêm: Lý thuyết chuẩn hóa dữ liệu từ 1NF đến 3NF

Ngân hàng đổi tên một dịch vụ. Vì sao nhân viên phải sửa hàng nghìn phiếu đăng ký, trong khi chỉ có **một dịch vụ** đổi tên?

Để trả lời, ta cần phân biệt ba câu hỏi: **Một ô chứa gì? Thông tin nào cần cả khóa ghép? Thông tin nào được xác định qua một mã khác?** Đây là cách tiếp cận ba dạng chuẩn đầu tiên trong thiết kế cơ sở dữ liệu quan hệ.

## 1. Chuẩn hóa dữ liệu là gì?

**Chuẩn hóa dữ liệu** (normalization) là quá trình tổ chức các cột và bảng dựa trên quan hệ giữa các thuộc tính, nhằm hạn chế việc lưu dư thừa cùng một thông tin và tránh mâu thuẫn khi dữ liệu thay đổi.

Một **dạng chuẩn** (normal form) là tập điều kiện mà một bảng cần thỏa mãn. Ba dạng chuẩn đầu tiên có tính kế thừa: bảng đạt **3NF** cũng phải đạt **2NF** và **1NF**.

Xuyên suốt bài, xét một tình huống giả lập: **ngân hàng tiếp nhận phiếu đăng ký dịch vụ tại chi nhánh**.

| Mã phiếu | Ngày lập | Mã chi nhánh | Tên chi nhánh | Dịch vụ đăng ký và trạng thái |
|---|---|---|---|---|
| R101 | 05/01/2026 | B01 | Trung tâm | SMS: Báo biến động số dư — Đã bật; STMT: Sao kê điện tử — Chờ xử lý |
| R102 | 06/01/2026 | B01 | Trung tâm | SMS: Báo biến động số dư — Chờ xử lý |

Mỗi phiếu được lập tại một chi nhánh và có thể gồm nhiều dịch vụ. Mỗi dịch vụ chỉ xuất hiện một lần trên cùng phiếu. Ngân hàng cần tra cứu **tên hiện tại** của dịch vụ và chi nhánh, không lưu bản chụp tên tại ngày lập phiếu.

### Mô hình dữ liệu ban đầu — Chưa chuẩn hóa (UNF)

Hãy nhìn kỹ dòng `R101`. Mã phiếu, ngày lập và thông tin chi nhánh chỉ xuất hiện một lần. Riêng ô `services` chứa **hai mục đăng ký**, mỗi mục có mã dịch vụ, tên dịch vụ và trạng thái riêng. Khung nét đứt trong hình phóng to nội dung của ô này.

![Mô hình chưa chuẩn hóa: một dòng của bảng service_registrations lưu phiếu R101 tại chi nhánh B01. Trong cùng ô services, SMS đã bật còn STMT đang chờ xử lý.](./images/bank-services-unf-model.svg)

**Nhìn lại cả hai phiếu:** Nếu ngân hàng đổi tên dịch vụ `SMS`, cần sửa những ô nào? Nếu chi nhánh `B01` cũng đổi tên, có thể cập nhật tên mới ở một nơi duy nhất không?

## 2. Bạn sẽ tổ chức dữ liệu này như thế nào?

Ngân hàng muốn chuyển việc quản lý phiếu đăng ký dịch vụ từ Excel sang cơ sở dữ liệu. **Bạn được giao nhiệm vụ thiết kế cách lưu trữ để nhân viên dễ tra cứu, cập nhật và quản lý dữ liệu.**

Hệ thống cần đáp ứng năm yêu cầu:

- Cho phép đăng ký nhiều dịch vụ trên cùng một phiếu.
- Cho phép thêm dịch vụ mới ngay cả khi chưa có khách hàng đăng ký.
- Khi dịch vụ hoặc chi nhánh đổi tên, chỉ cần cập nhật tên ở một nơi.
- Khi xóa một phiếu đăng ký, vẫn giữ được thông tin về các dịch vụ trong danh mục.
- Cho phép tra cứu trạng thái của từng dịch vụ trên từng phiếu.

**Hãy thử phác thảo thiết kế của bạn:**

1. Nếu giữ nguyên bảng Excel ở mục 1, yêu cầu nào sẽ khó đáp ứng? Vì sao?
2. Bạn sẽ tổ chức dữ liệu thành bao nhiêu bảng?
3. Mỗi bảng lưu những thông tin gì? Một dòng đại diện cho gì?
4. Bạn sẽ dùng những cột nào để liên kết các bảng?

<details>
<summary>Gợi ý</summary>

Giả sử bảng phiếu cũng là nơi duy nhất lưu danh mục dịch vụ. Hãy thử thêm, sửa và xóa dữ liệu trên hai phiếu `R101` và `R102`.

| Thao tác | Vấn đề phát sinh |
|---|---|
| **Cập nhật** | Nếu đổi tên `SMS` trên `R101` mà quên `R102`, cùng một mã dịch vụ sẽ có hai tên. Tương tự, nếu chi nhánh `B01` đổi tên, phải sửa cả hai phiếu. |
| **Thêm** | Ngân hàng muốn khai báo một dịch vụ mới nhưng chưa có khách đăng ký. Không có phiếu nào để ghi dịch vụ đó. |
| **Xóa** | Nếu xóa `R101`, ngân hàng mất luôn thông tin về dịch vụ `STMT`, dù dịch vụ này vẫn được cung cấp. |

Chuẩn hóa không có nghĩa là cấm mọi giá trị lặp lại. Hai phiếu cùng ghi `B01` là hợp lý vì cả hai được lập tại đó. Điều cần tránh là phải duy trì **nhiều bản sao của tên hiện tại** của `B01`.

</details>

Để kiểm tra thiết kế của mình, hãy bắt đầu với hai câu hỏi: **Cột nào giúp tìm đúng một dòng? Biết giá trị của cột nào thì xác định được giá trị của cột khác?** Câu trả lời sẽ giúp bạn quyết định nên giữ những cột nào cùng nhau khi áp dụng 1NF, 2NF và 3NF.

## 3. Khóa và sự phụ thuộc giữa các cột

- **Khóa ứng viên** (candidate key) là một cột hoặc tập cột nhận diện duy nhất từng dòng, sao cho bỏ bất kỳ cột nào khỏi khóa thì không còn bảo đảm tính duy nhất.
- **Khóa chính** (primary key, PK) là khóa ứng viên được chọn làm định danh chính. Giá trị khóa chính không được trùng hoặc `NULL`. Nếu khóa gồm nhiều cột, ta gọi đó là **khóa ghép**.
- **Khóa ngoại** (foreign key, FK) là một cột hoặc nhóm cột tham chiếu tới khóa của bảng được liên kết. Ví dụ, mã chi nhánh trên phiếu dùng để tra cứu chi nhánh trong danh mục.

**Phụ thuộc hàm (Functional Dependency)** là một ràng buộc giữa hai tập thuộc tính `X` và `Y` trong một quan hệ, theo đó nếu hai dòng có cùng giá trị trên `X` thì chúng phải có cùng giá trị trên `Y`. Ký hiệu `X → Y`, đọc là **X xác định hàm Y**, hay **Y phụ thuộc hàm vào X**.

Ví dụ, `branch_id → branch_name`: khi đã biết mã `B01`, ta xác định được tên hiện tại của chi nhánh. Ngược lại, `service_code` không xác định được trạng thái đăng ký: cùng là `SMS`, nhưng `R101` đã bật còn `R102` đang chờ.

![So sánh hai phiếu R101 và R102: cùng mã chi nhánh B01 thì tên chi nhánh phải cùng là Trung tâm. Cùng mã dịch vụ SMS nhưng trạng thái khác nhau, nên mã dịch vụ không xác định trạng thái đăng ký.](./images/bank-services-functional-dependency.svg)

Nếu `X` gồm nhiều cột, hai dòng phải trùng **tất cả các cột trong `X`** mới được coi là có cùng giá trị trên `X`. Chẳng hạn, với `X = (request_id, service_code)`, hai dòng `(R101, SMS)` và `(R102, SMS)` chỉ trùng mã dịch vụ, nên trạng thái có thể khác nhau.

Các quy tắc này dựa trên **nghiệp vụ**, không chỉ trên vài dòng mẫu. Chẳng hạn, hai phiếu trong mẫu có ngày lập khác nhau, nhưng một ngày có thể có nhiều phiếu. Vì vậy, ngày lập không phải khóa của phiếu.

## 4. Ba dạng chuẩn đầu tiên

### 4.1. 1NF — Dạng chuẩn thứ nhất (First Normal Form)

**Điều kiện:** Mỗi ô chứa một giá trị đơn của thuộc tính đang xét, không chứa một danh sách hay một nhóm bản ghi con. Giá trị đơn còn gọi là **giá trị nguyên tử** (atomic value).

“Nguyên tử” phụ thuộc vào ý nghĩa của thuộc tính. Ví dụ, `05/01/2026` là một giá trị ngày, dù có thể đọc ra ngày, tháng và năm. Trong khi đó, ô dịch vụ của `R101` chứa **hai mục đăng ký** có trạng thái riêng. Ngân hàng cần tra cứu và cập nhật từng mục độc lập.

**Áp dụng:** Dùng một dòng cho mỗi dịch vụ trên một phiếu, với các cột riêng cho mã, tên và trạng thái dịch vụ.

![Trước 1NF, SMS và STMT nằm chung một ô trên phiếu R101. Sau 1NF, mỗi dịch vụ có một dòng với trạng thái riêng.](./images/bank-services-1nf.svg)

Bảng đầy đủ sau khi tách cả hai phiếu (`CN` là chi nhánh):

| Mã phiếu | Mã dịch vụ | Ngày lập | Mã CN | Tên CN | Tên dịch vụ | Trạng thái |
|---|---|---|---|---|---|---|
| R101 | SMS | 05/01/2026 | B01 | Trung tâm | Báo biến động số dư | Đã bật |
| R101 | STMT | 05/01/2026 | B01 | Trung tâm | Sao kê điện tử | Chờ xử lý |
| R102 | SMS | 06/01/2026 | B01 | Trung tâm | Báo biến động số dư | Chờ xử lý |

Bảng này đạt **1NF**. Khóa là `(request_id, service_code)`, tức **(mã phiếu, mã dịch vụ)**. Tên dịch vụ và ngày lập phiếu vẫn lặp, nhưng mỗi ô đã chứa một giá trị đơn. **1NF chưa giải quyết việc cùng một thông tin được lưu ở nhiều dòng.**

#### Đối chiếu với ví dụ cũ — 1NF

- **Phiếu đăng ký ở mục 2:** Điểm chưa đạt 1NF là ô cuối của `R101` chứa cả `SMS` và `STMT` cùng hai trạng thái riêng. Việc tên `SMS` lặp trên hai phiếu **không phải** lỗi 1NF. Sau khi tách dòng, tên dịch vụ vẫn lặp.
- **[Bài 02 — Tài khoản và phát sinh](./02-bank-normalization-1nf-to-3nf.md):** Hai lần nộp, rút của `A101` nằm ở hai nhóm cột `txn_1_*` và `txn_2_*`. Khác với `R101`, mỗi ô ở đây đã chứa một giá trị đơn. Điểm bất tiện là số thứ tự phát sinh nằm trong **tên cột**. Chuyển số thứ tự vào `entry_no` giúp lưu lần thứ ba bằng một dòng mới. Chỉ riêng việc có cột đánh số chưa đủ để kết luận một bảng vi phạm tính nguyên tử.

### 4.2. 2NF — Dạng chuẩn thứ hai (Second Normal Form)

**Điều kiện:** Bảng đạt 1NF và mỗi thuộc tính không thuộc bất kỳ khóa ứng viên nào phải phụ thuộc vào **toàn bộ** từng khóa ứng viên, không chỉ một phần của khóa.

Nếu chỉ cần một phần của khóa ghép đã xác định được một thuộc tính ngoài khóa, ta có **phụ thuộc một phần** (partial dependency). Đó là điều 2NF loại bỏ.

**Áp dụng:** Với khóa `(request_id, service_code)`, thử lần lượt che đi một trong hai mã. Ta còn biết chắc điều gì?

| Thông tin cần xác định | Chỉ cần mã phiếu? | Chỉ cần mã dịch vụ? | Kết luận |
|---|---|---|---|
| Ngày lập, mã và tên chi nhánh | Có | Không | Chỉ phụ thuộc vào phần mã phiếu. |
| Tên dịch vụ | Không | Có | Chỉ phụ thuộc vào phần mã dịch vụ. |
| Trạng thái đăng ký | Không | Không | Cần cả mã phiếu và mã dịch vụ. |

Biết `R101` chưa đủ để nói dịch vụ đã bật hay chưa. Biết `SMS` cũng chưa đủ. Phải biết **cả cặp** `(R101, SMS)` mới xác định được trạng thái *Đã bật*.

Tách các thuộc tính theo thông tin cần để xác định chúng:

![Trước 2NF, một bảng chứa cả thông tin phiếu, dịch vụ và trạng thái. Sau 2NF, ngày lập và chi nhánh thuộc bảng phiếu, tên thuộc bảng dịch vụ, trạng thái thuộc cặp phiếu–dịch vụ.](./images/bank-services-2nf.svg)

| Bảng sau 2NF | Khóa chính | Các cột ngoài khóa |
|---|---|---|
| `service_requests` — Phiếu | `request_id` | `request_date`, `branch_id`, `branch_name` |
| `bank_services` — Dịch vụ | `service_code` | `service_name` |
| `request_services` — Dịch vụ trên phiếu | `(request_id, service_code)` | `activation_status` |

Trong `request_services`, mỗi phần của khóa ghép đồng thời là một FK: `request_id` tham chiếu đến phiếu và `service_code` tham chiếu đến dịch vụ.

**Vì sao tên chi nhánh vẫn còn trong bảng phiếu?** Bảng này chỉ có một khóa ứng viên là `request_id`, gồm một cột. Không còn vấn đề chỉ dùng một phần của khóa ghép. Nhưng tên chi nhánh vẫn lặp trên nhiều phiếu. Đó là vấn đề tiếp theo.

#### Đối chiếu với ví dụ cũ — 2NF

- **Phiếu đăng ký ở mục 2:** Sau khi tách dòng, tên *Báo biến động số dư* vẫn nằm ở cả `(R101, SMS)` và `(R102, SMS)`. Chỉ cần `SMS` đã biết tên dịch vụ, không cần mã phiếu. Đây là **phụ thuộc một phần**. Tách `bank_services` giải quyết cả ba vấn đề ở mục 2: đổi tên một lần, thêm dịch vụ khi chưa có phiếu và giữ được `STMT` khi xóa phiếu cuối cùng đăng ký dịch vụ đó.
- **[Bài 02 — Tài khoản và phát sinh](./02-bank-normalization-1nf-to-3nf.md):** Hai dòng `(A101, 1)` và `(A101, 2)` đều lưu `C01` và tên An. Chỉ cần `account_id` đã biết chủ tài khoản, không cần `entry_no`. Vì vậy, chuyển thông tin chủ sang `accounts`. Lúc này có thể thêm tài khoản `A103` mà không cần tạo một phát sinh giả.

### 4.3. 3NF — Dạng chuẩn thứ ba (Third Normal Form)

**Điều kiện:** Bảng đạt 2NF và không có thuộc tính ngoài khóa nào phụ thuộc bắc cầu vào khóa qua một tập cột không phải siêu khóa. **Siêu khóa** là bất kỳ tập cột nào đủ để nhận diện duy nhất một dòng, kể cả khi có cột thừa.

**Phụ thuộc bắc cầu** (transitive dependency) trong bảng phiếu thể hiện qua hai quy tắc:

1. `request_id → branch_id`: mã phiếu cho biết phiếu được lập tại chi nhánh nào.
2. `branch_id → branch_name`: mã chi nhánh cho biết tên hiện tại của chi nhánh.

Như vậy, **mã phiếu → mã chi nhánh → tên chi nhánh**. `branch_id` không nhận diện duy nhất một phiếu: cả `R101` và `R102` đều được lập tại `B01`. Nhưng chỉ riêng `branch_id` đã xác định được `branch_name`. Vì vậy, bảng phiếu đạt 2NF nhưng chưa đạt 3NF.

**Áp dụng:** Tách thông tin chi nhánh khỏi bảng phiếu. Hai bảng về dịch vụ giữ nguyên.

![Trước 3NF, R101 và R102 đều lưu tên Trung tâm. Sau 3NF, hai phiếu chỉ tham chiếu mã B01 và tên Trung tâm được lưu một lần trong bảng chi nhánh.](./images/bank-services-3nf.svg)

| `service_requests` — Mã phiếu (PK) | Ngày lập | Mã chi nhánh (FK) |
|---|---|---|
| R101 | 05/01/2026 | B01 |
| R102 | 06/01/2026 | B01 |

| `branches` — Mã chi nhánh (PK) | Tên chi nhánh |
|---|---|
| B01 | Trung tâm |

Khi `B01` đổi tên, chỉ cần cập nhật một dòng trong `branches`. Khi cần hiển thị tên chi nhánh trên từng phiếu, dùng `JOIN` theo `branch_id`. **Tên có thể xuất hiện nhiều lần trong báo cáo mà không phải lưu nhiều lần trong bảng nguồn.**

#### Đối chiếu với ví dụ cũ — 3NF

- **Phiếu đăng ký ở mục 2:** Sau 2NF, đổi tên `SMS` chỉ cần sửa một dòng, nhưng đổi tên `B01` vẫn phải sửa cả `R101` và `R102`. Trong bảng phiếu, **mã phiếu → mã chi nhánh → tên chi nhánh**. Tách `branches` để tên hiện tại của `B01` chỉ lưu một lần.
- **[Bài 02 — Tài khoản và phát sinh](./02-bank-normalization-1nf-to-3nf.md):** Sau 2NF, tên An không còn lặp theo từng phát sinh nhưng vẫn lặp trên hai tài khoản `A101` và `A102`. Trong `accounts`, **mã tài khoản → mã khách → tên khách**. Đây là **phụ thuộc bắc cầu**. Chuyển tên An sang `customers` để chỉ cập nhật dòng `C01` khi khách đổi tên.

## 5. Mô hình dữ liệu sau 3NF

**Muốn xem phiếu `R101` được lập ở đâu và dịch vụ nào còn chờ xử lý, cần đọc những bảng nào?** Sơ đồ dưới đây cho thấy bốn bảng sau khi tách. Ở mỗi đầu đường nối, `1` nghĩa là đúng một, `0..N` là từ không đến nhiều và `1..N` là ít nhất một.

![Mô hình sau 3NF: branches liên kết với service_requests qua branch_id. Bảng request_services nối phiếu với bank_services bằng khóa ghép request_id và service_code, đồng thời lưu trạng thái từng mục đăng ký.](./images/bank-services-3nf-model.svg)

Đọc từ phiếu `R101` theo hai hướng:

- **Tìm chi nhánh:** `service_requests` cho biết phiếu thuộc `B01`. Tra `branches` theo `branch_id` để lấy tên **Trung tâm**.
- **Tìm dịch vụ đang chờ:** `request_services` có hai dòng của `R101`. Chỉ dòng `(R101, STMT)` có trạng thái *Chờ xử lý*. Tra `bank_services` theo `service_code` để lấy tên **Sao kê điện tử**.

Một phiếu có thể đăng ký nhiều dịch vụ và một dịch vụ có thể xuất hiện trên nhiều phiếu. Bảng `request_services` nối hai bên của quan hệ **nhiều–nhiều** này. Trạng thái nằm ở đây vì nó mô tả **một lần đăng ký cụ thể**, không phải toàn bộ phiếu hay bản thân dịch vụ.

## 6. Phân biệt 1NF, 2NF và 3NF

| Dạng chuẩn | Câu hỏi cần đặt ra | Dấu hiệu trong ví dụ ngân hàng |
|---|---|---|
| **1NF** | Một ô đang chứa một giá trị hay cả danh sách các mục riêng biệt? | Phiếu `R101` gộp hai dịch vụ có trạng thái khác nhau trong một ô. |
| **2NF** | Có thuộc tính ngoài khóa nào chỉ cần một phần của khóa ghép để xác định không? | Chỉ cần mã dịch vụ để biết tên dịch vụ, không cần mã phiếu. |
| **3NF** | Có thuộc tính ngoài khóa nào được xác định qua một mã không định danh được dòng không? | Mã chi nhánh xác định tên chi nhánh nhưng không xác định được phiếu. |

**Số bảng không phải tiêu chí của dạng chuẩn.** Muốn phân biệt 2NF và 3NF, hãy nhìn vào dữ kiện dùng để xác định một thuộc tính: đó là **một phần của khóa ghép** hay **một mã khác không đủ để nhận diện dòng**?
