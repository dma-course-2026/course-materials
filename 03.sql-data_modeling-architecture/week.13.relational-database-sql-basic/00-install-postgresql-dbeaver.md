# 00 — Cài đặt PostgreSQL và DBeaver

## Mục tiêu và cách sử dụng

Sau hướng dẫn này, học viên có thể cài PostgreSQL, kết nối bằng DBeaver và chạy SQL kiểm tra.

**Windows là nền tảng demo chính.** Làm lần lượt các mục 1–8, không cần chuyển qua lại giữa các mục. Nếu dùng macOS hoặc Ubuntu, tại các bước có hướng dẫn riêng, mở phần tương ứng rồi tiếp tục mục kế tiếp.

```text
Hiểu mô hình → Cài PostgreSQL → Cài DBeaver → Kết nối quản trị
→ Tạo user/database → Kết nối học tập → Chạy SQL → Checklist
```

Chuẩn bị máy có quyền cài phần mềm và Internet để tải bộ cài/driver. Dùng PostgreSQL ổn định còn được hỗ trợ; nếu giảng viên chỉ định phiên bản, ưu tiên phiên bản đó. Nếu máy đã có PostgreSQL, kiểm tra bản hiện có trước khi cài thêm.

## 1. Hiểu môi trường trước khi cài

### Client → driver → hệ quản trị cơ sở dữ liệu

![DBeaver là client kết nối nhiều hệ quản trị thông qua JDBC driver tương ứng](./images/dbeaver-client-drivers.svg)

- **DBeaver là client:** giao diện để viết, gửi SQL và xem kết quả.
- **JDBC driver là cầu nối:** thư viện nằm trong DBeaver, giúp giao tiếp với hệ quản trị tương ứng. Mỗi loại hệ quản trị cần driver phù hợp.
- **PostgreSQL là hệ quản trị phía sau:** lưu dữ liệu, xử lý SQL và trả kết quả. MySQL và SQL Server là các lựa chọn khác mà DBeaver cũng hỗ trợ.

> Khóa học chỉ dùng **PostgreSQL và PostgreSQL JDBC driver**, không cần cài các hệ quản trị khác hoặc Docker. Mỗi connection hướng tới một nơi cụ thể, không gửi SQL đồng thời tới tất cả các server trong hình.

### Cấu hình của khóa học

![DBeaver kết nối PostgreSQL trên máy cá nhân](./images/postgresql-dbeaver-connection.svg)

| Khái niệm | Hiểu đơn giản | Ví dụ |
|---|---|---|
| **Server** | Chương trình PostgreSQL đang chạy, có thể quản lý nhiều database | Server trên máy bạn tại `localhost:5432` |
| **Database** | Cơ sở dữ liệu riêng trên server; bên trong có các schema | `dma_course` |
| **Schema** | Không gian tên để tổ chức bảng và các đối tượng trong một database | `public` trong `dma_course` |
| **Table** | Bảng lưu dữ liệu theo dòng và cột, thuộc một schema | `public.setup_check_students` ở mục 7 |
| **User** | Tài khoản đăng nhập và được cấp quyền thao tác | `dma` là user học tập |
| **Connection** | Cấu hình DBeaver dùng để kết nối tới database bằng một user | Connection tên `DMA Course - local` |

`localhost` nghĩa là **chính máy bạn**; `5432` là port kết nối mặc định. Có thể đọc cấu hình thành một câu:

> DBeaver kết nối tới **server** `localhost:5432`, mở **database** `dma_course`, đăng nhập bằng **user** `dma`.

Tên connection do bạn tự đặt. Xóa connection hoặc đóng DBeaver **không xóa dữ liệu**; dữ liệu vẫn do PostgreSQL lưu trữ. User PostgreSQL cũng không mặc nhiên là tài khoản Windows/macOS/Linux.

### PostgreSQL server → database → schema → table

![Một PostgreSQL server quản lý nhiều database; database chứa schema, schema chứa bảng](./images/postgresql-server-databases.svg)

Đọc mô hình từ ngoài vào trong:

1. **PostgreSQL** là phần mềm hệ quản trị. Khi được khởi động, **server PostgreSQL** tiếp nhận kết nối và quản lý các database; ở máy học tập là `localhost:5432`.
2. **Database** là một cơ sở dữ liệu cụ thể trên server. `postgres` và `dma_course` là hai database khác nhau, không phải hai server. Một kết nối làm việc với một database tại một thời điểm.
3. **Schema** là lớp tổ chức **bên trong một database**, có thể hình dung như ngăn chứa để nhóm bảng. Một database có thể có nhiều schema; `public` là schema có sẵn trong database thông thường mới tạo. Bài này dùng `public`, chưa cần tạo schema khác.
4. **Table** là nơi lưu các dòng và cột dữ liệu, thuộc một schema. Mục 7 sẽ tạo bảng `setup_check_students` trong schema `public` của database `dma_course`.

Ví dụ đọc tên bảng:

```text
public.setup_check_students
────── ────────────────────
schema tên bảng
```

Tên `public.setup_check_students` có nghĩa là **bảng `setup_check_students` trong schema `public` của database đang kết nối**. Tên database không nằm trong tên hai phần này: trước khi chạy SQL, vẫn phải kiểm tra connection đang mở đúng `dma_course`.

Trong DBeaver, khi đã tạo database và bảng, tìm theo cây thường có dạng **connection → database → Schemas → public → Tables → setup_check_students**. Tùy phiên bản/cấu hình, cấp database có thể không hiện riêng; việc tạo bảng và kiểm tra cây sẽ thực hiện ở mục 7, chưa cần thao tác lúc này.

**Tránh nhầm:** schema ở đây là không gian tên, không phải bảng hay sơ đồ ERD. Tên `public` cũng **không có nghĩa là dữ liệu được công khai lên Internet**; quyền truy cập vẫn do PostgreSQL quản lý.

## 2. Cài và khởi động PostgreSQL

**Chỉ làm theo hệ điều hành của bạn.** Windows đọc hướng dẫn ngay dưới đây; macOS/Ubuntu mở phần thu gọn tương ứng. Hoàn tất rồi tiếp tục mục 3.

### Windows — Installer

1. Truy cập <https://www.postgresql.org/download/windows/> → **Download the installer** → tải bộ cài phù hợp với máy.
2. Mở bộ cài, giữ thư mục mặc định. Chọn **PostgreSQL Server** và **Command Line Tools**; có thể bỏ **pgAdmin 4** và **Stack Builder** vì bài học không cần.
3. Đặt mật khẩu cho user quản trị `postgres` và ghi nhớ. Không đưa mật khẩu quản trị vào Git hoặc ảnh chụp.
4. Giữ port `5432`, locale mặc định và hoàn tất wizard.
5. Nếu cửa sổ **Stack Builder** tự mở, chọn **Cancel**. Đây là công cụ cài tiện ích bổ sung, không phải bước khởi động server.

**Kiểm tra server đang chạy:**

- Nhấn **Windows + R** → nhập `services.msc` → **Enter**.
- Tìm service dạng `postgresql-x64-<phiên-bản>`.
- Trạng thái **Running** nghĩa là đã chạy; nếu đang dừng, nhấp chuột phải → **Start**.

PostgreSQL trên Windows thường tự khởi động cùng máy. Giữ mặc định này trong buổi thực hành đầu tiên.

<details>
<summary>macOS — Cài bằng Postgres.app</summary>

1. Truy cập <https://postgresapp.com/> và tải bản phù hợp với macOS/kiến trúc máy.
2. Chuyển ứng dụng vào **Applications**, sau đó mở **Postgres.app**.
3. Chọn **Initialize** nếu được yêu cầu.
4. Kiểm tra trạng thái **Running** và ghi lại port, mặc định là `5432`.

Nếu máy đã dùng PostgreSQL qua Homebrew, không khởi động thêm Postgres.app trên cùng port. Nhờ giảng viên kiểm tra bản hiện có.

Chưa cần mở `psql` ở bước này. Tiếp tục mục 3 để cài DBeaver.

</details>

<details>
<summary>Linux Ubuntu/Debian — Cài bằng apt</summary>

Các lệnh này dành cho Ubuntu/Debian dùng `systemd`, không áp dụng nguyên xi cho mọi distro Linux.

Trên Ubuntu, nhấn **Ctrl + Alt + T** mở Terminal và chạy từng lệnh:

