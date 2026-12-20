-- PostgreSQL. Chạy toàn bộ script trong database dma_course, user dma.
-- Chạy một lần trong database chưa có schema w14_shop. Không sửa bảng tuần 13.
-- Các cột tiền đều dùng đơn vị nghìn đồng.
BEGIN;

CREATE SCHEMA w14_shop;

CREATE TABLE w14_shop.customers (
    customer_id integer PRIMARY KEY,
    customer_name text NOT NULL
);

CREATE TABLE w14_shop.products (
    product_id integer PRIMARY KEY,
    product_name text NOT NULL
);

CREATE TABLE w14_shop.orders (
    order_id integer PRIMARY KEY,
    customer_id integer NOT NULL REFERENCES w14_shop.customers (customer_id),
    order_date date NOT NULL
);

CREATE TABLE w14_shop.order_items (
    order_id integer REFERENCES w14_shop.orders (order_id),
    line_no integer CHECK (line_no > 0),
    product_id integer NOT NULL REFERENCES w14_shop.products (product_id),
    quantity integer NOT NULL CHECK (quantity > 0),
    unit_price_at_sale numeric(12, 2) NOT NULL CHECK (unit_price_at_sale >= 0),
    PRIMARY KEY (order_id, line_no)
);

CREATE TABLE w14_shop.payments (
    payment_id integer PRIMARY KEY,
    order_id integer NOT NULL REFERENCES w14_shop.orders (order_id),
    paid_on date NOT NULL,
    amount numeric(12, 2) NOT NULL CHECK (amount > 0)
);

INSERT INTO w14_shop.customers (customer_id, customer_name) VALUES
    (1, 'An'), (2, 'Bình'), (3, 'Chi');

INSERT INTO w14_shop.products (product_id, product_name) VALUES
    (1, 'Sổ'), (2, 'Bình nước'), (3, 'Bút');

INSERT INTO w14_shop.orders (order_id, customer_id, order_date) VALUES
    (101, 1, DATE '2026-01-05'),
    (102, 2, DATE '2026-01-06'),
    (103, 1, DATE '2026-01-07');

INSERT INTO w14_shop.order_items (order_id, line_no, product_id, quantity, unit_price_at_sale) VALUES
    (101, 1, 1, 2, 40.00),
    (101, 2, 3, 2, 20.00),
    (102, 1, 2, 1, 70.00),
    (103, 1, 1, 1, 40.00);

INSERT INTO w14_shop.payments (payment_id, order_id, paid_on, amount) VALUES
    (1001, 101, DATE '2026-01-05', 50.00),
    (1002, 101, DATE '2026-01-06', 30.00),
    (1003, 103, DATE '2026-01-07', 40.00);

COMMIT;
