-- Countries using natural key
CREATE TABLE countries_natural (
    iso_code    CHAR(2)         NOT NULL,
    name        VARCHAR(100)    NOT NULL,
    region      VARCHAR(100)    NOT NULL,

    CONSTRAINT pk_countries_natural         PRIMARY KEY (iso_code),
    CONSTRAINT uq_countries_natural_name    UNIQUE (name)
);

-- Orders referencing the natural key directly
CREATE TABLE orders_natural (
    id          BIGSERIAL       NOT NULL,
    description VARCHAR(200)    NOT NULL,
    amount      NUMERIC(12, 2)  NOT NULL,
    country_code CHAR(2)        NOT NULL,

    CONSTRAINT pk_orders_natural            PRIMARY KEY (id),
    CONSTRAINT chk_orders_natural_amount    CHECK (amount > 0),
    CONSTRAINT fk_orders_natural_country    FOREIGN KEY (country_code)
        REFERENCES countries_natural (iso_code)
        ON DELETE RESTRICT
);


-- Countries using surrogate key
CREATE TABLE countries_surrogate (
    id          BIGSERIAL       NOT NULL,
    iso_code    CHAR(2)         NOT NULL,
    name        VARCHAR(100)    NOT NULL,
    region      VARCHAR(100)    NOT NULL,

    CONSTRAINT pk_countries_surrogate           PRIMARY KEY (id),
    CONSTRAINT uq_countries_surrogate_iso       UNIQUE (iso_code),
    CONSTRAINT uq_countries_surrogate_name      UNIQUE (name)
);

-- Orders referencing the surrogate key
CREATE TABLE orders_surrogate (
    id          BIGSERIAL       NOT NULL,
    description VARCHAR(200)    NOT NULL,
    amount      NUMERIC(12, 2)  NOT NULL,
    country_id  BIGINT          NOT NULL,

    CONSTRAINT pk_orders_surrogate          PRIMARY KEY (id),
    CONSTRAINT chk_orders_surrogate_amount  CHECK (amount > 0),
    CONSTRAINT fk_orders_surrogate_country  FOREIGN KEY (country_id)
        REFERENCES countries_surrogate (id)
        ON DELETE RESTRICT
);


-- Natural key seed
INSERT INTO countries_natural (iso_code, name, region) VALUES
    ('US', 'United States', 'Americas'),
    ('DE', 'Germany',       'Europe'),
    ('XX', 'Old Country',   'Asia');

INSERT INTO orders_natural (description, amount, country_code) VALUES
    ('Order A', 100.00, 'US'),
    ('Order B', 200.00, 'XX'),
    ('Order C', 150.00, 'XX');

-- Surrogate key seed
INSERT INTO countries_surrogate (iso_code, name, region) VALUES
    ('US', 'United States', 'Americas'),
    ('DE', 'Germany',       'Europe'),
    ('XX', 'Old Country',   'Asia');

INSERT INTO orders_surrogate (description, amount, country_id) VALUES
    ('Order A', 100.00, 1),
    ('Order B', 200.00, 3),
    ('Order C', 150.00, 3);


    -- Must update the PK itself
-- This cascades to ALL orders referencing it
-- Need ON UPDATE CASCADE or it fails

-- First add ON UPDATE CASCADE (we didn't have it — lesson learned)
ALTER TABLE orders_natural
    DROP CONSTRAINT fk_orders_natural_country;

ALTER TABLE orders_natural
    ADD CONSTRAINT fk_orders_natural_country
    FOREIGN KEY (country_code)
    REFERENCES countries_natural (iso_code)
    ON DELETE RESTRICT
    ON UPDATE CASCADE;

-- Now update the PK
UPDATE countries_natural
SET iso_code = 'XY'
WHERE iso_code = 'XX';

-- Verify orders were updated too
SELECT * FROM orders_natural;
-- country_code is now 'XY' in all 3 orders 
-- But we had to ALTER the FK constraint first — messy


-- Just update the iso_code column — orders are unaffected
-- Orders reference the surrogate id (3), not the iso_code
UPDATE countries_surrogate
SET iso_code = 'XY'
WHERE iso_code = 'XX';

-- Verify orders are completely unaffected
SELECT * FROM orders_surrogate;
-- country_id still = 3, nothing changed in orders 