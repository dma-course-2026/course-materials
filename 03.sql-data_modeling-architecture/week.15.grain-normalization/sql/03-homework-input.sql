-- Tuần 15 · Dữ liệu đầu vào cho Homework quản lý tài khoản khách hàng.
-- Chạy một lần trên database học tập. Bảng nguồn giữ nguyên cấu trúc Excel.
BEGIN;

CREATE SCHEMA IF NOT EXISTS w15_input;

CREATE TABLE w15_input.account_export (
    account_id TEXT NOT NULL,
    account_type TEXT NOT NULL,
    customer_id TEXT NOT NULL,
    customer_name TEXT NOT NULL,
    branch_id TEXT NOT NULL,
    branch_name TEXT NOT NULL
);

INSERT INTO w15_input.account_export (
    account_id, account_type, customer_id, customer_name, branch_id, branch_name
) VALUES
    ('A101', 'Thanh toán', 'C01', 'An',   'B01', 'Hà Nội'),
    ('A102', 'Tiết kiệm',  'C01', 'An',   'B01', 'Hà Nội'),
    ('A103', 'Thanh toán', 'C02', 'Bình', 'B01', 'Hà Nội'),
    ('A104', 'Thanh toán', 'C03', 'Chi',  'B02', 'Đà Nẵng'),
    ('A105', 'Tiết kiệm',  'C03', 'Chi',  'B02', 'Đà Nẵng');

COMMIT;

-- Chạy riêng câu SELECT này để xem lại dữ liệu và đối chiếu với Q3.
SELECT account_id, account_type, customer_id, customer_name, branch_id, branch_name
FROM w15_input.account_export
ORDER BY account_id;
