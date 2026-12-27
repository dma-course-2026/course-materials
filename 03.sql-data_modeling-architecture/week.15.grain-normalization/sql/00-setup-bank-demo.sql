-- Dữ liệu giả lập cho bài Grain và chuẩn hóa trên PostgreSQL.
-- Chạy một lần trên database học tập chưa có schema w15_bank.
BEGIN;

CREATE SCHEMA w15_bank;

CREATE TABLE w15_bank.customers (
    customer_id TEXT PRIMARY KEY,
    customer_name TEXT NOT NULL
);

CREATE TABLE w15_bank.accounts (
    account_id TEXT PRIMARY KEY,
    customer_id TEXT NOT NULL REFERENCES w15_bank.customers (customer_id)
);

CREATE TABLE w15_bank.account_entries (
    account_id TEXT REFERENCES w15_bank.accounts (account_id),
    entry_no INTEGER CHECK (entry_no > 0),
    entry_date DATE NOT NULL,
    entry_type TEXT NOT NULL CHECK (entry_type IN ('Nộp', 'Rút')),
    amount INTEGER NOT NULL CHECK (amount > 0), -- Độ lớn của khoản tiền, tính bằng đồng.
    PRIMARY KEY (account_id, entry_no)
);

INSERT INTO w15_bank.customers (customer_id, customer_name)
VALUES ('C01', 'An');

INSERT INTO w15_bank.accounts (account_id, customer_id)
VALUES ('A101', 'C01'), ('A102', 'C01');

INSERT INTO w15_bank.account_entries (account_id, entry_no, entry_date, entry_type, amount)
VALUES
    ('A101', 1, DATE '2026-01-05', 'Nộp', 500000),
    ('A101', 2, DATE '2026-01-08', 'Rút', 120000),
    ('A102', 1, DATE '2026-01-07', 'Nộp', 200000);

COMMIT;