```bash
sudo apt update
sudo apt install postgresql postgresql-client
sudo systemctl enable --now postgresql
```

Nếu được hỏi có tiếp tục không, nhập `Y` → **Enter**. `sudo` yêu cầu mật khẩu tài khoản **Ubuntu**; khi nhập mật khẩu, Terminal không hiển thị ký tự.

Kiểm tra server:

```bash
pg_isready -h localhost -p 5432
```

Kết quả mong đợi:

```text
localhost:5432 - accepting connections
```

Nếu không nhận kết nối, dừng ở đây và xem phần lỗi thường gặp ở cuối tài liệu hoặc nhờ giảng viên hỗ trợ. Chưa cần mở `psql`; tiếp tục mục 3 khi server đã hoạt động.

Với WSL, máy không dùng `systemd` hoặc distro khác, cần kiểm tra cách khởi động phù hợp. Hướng dẫn chính thức: <https://www.postgresql.org/download/linux/>.

</details>

> Nếu port `5432` đã được dùng, có thể máy đã có server khác. Không tự gỡ hoặc xóa bản đang dùng cho công việc. Nếu được hướng dẫn dùng port khác, thay `5432` bằng port thực tế trong tất cả bước tiếp theo.

## 3. Cài DBeaver Community

1. Truy cập <https://dbeaver.io/download/>.
2. Chọn **Community**, tải bản đúng hệ điều hành và kiến trúc máy.
3. Cài rồi mở DBeaver. Trên Windows, giữ các tùy chọn cài đặt mặc định.

Trên macOS, chọn đúng bản Apple Silicon hoặc Intel và chuyển ứng dụng vào **Applications** theo hướng dẫn bộ cài.

<details>
<summary>Ubuntu — Cài DBeaver từ file .deb</summary>

1. Tải gói **Linux Debian package (.deb)** đúng kiến trúc máy.
2. Trong ứng dụng **Files**, mở thư mục chứa file vừa tải, thường là **Downloads**.
3. Nhấp chuột phải vùng trống → **Open in Terminal**.
4. Chạy lệnh sau, thay tên minh họa bằng tên file thực tế:

```bash
sudo apt install ./ten-file-dbeaver.deb
```

Có thể gõ đầu tên file rồi nhấn **Tab** để gợi ý. Nếu có nhiều file, kiểm tra đúng file vừa tải.

Sau khi cài, mở menu ứng dụng và tìm **DBeaver**. Không chạy DBeaver bằng `sudo`. Nếu cài thất bại, giữ thông báo lỗi để nhờ hỗ trợ, không tải gói thay thế từ nguồn không rõ.

</details>

## 4. Mở kết nối quản trị

Kết nối quản trị chỉ dùng để tạo tài khoản và database học tập ở bước kế tiếp.

### Windows — Tạo connection và tải driver

1. Trong DBeaver chọn **Database → New Database Connection**.
2. Chọn **PostgreSQL** → **Next**.
3. Điền thông tin:

| Trường | Giá trị |
|---|---|
| Host | `localhost` |
| Port | `5432` hoặc port thực tế |
| Database | `postgres` |
| Username | `postgres` |
| Password | Mật khẩu quản trị đã đặt khi cài |

`postgres` ở ô **Database** và **Username** lần lượt là tên database và tên user: hai đối tượng khác nhau có cùng tên.

4. Chọn **Test Connection**. Lần đầu, nếu xuất hiện **Download driver files**, giữ thư viện mặc định và chọn **Download**. Máy cần Internet.
5. Đợi tải xong, chọn **Test Connection** lại nếu DBeaver chưa tự kiểm tra.
6. Khi thông báo **Connected** xuất hiện, đóng thông báo và chọn **Finish**. Đặt tên connection là `PostgreSQL - setup admin` khi lưu hoặc đổi tên sau khi lưu.

![DBeaver kết nối thành công đến PostgreSQL local bằng tài khoản quản trị postgres](./images/dbeaver-postgresql-connection-success.png)

Phiên bản server/driver và thời gian kết nối có thể khác ảnh. Nếu không có yêu cầu tải mà kết nối thành công, driver đã có sẵn. Không cần tự tải file `.jar` hoặc cài Java riêng trong quy trình thông thường.

