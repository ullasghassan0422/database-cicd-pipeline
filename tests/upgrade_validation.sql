DO $$
BEGIN

    -- TEST 1: Existing customers preserved
    IF (
        SELECT COUNT(*)
        FROM customers
        WHERE (full_name, email) IN (
            ('Existing Customer One', 'existing1@example.com'),
            ('Existing Customer Two', 'existing2@example.com'),
            ('Existing Customer Three', 'existing3@example.com')
        )
    ) <> 3 THEN
        RAISE EXCEPTION 'FAIL: Existing customer data modified or lost';
    END IF;

    RAISE NOTICE 'PASS: Existing customers preserved';

    -- TEST 2: Product prices and stock preserved
    IF NOT EXISTS (
        SELECT 1 FROM products
        WHERE product_name = 'Upgrade Laptop'
        AND price = 55000.00
        AND stock_quantity = 20
    ) OR NOT EXISTS (
        SELECT 1 FROM products
        WHERE product_name = 'Upgrade Keyboard'
        AND price = 1500.00
        AND stock_quantity = 100
    ) THEN
        RAISE EXCEPTION 'FAIL: Product data modified or lost';
    END IF;

    RAISE NOTICE 'PASS: Product data preserved';

    -- TEST 3: Customer-order relationship preserved
    IF NOT EXISTS (
        SELECT 1
        FROM orders o
        JOIN customers c ON o.customer_id = c.customer_id
        WHERE c.email = 'existing1@example.com'
        AND o.order_status = 'CONFIRMED'
    ) THEN
        RAISE EXCEPTION 'FAIL: Customer-order relationship broken';
    END IF;

    RAISE NOTICE 'PASS: Customer-order relationship preserved';

    -- TEST 4: Order item preserved
    IF NOT EXISTS (
        SELECT 1
        FROM order_items oi
        JOIN products p ON oi.product_id = p.product_id
        JOIN orders o ON oi.order_id = o.order_id
        JOIN customers c ON o.customer_id = c.customer_id
        WHERE p.product_name = 'Upgrade Laptop'
        AND c.email = 'existing1@example.com'
        AND oi.quantity = 1
        AND oi.unit_price = 55000.00
    ) THEN
        RAISE EXCEPTION 'FAIL: Order item modified or lost';
    END IF;

    RAISE NOTICE 'PASS: Order item preserved';

    -- TEST 5: Payment history preserved
    IF NOT EXISTS (
        SELECT 1
        FROM payments pay
        JOIN orders o ON pay.order_id = o.order_id
        JOIN customers c ON o.customer_id = c.customer_id
        WHERE pay.transaction_id = 'UPGRADE_TXN_001'
        AND pay.amount = 55000.00
        AND pay.payment_status = 'SUCCESS'
        AND pay.payment_method = 'UPI'
        AND c.email = 'existing1@example.com'
    ) THEN
        RAISE EXCEPTION 'FAIL: Payment history modified or lost';
    END IF;

    RAISE NOTICE 'PASS: Payment history preserved';

    RAISE NOTICE 'ALL 5 DATABASE UPGRADE TESTS PASSED';

END;
$$;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public'
        AND table_name = 'customers'
        AND column_name = 'phone'
        AND data_type = 'character varying'
        AND character_maximum_length = 15
        AND is_nullable = 'YES'
    ) THEN
        RAISE EXCEPTION 'FAIL: V8 phone column is missing or incompatible';
    END IF;

    RAISE NOTICE 'PASS: V8 phone column deployed successfully';
END;
$$;
