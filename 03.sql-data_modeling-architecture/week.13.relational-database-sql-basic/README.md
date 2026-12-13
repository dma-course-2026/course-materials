# Tuần 13 — Cơ sở dữ liệu quan hệ và SQL cơ bản

## Mục tiêu bài học

- Phân biệt các loại dữ liệu, hiểu vai trò của RDBMS, PostgreSQL và SQL.
- Phân biệt PostgreSQL server, database, schema và table; kết nối và kiểm tra môi trường bằng DBeaver.
- Tạo, thay đổi và xóa bảng bằng DDL; chọn kiểu dữ liệu và ràng buộc cơ bản.
- Thực hiện CRUD bằng SQL trên **một bảng**: thêm, đọc, sửa và xóa dòng.
- Lọc, sắp xếp, giới hạn kết quả và kiểm tra phạm vi trước khi sửa/xóa dữ liệu.

## Nội dung

| Bài | Nội dung |
|---|---|
| [00 — Cài đặt PostgreSQL và DBeaver](./00-install-postgresql-dbeaver.md) | Chuẩn bị trước buổi học: cài đặt, kết nối, phân biệt server/database/schema/table và kiểm tra môi trường |
| [01 — Từ dữ liệu đến RDBMS và SQL](./01-data-types-relational-databases-sql.md) | Phân loại dữ liệu, nhu cầu quản lý, bảng/dòng/cột và khóa chính |
| [02 — Tổng quan SQL](./02-sql-overview.md) | Vai trò SQL, nhóm lệnh và cách đọc một câu SQL đơn giản |
| [03 — DDL cơ bản](./03-ddl-basics-postgresql.md) | Kiểu dữ liệu, ràng buộc, `CREATE TABLE`, `ALTER TABLE`, `DROP TABLE` và cheat sheet |
| [04 — DML cơ bản](./04-dml-basic-postgresql.md) | CRUD, `INSERT`, `SELECT`, `UPDATE`, `DELETE` và các nhu cầu truy vấn trên một bảng |
| [05 — Thực hành về nhà](./05-homework-sql-foundations.md) | Bài tập tích hợp trên một bảng, luồng hai file SQL, yêu cầu Core/Stretch, kiểm tra ràng buộc và cách nộp bài |

**Cách học:** hoàn thành bài 00 trước buổi học → học và thực hành theo thứ tự 01–04 → làm bài 05. Buổi này chưa yêu cầu JOIN hoặc thao tác nhiều bảng.