Nhấp chuột phải connection `PostgreSQL - setup admin` → **SQL Editor → New SQL Script**. Giữ cửa sổ này để làm mục 5.

<details>
<summary>macOS — Mở phiên quản trị trong Postgres.app thay cho connection quản trị Windows</summary>

Trong Postgres.app, nhấp đúp vào một database hiển thị để mở Terminal với `psql`. Tài khoản mặc định thường trùng username macOS, không phải `postgres`.

Nếu macOS hỏi quyền truy cập local, chỉ cho phép ứng dụng bạn tin cậy. Nếu không mở được, gửi thông báo lỗi cho giảng viên; không tự sửa cấu hình xác thực.

Giữ phiên `psql` để nhập SQL ở mục 5. Chưa cần tạo connection quản trị trong DBeaver.

</details>

<details>
<summary>Ubuntu/Debian — Mở phiên quản trị bằng Terminal thay cho connection quản trị Windows</summary>

Mở Terminal và chạy:

```bash
sudo -u postgres psql -p 5432 -d postgres
```

Thay port nếu máy dùng port khác. Khi thấy dấu nhắc dạng `postgres=#`, bạn đã vào `psql` và có thể nhập SQL. **Không gõ lại dấu nhắc này.**

Giữ phiên để làm mục 5. Không cần đặt mật khẩu cho tài khoản quản trị `postgres` theo cách này.

</details>

## 5. Tạo tài khoản và database học tập — Chỉ làm một lần

**Hiểu hai đối tượng sắp tạo:**

- **Database:** cơ sở dữ liệu cụ thể trên server, bên trong tổ chức bảng qua schema như mô hình ở mục 1. Bước này tạo database `dma_course` với schema `public` có sẵn, không cài thêm một server.
- **Role:** đối tượng dùng để quản lý quyền trong PostgreSQL. Role có `LOGIN` là tài khoản đăng nhập, thường gọi là **user**. Ở đây tạo role `dma` có `LOGIN` để học viên kết nối bằng DBeaver.

Chạy SQL trong cửa sổ vừa mở ở mục 4: **SQL Editor** trên Windows hoặc **psql** trên macOS/Ubuntu, không nhập SQL trực tiếp vào Terminal thông thường.

Chạy từng câu riêng biệt, theo thứ tự:

```sql
CREATE ROLE dma
WITH LOGIN PASSWORD 'dma2026';
```

```sql
CREATE DATABASE dma_course
OWNER dma;
```

**Trong DBeaver:** bôi chọn từng câu SQL rồi nhấn **Ctrl + Enter** trên Windows; đợi thông báo thành công mới chạy câu tiếp theo.

**Trong psql:** nhập mỗi câu đầy đủ, gồm dấu `;`, rồi nhấn **Enter**.

Kết quả cần là thông báo hoàn thành không có lỗi; `psql` thường hiển thị `CREATE ROLE` và `CREATE DATABASE`.

- `WITH LOGIN` cho phép `dma` đăng nhập; `PASSWORD` đặt mật khẩu. `CREATE USER` cũng có thể tạo tài khoản đăng nhập, nhưng bài này chỉ dùng `CREATE ROLE ... WITH LOGIN`, không chạy thêm một lệnh tạo user trùng tên.
- `OWNER dma` đặt `dma` làm chủ sở hữu database `dma_course`, **không cấp quyền quản trị toàn server**.
- Nếu dùng `psql`, nhập `\q` để thoát sau khi hoàn thành. Trên Windows, có thể đóng tab SQL quản trị.

> Mật khẩu mẫu `dma2026` chỉ dùng cho **local lab**. Không dùng cho môi trường công việc, không mở database ra Internet hoặc tắt xác thực để chữa lỗi.

## 6. Tạo connection học tập trong DBeaver

Tất cả hệ điều hành thực hiện cùng cách: **Database → New Database Connection → PostgreSQL** rồi nhập:

| Trường | Giá trị |
|---|---|
| Connection name | `DMA Course - local` |
| Host | `localhost` |
| Port | `5432` hoặc port thực tế |
| Database | `dma_course` |
| Username | `dma` |
| Password | `dma2026` |

