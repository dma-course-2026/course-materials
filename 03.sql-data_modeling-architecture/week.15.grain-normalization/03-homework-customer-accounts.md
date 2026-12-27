# 03 — Homework: Quản lý tài khoản khách hàng

An vừa đổi tên. Ngân hàng đã cập nhật hồ sơ, nhưng khi mở danh sách tài khoản, nhân viên vẫn thấy tên cũ trên một tài khoản tiết kiệm. **Nên lưu tên khách hàng ở đâu để lần sau chỉ cần sửa một lần?**

Bạn được giao chuyển dữ liệu từ một bảng Excel sang PostgreSQL. Hãy thiết kế cách lưu trữ, sau đó dùng `JOIN` để kiểm tra xem có đọc lại được đầy đủ dữ liệu ban đầu không.

**Thời lượng dự kiến:** 90–120 phút. **Core:** hoàn thành các mục 2–5. Bạn chỉ cần giải thích thiết kế bằng quy tắc nghiệp vụ, không cần viết ký hiệu phụ thuộc hàm hay trình bày lần lượt 1NF, 2NF, 3NF.

## 1. Dữ liệu đầu vào

Bảng Excel dưới đây là dữ liệu giả lập tại thời điểm bắt đầu bài tập.

| Mã tài khoản | Loại tài khoản | Mã khách | Tên khách | Mã chi nhánh | Tên chi nhánh |
|---|---|---|---|---|---|
| A101 | Thanh toán | C01 | An | B01 | Hà Nội |
| A102 | Tiết kiệm | C01 | An | B01 | Hà Nội |
| A103 | Thanh toán | C02 | Bình | B01 | Hà Nội |
| A104 | Thanh toán | C03 | Chi | B02 | Đà Nẵng |
| A105 | Tiết kiệm | C03 | Chi | B02 | Đà Nẵng |

**Nạp dữ liệu vào PostgreSQL:** Mở [03-homework-input.sql](./sql/03-homework-input.sql) trong DBeaver và chạy toàn bộ script **một lần** trên database học tập. Câu `SELECT` cuối script phải trả về đúng năm dòng trên, từ `A101` đến `A105`.

Bảng `w15_input.account_export` là bản sao của bảng Excel. Giữ nguyên bảng này để đối chiếu với Q3. Nếu bảng đã có sẵn, chỉ chạy câu `SELECT` cuối script để kiểm tra dữ liệu.

**Quy tắc nghiệp vụ:**

- Mỗi mã tài khoản, mã khách và mã chi nhánh nhận diện duy nhất đối tượng tương ứng. Tên có thể trùng nhau.
- Mỗi tài khoản có một loại và thuộc đúng một khách hàng. Một khách hàng có thể chưa có tài khoản hoặc có nhiều tài khoản.
- Mỗi khách hàng do đúng một chi nhánh quản lý. Một chi nhánh có thể chưa quản lý khách hàng nào hoặc quản lý nhiều khách hàng.
- Ngân hàng chỉ cần tên hiện tại của khách hàng và chi nhánh. Các thông tin trong sáu cột đều bắt buộc khi có đối tượng tương ứng.

## 2. Core — Nhận diện vấn đề

![Ba tình huống độc lập trên bảng Excel: An đổi tên, chi nhánh B03 mở khi chưa có khách và Bình đóng tài khoản A103.](./images/homework-account-changes.svg)

Hãy xét từng tình huống độc lập trên bảng Excel ban đầu. **Chỉ phân tích, không thay đổi dữ liệu mẫu.**

1. Một dòng trong bảng Excel đại diện cho gì? Cột nào giúp tìm đúng một dòng?
2. Những thông tin nào được lưu lặp lại? Nêu ví dụ cụ thể bằng mã trong bảng.
3. Nếu An đổi tên, cần sửa những dòng nào? Điều gì xảy ra nếu chỉ sửa một dòng?
4. Nếu chi nhánh `B03` mới mở và chưa có khách hàng, bạn có thể ghi nhận chi nhánh đó mà không tạo khách hàng hoặc tài khoản giả không? Vì sao?
5. Nếu xóa dòng `A103` khi Bình đóng tài khoản, ngoài thông tin tài khoản, bảng còn mất thông tin gì?

## 3. Core — Thiết kế lại dữ liệu

