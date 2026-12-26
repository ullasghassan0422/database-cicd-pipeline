CREATE TABLE discounts (
    discount_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    discount_code VARCHAR(50) UNIQUE NOT NULL,
    discount_percentage NUMERIC(5,2) NOT NULL
);