Chọn **Test Connection** → **Finish**, đặt tên connection như trên khi lưu hoặc đổi tên sau khi lưu.

Trên macOS/Ubuntu, nếu đây là lần đầu tạo connection PostgreSQL trong DBeaver, chọn **Download** khi được hỏi tải driver rồi kiểm tra kết nối lại. Windows đã tải driver ở mục 4 thường không cần tải lần nữa.

Kết nối thành công sẽ hiển thị **Connected** như ảnh dưới, với database `dma_course` và username `dma`. Phiên bản server/driver và thời gian kết nối có thể khác trên máy bạn.

![DBeaver kết nối thành công tới database dma_course bằng tài khoản học tập dma](./images/dbeaver-dma-course-connection-success.png)

Từ đây chỉ dùng **`DMA Course - local`** để làm bài, không dùng connection quản trị.

## 7. Chạy SQL kiểm tra

Nhấp chuột phải `DMA Course - local` → **SQL Editor → New SQL Script**. Chọn từng câu SQL rồi dùng **Execute SQL Statement**; xem kết quả ở vùng kết quả bên dưới editor. Dấu `;` kết thúc một câu SQL.

### Kiểm tra đúng database và user

```sql
SELECT
    current_database() AS database_name,
    current_user AS user_name,
    version() AS postgresql_version;
```

Kết quả có một dòng: `database_name` là `dma_course`, `user_name` là `dma`, còn phiên bản tùy máy.

### Tạo bảng thử và đọc dữ liệu

Đây là dữ liệu giả lập: mỗi dòng là một học viên, mã `student_id` không trùng. Chưa cần ghi nhớ cú pháp tạo bảng; mục tiêu là xác nhận môi trường hoạt động. `student_name` bắt buộc có giá trị, còn `group_id` có thể để trống.

Các câu bên dưới dùng tên đầy đủ `public.setup_check_students` để chỉ rõ schema `public`. Nếu chỉ viết tên bảng, PostgreSQL tìm schema theo cấu hình của phiên; ở bước đầu nên ghi rõ schema để tránh nhầm.

Chạy lần lượt từng câu:

```sql
CREATE TABLE public.setup_check_students (
    student_id INTEGER PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    group_id INTEGER
);
```

```sql
INSERT INTO public.setup_check_students (student_id, student_name, group_id)
VALUES
    (1, 'Nguyen Van A', 1),
    (2, 'Tran Thi B', 2);
```

```sql
SELECT student_id, student_name, group_id
FROM public.setup_check_students
ORDER BY student_id;
```

Kết quả mong đợi:

| student_id | student_name | group_id |
|---:|---|---:|
| 1 | Nguyen Van A | 1 |
| 2 | Tran Thi B | 2 |

Trong cây **Database Navigator** của DBeaver, mở schema **public → Tables**, nhấp chuột phải **Tables → Refresh** nếu cần. Bạn sẽ thấy bảng `setup_check_students`; đây là bảng thuộc schema `public`, không phải một database mới.

Sau khi kiểm tra, chỉ xóa bảng thử bằng câu sau. Lệnh này không xóa schema `public`, database `dma_course` hoặc server PostgreSQL:

```sql
DROP TABLE public.setup_check_students;
```

## 8. Checklist hoàn thành

### Core — Bắt buộc

- [ ] PostgreSQL đang chạy, DBeaver đã cài và tải được driver.
- [ ] Tạo được user `dma` và database `dma_course`.
- [ ] Connection `DMA Course - local` kết nối thành công.
- [ ] Query kiểm tra trả đúng database/user.
- [ ] Phân biệt được server, database, schema và table; tìm được bảng thử trong `dma_course → public → Tables` trước khi xóa.
- [ ] Đọc được hai dòng dữ liệu thử và đã xóa bảng thử.

**Minh chứng tự kiểm tra:** ảnh query database/user/phiên bản và ảnh kết quả hai dòng; không để lộ mật khẩu hoặc thông tin riêng. Nếu cần nộp, làm theo quy định nộp bài hiện hành.

### Stretch — Tùy chọn

Đóng rồi mở lại DBeaver, kết nối `DMA Course - local` và chạy lại query kiểm tra database/user. Giải thích dữ liệu được lưu bởi thành phần nào trong mô hình.