Tổ chức lại năm dòng Excel sao cho mỗi khách hàng và mỗi chi nhánh chỉ cần cập nhật tên ở một nơi. Thiết kế phải cho phép lưu chi nhánh chưa có khách, lưu khách chưa có tài khoản và giữ hồ sơ khách khi họ đóng tài khoản cuối cùng.

Với **mỗi bảng** bạn đề xuất:

- Đặt tên bảng và trình bày dữ liệu sau khi tách dưới dạng bảng Markdown.
- Viết một câu mô tả grain: “Mỗi dòng đại diện cho…”.
- Chỉ ra khóa chính (PK), khóa ngoại (FK) nếu có và cột được tham chiếu.
- Giải thích vì sao các thông tin này nên nằm cùng bảng. Dùng ít nhất một tình huống ở mục 2 để minh họa cho thiết kế của bạn.

## 4. Core — Triển khai trên PostgreSQL

1. Trên database học tập, tạo schema riêng `w15_homework`. Tạo các bảng theo thiết kế ở mục 3, chọn kiểu dữ liệu và khai báo `PRIMARY KEY`, `FOREIGN KEY`, `NOT NULL` phù hợp.
2. Dùng `INSERT` để nạp dữ liệu vào các bảng bạn thiết kế. Có thể nhập bằng `VALUES` hoặc lấy dữ liệu từ `w15_input.account_export` bằng `INSERT ... SELECT`. Chưa thêm khách hàng ở Q4.
3. Vẽ ERD hoặc chụp sơ đồ từ DBeaver. Hình cần thể hiện tên bảng, các cột, PK, FK và quan hệ một–nhiều. Nếu hình chưa thể hiện rõ bên nào có thể chưa có dòng liên quan, ghi chú dưới hình.

Dùng tên bảng kèm schema trong SQL. Bài này độc lập với `w15_bank` của Bài 01. Nếu `w15_homework` đã tồn tại, kiểm tra dữ liệu trước khi chạy lại; không xóa schema để chạy lại khi chưa xác định nội dung cần giữ.

## 5. Core — Kiểm chứng bằng JOIN

Chạy Q1–Q3 trên dữ liệu ban đầu. Với mỗi truy vấn, ghi **số dòng thực tế** và giải thích **một dòng kết quả đại diện cho gì**.

| Câu | Yêu cầu |
|---|---|
| Q1 | Liệt kê mã khách, tên khách và tên chi nhánh quản lý. Mỗi khách hàng xuất hiện một lần. |
| Q2 | Liệt kê mã tài khoản, loại tài khoản và tên chủ tài khoản. |
| Q3 | Dùng `JOIN` để khôi phục đủ sáu cột theo đúng thứ tự của bảng Excel. Sắp xếp theo mã tài khoản và đối chiếu từng dòng với dữ liệu đầu vào. |
| Q4 | Thêm khách hàng `C04` tên Dung, do `B02` quản lý, chưa mở tài khoản. Sau đó liệt kê **tất cả khách hàng** cùng mã tài khoản và loại tài khoản nếu có. Sắp xếp theo mã khách rồi mã tài khoản. |

**Tự kiểm tra:** Q3 phải khớp cả năm dòng, không thiếu hoặc lặp tài khoản. Ở Q4, Dung có xuất hiện không? Các cột tài khoản của Dung hiển thị gì? Vì sao số dòng kết quả có thể lớn hơn số khách hàng?

## 6. Bài nộp

Tạo thư mục `assignments/w15-customer-accounts/` trong repo học viên, gồm:

- `README.md`: câu trả lời mục 2, thiết kế và dữ liệu mục 3, hình ERD mục 4, thứ tự chạy script đầu vào và `homework.sql`, kết quả tự kiểm tra Q1–Q4.
- `homework.sql`: tạo schema và bảng, nạp dữ liệu, thực hiện Q1–Q4 theo thứ tự. Ghi chú rõ từng câu; đặt lệnh thêm `C04` ngay trước truy vấn Q4.
- `images/`: lưu hình ERD và nhúng vào `README.md` bằng đường dẫn tương đối.

Nộp bằng Pull Request theo [quy định nộp bài của khóa học](https://github.com/dma-course-2026/course-home/blob/main/policies/submission-policy.md).
