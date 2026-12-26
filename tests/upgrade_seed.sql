BEGIN;

INSERT INTO customers (full_name, email)
VALUES
('Existing Customer One', 'existing1@example.com'),
('Existing Customer Two', 'existing2@example.com'),
('Existing Customer Three', 'existing3@example.com');

INSERT INTO products (product_name, price, stock_quantity)
VALUES
('Upgrade Laptop', 55000.00, 20),
('Upgrade Keyboard', 1500.00, 100);

INSERT INTO orders (customer_id, order_status)
SELECT customer_id, 'CONFIRMED'
FROM customers
WHERE email = 'existing1@example.com';

INSERT INTO order_items
(order_id, product_id, quantity, unit_price)
SELECT
    o.order_id,
    p.product_id,
    1,
    p.price
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
CROSS JOIN products p
WHERE c.email = 'existing1@example.com'
AND p.product_name = 'Upgrade Laptop';

INSERT INTO payments
(order_id, transaction_id, amount, payment_method, payment_status)
SELECT
    o.order_id,
    'UPGRADE_TXN_001',
    55000.00,
    'UPI',
    'SUCCESS'
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE c.email = 'existing1@example.com';

COMMIT;

SELECT 'Upgrade test data inserted successfully' AS result;

SELECT COUNT(*) AS customer_count FROM customers;
SELECT COUNT(*) AS product_count FROM products;
SELECT COUNT(*) AS order_count FROM orders;
SELECT COUNT(*) AS order_item_count FROM order_items;
SELECT COUNT(*) AS payment_count FROM payments;
