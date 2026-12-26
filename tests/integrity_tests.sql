BEGIN;

DO $$
DECLARE
    v_customer_id BIGINT;
    v_order_id BIGINT;
    v_product_id BIGINT;
    v_table TEXT;
BEGIN

    -- TEST 1: Required tables
    FOREACH v_table IN ARRAY ARRAY[
        'customers',
        'products',
        'orders',
        'order_items',
        'payments',
        'flyway_schema_history'
    ]
    LOOP
        IF NOT EXISTS (
            SELECT 1
            FROM information_schema.tables
            WHERE table_schema = 'public'
              AND table_name = v_table
              AND table_type = 'BASE TABLE'
        ) THEN
            RAISE EXCEPTION 'FAIL: Missing table %', v_table;
        END IF;
    END LOOP;

    RAISE NOTICE 'PASS: Required tables exist';

    -- TEST 2: Valid customer insertion
    INSERT INTO customers (full_name, email)
    VALUES ('CI Test User', 'ci-test@example.com')
    RETURNING customer_id INTO v_customer_id;

    RAISE NOTICE 'PASS: Valid customer insertion';

    -- TEST 3: Duplicate customer email
    BEGIN
        INSERT INTO customers (full_name, email)
        VALUES ('Duplicate User', 'ci-test@example.com');

        RAISE EXCEPTION 'FAIL: Duplicate email accepted';

    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'PASS: Duplicate email rejected';
    END;

    -- TEST 4: Negative product price
    BEGIN
        INSERT INTO products
            (product_name, price, stock_quantity)
        VALUES ('Invalid Product', -500, 10);

        RAISE EXCEPTION 'FAIL: Negative price accepted';

    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS: Negative price rejected';
    END;

    -- TEST 5: Negative inventory
    BEGIN
        INSERT INTO products
            (product_name, price, stock_quantity)
        VALUES ('Invalid Inventory', 500, -10);

        RAISE EXCEPTION 'FAIL: Negative inventory accepted';

    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS: Negative inventory rejected';
    END;

    -- TEST 6: Invalid customer foreign key
    BEGIN
        INSERT INTO orders (customer_id, order_status)
        VALUES (-99999, 'PENDING');

        RAISE EXCEPTION 'FAIL: Invalid customer accepted';

    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'PASS: Invalid customer rejected';
    END;

    -- Create valid product and order
    INSERT INTO products
        (product_name, price, stock_quantity)
    VALUES ('CI Product', 1500, 20)
    RETURNING product_id INTO v_product_id;

    INSERT INTO orders (customer_id, order_status)
    VALUES (v_customer_id, 'PENDING')
    RETURNING order_id INTO v_order_id;

    -- TEST 7: Valid order item
    INSERT INTO order_items
        (order_id, product_id, quantity, unit_price)
    VALUES (v_order_id, v_product_id, 1, 1500);

    RAISE NOTICE 'PASS: Valid order item inserted';

    -- TEST 8: Duplicate order item
    BEGIN
        INSERT INTO order_items
            (order_id, product_id, quantity, unit_price)
        VALUES (v_order_id, v_product_id, 2, 1500);

        RAISE EXCEPTION 'FAIL: Duplicate order item accepted';

    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'PASS: Duplicate order item rejected';
    END;

    -- TEST 9: Invalid order status
    BEGIN
        INSERT INTO orders (customer_id, order_status)
        VALUES (v_customer_id, 'INVALID');

        RAISE EXCEPTION 'FAIL: Invalid order status accepted';

    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS: Invalid order status rejected';
    END;

    -- TEST 10: Duplicate successful payment
    INSERT INTO payments
        (order_id, transaction_id, amount,
         payment_method, payment_status)
    VALUES
        (v_order_id, 'CI_TXN_001', 1500,
         'UPI', 'SUCCESS');

    BEGIN
        INSERT INTO payments
            (order_id, transaction_id, amount,
             payment_method, payment_status)
        VALUES
            (v_order_id, 'CI_TXN_002', 1500,
             'CARD', 'SUCCESS');

        RAISE EXCEPTION 'FAIL: Duplicate payment accepted';

    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'PASS: Duplicate successful payment rejected';
    END;

    -- TEST 11: Customer deletion protection
    BEGIN
        DELETE FROM customers
        WHERE customer_id = v_customer_id;

        RAISE EXCEPTION 'FAIL: Referenced customer deleted';

    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'PASS: Referenced customer protected';
    END;

    RAISE NOTICE 'ALL 11 DATABASE INTEGRITY TESTS PASSED';

END;
$$;

ROLLBACK;
