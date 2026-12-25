-- Optimize customer order history queries
CREATE INDEX idx_orders_customer_id
ON orders(customer_id);

-- Optimize order date range queries
CREATE INDEX idx_orders_order_date
ON orders(order_date);

-- Optimize product-based order item lookups
CREATE INDEX idx_order_items_product_id
ON order_items(product_id);

-- Optimize payment history lookups
CREATE INDEX idx_payments_order_id
ON payments(order_id);
