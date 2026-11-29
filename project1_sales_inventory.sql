-- =====================================================================
-- SAMPLE PROJECT 1: Sales & Inventory Database
-- Fake data only. Standard SQL (works in PostgreSQL and MySQL 8+;
-- tested in SQLite). For MySQL/PostgreSQL you can swap TEXT dates for DATE.
-- =====================================================================

-- ---------- 1. SCHEMA ----------
CREATE TABLE customers (
    customer_id   INTEGER PRIMARY KEY,
    name          TEXT NOT NULL,
    city          TEXT NOT NULL,
    joined_date   TEXT NOT NULL
);

CREATE TABLE products (
    product_id    INTEGER PRIMARY KEY,
    name          TEXT NOT NULL,
    category      TEXT NOT NULL,
    unit_price    NUMERIC NOT NULL,
    stock_qty     INTEGER NOT NULL
);

CREATE TABLE orders (
    order_id      INTEGER PRIMARY KEY,
    customer_id   INTEGER NOT NULL REFERENCES customers(customer_id),
    order_date    TEXT NOT NULL,
    status        TEXT NOT NULL      -- 'Completed', 'Cancelled', 'Pending'
);

CREATE TABLE order_items (
    order_item_id INTEGER PRIMARY KEY,
    order_id      INTEGER NOT NULL REFERENCES orders(order_id),
    product_id    INTEGER NOT NULL REFERENCES products(product_id),
    quantity      INTEGER NOT NULL
);

-- ---------- 2. SAMPLE DATA (fake) ----------
INSERT INTO customers VALUES
(1, 'Aisyah Rahman',  'Johor Bahru',  '2025-01-10'),
(2, 'Daniel Lim',     'Kuala Lumpur', '2025-02-14'),
(3, 'Siti Nurhaliza', 'Penang',       '2025-03-05'),
(4, 'Kumar Raj',      'Johor Bahru',  '2025-04-20'),
(5, 'Mei Ling Tan',   'Kuala Lumpur', '2025-06-01'),
(6, 'Hafiz Ismail',   'Melaka',       '2025-07-18');

INSERT INTO products VALUES
(1, 'Wireless Mouse',      'Accessories', 35.00, 120),
(2, 'Mechanical Keyboard', 'Accessories', 180.00, 40),
(3, 'USB-C Hub',           'Accessories', 75.00, 8),
(4, '24in Monitor',        'Displays',    420.00, 15),
(5, '27in Monitor',        'Displays',    690.00, 6),
(6, 'Laptop Stand',        'Furniture',   55.00, 60),
(7, 'Webcam HD',           'Accessories', 95.00, 0);

INSERT INTO orders VALUES
(101, 1, '2026-01-05', 'Completed'),
(102, 2, '2026-01-18', 'Completed'),
(103, 1, '2026-02-02', 'Completed'),
(104, 3, '2026-02-14', 'Cancelled'),
(105, 4, '2026-02-20', 'Completed'),
(106, 2, '2026-03-03', 'Completed'),
(107, 5, '2026-03-15', 'Pending'),
(108, 1, '2026-03-28', 'Completed'),
(109, 3, '2026-04-09', 'Completed'),
(110, 2, '2026-04-21', 'Completed');

INSERT INTO order_items VALUES
(1,  101, 1, 2),
(2,  101, 2, 1),
(3,  102, 4, 1),
(4,  103, 3, 2),
(5,  103, 6, 1),
(6,  104, 5, 1),
(7,  105, 1, 3),
(8,  105, 6, 2),
(9,  106, 2, 1),
(10, 106, 4, 1),
(11, 107, 5, 1),
(12, 108, 1, 1),
(13, 108, 3, 1),
(14, 109, 4, 2),
(15, 110, 6, 3);

-- ---------- 3. THE 10 QUERIES ----------

-- Q1. Basic filter + sort: products that cost more than RM100, priciest first
SELECT name, category, unit_price
FROM products
WHERE unit_price > 100
ORDER BY unit_price DESC;

-- Q2. INNER JOIN: every completed order with the customer's name
SELECT o.order_id, c.name AS customer, o.order_date
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.status = 'Completed'
ORDER BY o.order_date;

-- Q3. Multi-table JOIN + calculated column: line total for each order item
SELECT o.order_id,
       p.name AS product,
       oi.quantity,
       p.unit_price,
       oi.quantity * p.unit_price AS line_total
FROM order_items oi
JOIN orders   o ON o.order_id   = oi.order_id
JOIN products p ON p.product_id = oi.product_id
ORDER BY o.order_id;

-- Q4. GROUP BY + SUM: total revenue per product category (completed orders only)
SELECT p.category,
       SUM(oi.quantity * p.unit_price) AS revenue
FROM order_items oi
JOIN orders   o ON o.order_id   = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.status = 'Completed'
GROUP BY p.category
ORDER BY revenue DESC;

-- Q5. GROUP BY + HAVING: customers who spent more than RM500 in total
SELECT c.name,
       SUM(oi.quantity * p.unit_price) AS total_spent
FROM customers c
JOIN orders      o  ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id   = o.order_id
JOIN products    p  ON p.product_id  = oi.product_id
WHERE o.status = 'Completed'
GROUP BY c.name
HAVING SUM(oi.quantity * p.unit_price) > 500
ORDER BY total_spent DESC;

-- Q6. LEFT JOIN: customers who have NEVER placed an order
SELECT c.customer_id, c.name
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;

-- Q7. Subquery: products priced above the average price
SELECT name, unit_price
FROM products
WHERE unit_price > (SELECT AVG(unit_price) FROM products)
ORDER BY unit_price DESC;

-- Q8. CTE + window function RANK(): rank customers by total spend
WITH customer_spend AS (
    SELECT c.customer_id,
           c.name,
           SUM(oi.quantity * p.unit_price) AS total_spent
    FROM customers c
    JOIN orders      o  ON o.customer_id = c.customer_id
    JOIN order_items oi ON oi.order_id   = o.order_id
    JOIN products    p  ON p.product_id  = oi.product_id
    WHERE o.status = 'Completed'
    GROUP BY c.customer_id, c.name
)
SELECT name,
       total_spent,
       RANK() OVER (ORDER BY total_spent DESC) AS spend_rank
FROM customer_spend;

-- Q9. Window function SUM() OVER: running total of revenue by order date
WITH order_totals AS (
    SELECT o.order_id,
           o.order_date,
           SUM(oi.quantity * p.unit_price) AS order_total
    FROM orders o
    JOIN order_items oi ON oi.order_id   = o.order_id
    JOIN products    p  ON p.product_id  = oi.product_id
    WHERE o.status = 'Completed'
    GROUP BY o.order_id, o.order_date
)
SELECT order_id,
       order_date,
       order_total,
       SUM(order_total) OVER (ORDER BY order_date) AS running_total
FROM order_totals
ORDER BY order_date;

-- Q10. CASE expression: stock status report for restocking
SELECT name,
       stock_qty,
       CASE
           WHEN stock_qty = 0  THEN 'Out of stock'
           WHEN stock_qty < 10 THEN 'Low - reorder soon'
           ELSE 'OK'
       END AS stock_status
FROM products
ORDER BY stock_qty;