## Tra cứu khi cần

### Windows: bật/tắt server, locale và vị trí dữ liệu

- **Dừng server:** mở `services.msc` → chọn service PostgreSQL → **Stop**.
- **Chỉ bật khi học:** nhấp đúp service → đổi **Startup type** từ **Automatic** sang **Manual** → **Apply**. Sau đó cần **Start** khi server đang dừng; không chọn **Disabled**.
- **Locale:** thiết lập ngôn ngữ/vùng, ảnh hưởng so sánh và sắp xếp chuỗi; không phải encoding. Giữ locale mặc định; database nên dùng UTF-8 để lưu tiếng Việt.
- **Vị trí dữ liệu** thường là `C:\Program Files\PostgreSQL\<phiên-bản>\data\`. Kiểm tra chính xác bằng connection quản trị:

```sql
SHOW data_directory;
```

Tắt service hoặc khởi động lại máy không làm mất dữ liệu. Không sửa/xóa file trong thư mục `data`; sao lưu/chuyển máy bằng backup/restore, không copy thư mục này khi server đang chạy.

### Lỗi kết nối hoặc PostgreSQL chưa chạy

- Kiểm tra host `localhost`, đúng port và PostgreSQL đang chạy.
- **Windows:** kiểm tra service như mục 2.
- **macOS:** mở Postgres.app, chọn **Start** nếu đang dừng.
- **Ubuntu:** chạy `sudo systemctl start postgresql`, rồi `pg_isready -h localhost -p 5432`. Nếu vẫn lỗi, chạy `pg_lsclusters` và gửi kết quả cho giảng viên; không tự xóa hoặc tạo lại cluster.

Không cần tắt firewall hoặc mở port Internet để kết nối local.

### Sai mật khẩu hoặc đăng nhập thất bại

- Connection quản trị Windows dùng `postgres` với mật khẩu lúc cài.
- Connection học tập dùng `dma` / `dma2026`; kiểm tra không có khoảng trắng thừa và mục 5 đã hoàn thành trên đúng server.
- Ubuntu gặp `Peer authentication failed`: mở quản trị bằng `sudo -u postgres psql -p 5432 -d postgres`. Connection DBeaver học tập vẫn dùng host `localhost` và mật khẩu.
- Quên mật khẩu quản trị: nhờ giảng viên hỗ trợ, không đổi cấu hình xác thực sang `trust`.

### Không tải được driver

Nếu không thấy cửa sổ tải hoặc driver báo thiếu: **Database → Driver Manager → PostgreSQL → Edit → Libraries → Download/Update → Download**, giữ cấu hình mặc định rồi thử kết nối lại. Tên nút có thể khác theo phiên bản.

Không cần **Add File** hoặc tự tìm `.jar`. Nếu mạng/proxy chặn tải, gửi thông báo lỗi cho giảng viên.

### Lỗi khi chạy SQL

| Thông báo | Cách xử lý |
|---|---|
| `CREATE DATABASE cannot run inside a transaction block` | Bật Auto-commit và chạy riêng câu `CREATE DATABASE`. Nếu đã có transaction đang mở, nhờ giảng viên hỗ trợ kết thúc/rollback trước khi thử lại. |
| `role ... already exists` / `database ... already exists` | Bước khởi tạo có thể đã chạy; thử connection học tập, không xóa user/database cũ. |
| `relation ... already exists` / trùng khóa chính | Có thể đã chạy lại tạo bảng/thêm dữ liệu. Kiểm tra bằng `SELECT`; chỉ dọn bảng thử nếu cần làm lại. |
| `permission denied for schema public` | Kiểm tra đúng database `dma_course`, user `dma` và database đã được tạo với `OWNER dma`. Không cấp superuser để chữa lỗi. |

Đối chiếu thông báo lỗi bạn gặp với bảng trên để chọn cách xử lý.

### Khi cần hỗ trợ

Gửi hệ điều hành/phiên bản/kiến trúc máy (Linux ghi rõ distro), port, bước gặp lỗi và nguyên thông báo lỗi. Ảnh chụp phải che mật khẩu và thông tin riêng.

> Vị trí nút/menu có thể thay đổi theo phiên bản.
