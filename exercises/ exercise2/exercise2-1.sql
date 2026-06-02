CREATE TABLE payments (
    id          UUID            NOT NULL DEFAULT gen_random_uuid(),
    amount      NUMERIC(12, 2)  NOT NULL,
    currency    CHAR(3)         NOT NULL DEFAULT 'USD',
    status      VARCHAR(20)     NOT NULL DEFAULT 'pending',
    created_at  TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_payments          PRIMARY KEY (id),
    CONSTRAINT chk_payments_amount  CHECK (amount > 0),
    CONSTRAINT chk_payments_status  CHECK (status IN ('pending', 'completed', 'failed', 'refunded')),
    CONSTRAINT chk_payments_currency CHECK (currency = UPPER(currency))
);


INSERT INTO payments (amount, currency, status) VALUES
    (100.00, 'USD', 'completed'),
    (250.50, 'USD', 'pending'),
    ( 75.00, 'EUR', 'completed'),
    (500.00, 'USD', 'failed'),
    ( 30.99, 'GBP', 'pending');


    SELECT id FROM payments LIMIT 1;

    EXPLAIN ANALYZE
SELECT * FROM payments
WHERE id = (SELECT id FROM payments LIMIT 1); ///


SELECT id, amount, status FROM payments ORDER BY id;

CREATE INDEX idx_payments_created_at ON payments (created_at);


SELECT id, amount, status, created_at
FROM payments
ORDER BY created_at;


EXPLAIN ANALYZE
SELECT * FROM payments ORDER BY created_at;

