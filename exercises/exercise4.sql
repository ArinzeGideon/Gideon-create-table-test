CREATE SCHEMA IF NOT EXISTS app;
CREATE SCHEMA IF NOT EXISTS reporting;

CREATE TABLE app.users (
    id          BIGSERIAL       NOT NULL,
    username    VARCHAR(50)     NOT NULL,
    email       VARCHAR(150)    NOT NULL,
    created_at  TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_users         PRIMARY KEY (id),
    CONSTRAINT uq_users_email   UNIQUE (email),
    CONSTRAINT uq_users_username UNIQUE (username)
);

CREATE TABLE app.orders (
    id              BIGSERIAL       NOT NULL,
    user_id         BIGINT          NOT NULL,
    total_amount    NUMERIC(12, 2)  NOT NULL,
    status          VARCHAR(20)     NOT NULL DEFAULT 'pending',
    created_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_orders            PRIMARY KEY (id),
    CONSTRAINT chk_orders_amount    CHECK (total_amount > 0),
    CONSTRAINT chk_orders_status    CHECK (status IN ('pending', 'confirmed', 'shipped', 'delivered', 'cancelled')),
    CONSTRAINT fk_orders_user       FOREIGN KEY (user_id)
        REFERENCES app.users (id)
        ON DELETE RESTRICT
);


INSERT INTO app.users (username, email) VALUES
    ('alice',   'alice@example.com'),
    ('bob',     'bob@example.com'),
    ('carol',   'carol@example.com');

INSERT INTO app.orders (user_id, total_amount, status, created_at) VALUES
    (1,  150.00, 'delivered',  '2024-01-15 10:00:00+00'),
    (1,  200.00, 'delivered',  '2024-01-15 14:00:00+00'),
    (2,   75.50, 'shipped',    '2024-01-16 09:00:00+00'),
    (3,  320.00, 'confirmed',  '2024-01-16 11:00:00+00'),
    (2,   50.00, 'pending',    '2024-01-17 08:00:00+00');


    CREATE TABLE reporting.daily_summary AS
SELECT
    DATE(created_at)            AS order_date,
    COUNT(*)                    AS total_orders,
    SUM(total_amount)           AS total_revenue,
    AVG(total_amount)           AS avg_order_value,
    COUNT(DISTINCT user_id)     AS unique_customers
FROM app.orders
GROUP BY DATE(created_at)
ORDER BY order_date;


ALTER TABLE reporting.daily_summary
    ADD CONSTRAINT pk_daily_summary PRIMARY KEY (order_date);


    SELECT * FROM reporting.daily_summary;
SELECT * FROM app.orders;


-- Set search path to check both schemas
SET search_path = reporting, app, public;

-- Now these work without qualification
SELECT * FROM daily_summary;
SELECT * FROM orders;
SELECT * FROM users;


SHOW search_path;
-- Returns: reporting, app, public

SET search_path = public;