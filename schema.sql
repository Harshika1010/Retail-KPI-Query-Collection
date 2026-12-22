PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS sales;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;

CREATE TABLE categories (
    category_id INTEGER PRIMARY KEY,
    category_name TEXT NOT NULL UNIQUE
);

CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    product_name TEXT NOT NULL,
    category_id INTEGER NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

CREATE TABLE sales (
    sale_id INTEGER PRIMARY KEY,
    sale_date TEXT NOT NULL CHECK (sale_date GLOB '????-??-??'),
    product_id INTEGER NOT NULL,
    customer_name TEXT NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price_rupees INTEGER NOT NULL CHECK (unit_price_rupees >= 0),
    region TEXT,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO categories (category_id, category_name) VALUES
(1, 'Furniture'),
(2, 'Office Supplies'),
(3, 'Technology');

INSERT INTO products (product_id, product_name, category_id) VALUES
(101, 'Office Chair', 1),
(102, 'Study Desk', 1),
(201, 'Notebook Pack', 2),
(202, 'Printer Paper', 2),
(301, 'Wireless Mouse', 3),
(302, 'Bluetooth Speaker', 3);

-- 15 fictional sales. Bluetooth Speaker (302) intentionally has no sales.
-- One sale intentionally has a NULL region to represent missing region data.
INSERT INTO sales (sale_id, sale_date, product_id, customer_name, quantity, unit_price_rupees, region) VALUES
(1,  '2026-01-03', 101, 'Aarav Stores',     2, 3500, 'North'),
(2,  '2026-01-08', 201, 'Bright Stationers', 5,  120, 'South'),
(3,  '2026-01-15', 301, 'City Mart',         3,  850, 'West'),
(4,  '2026-01-22', 102, 'Aarav Stores',      1, 6200, 'North'),
(5,  '2026-02-02', 202, 'Bright Stationers', 4,  280, 'East'),
(6,  '2026-02-09', 101, 'Delta Retail',      1, 3500, 'South'),
(7,  '2026-02-17', 301, 'City Mart',         2,  850, 'West'),
(8,  '2026-02-25', 201, 'Evergreen Shop',    8,  120, NULL),
(9,  '2026-03-04', 102, 'Aarav Stores',      2, 6200, 'North'),
(10, '2026-03-11', 202, 'Bright Stationers', 6,  280, 'East'),
(11, '2026-03-18', 301, 'Delta Retail',      4,  850, 'South'),
(12, '2026-03-23', 101, 'Evergreen Shop',    2, 3500, 'West'),
(13, '2026-04-05', 201, 'City Mart',         10, 120, 'East'),
(14, '2026-04-12', 202, 'Delta Retail',      3,  280, 'South'),
(15, '2026-04-20', 102, 'Evergreen Shop',    1, 6200, 'North');
