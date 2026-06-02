-- ============================================================
-- setup.sql — Employee Directory
-- Safe to run multiple times
-- ============================================================

-- ------------------------------------------------------------
-- STEP 1: Drop in reverse dependency order
-- employees depends on departments → drop employees first
-- Then remove the FK from departments before dropping it
-- ------------------------------------------------------------

ALTER TABLE IF EXISTS departments
    DROP CONSTRAINT IF EXISTS fk_departments_manager;

DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;


-- ------------------------------------------------------------
-- STEP 2: Recreate tables
-- ------------------------------------------------------------

CREATE TABLE departments (
    id          BIGSERIAL       NOT NULL,
    name        VARCHAR(100)    NOT NULL,
    location    VARCHAR(150)    NOT NULL,
    manager_id  BIGINT,

    CONSTRAINT pk_departments       PRIMARY KEY (id),
    CONSTRAINT uq_departments_name  UNIQUE (name)
);

CREATE TABLE employees (
    id              BIGSERIAL       NOT NULL,
    first_name      VARCHAR(50)     NOT NULL,
    last_name       VARCHAR(50)     NOT NULL,
    email           VARCHAR(150)    NOT NULL,
    department_id   BIGINT,
    salary          NUMERIC(12, 2)  NOT NULL,
    hire_date       DATE            NOT NULL,
    is_active       BOOLEAN         NOT NULL DEFAULT TRUE,

    CONSTRAINT pk_employees             PRIMARY KEY (id),
    CONSTRAINT uq_employees_email       UNIQUE (email),
    CONSTRAINT chk_employees_salary     CHECK (salary > 0),
    CONSTRAINT fk_employees_department  FOREIGN KEY (department_id)
        REFERENCES departments (id)
        ON DELETE SET NULL
);

ALTER TABLE departments
    ADD CONSTRAINT fk_departments_manager
    FOREIGN KEY (manager_id)
    REFERENCES employees (id)
    ON DELETE SET NULL;


-- ------------------------------------------------------------
-- STEP 3: Seed data — 3 departments, 10 employees
-- Insert departments first (no manager yet — circular dep)
-- Then insert employees
-- Then update departments with their managers
-- ------------------------------------------------------------

INSERT INTO departments (name, location) VALUES
    ('Engineering',  'Floor 3'),
    ('Marketing',    'Floor 2'),
    ('HR',           'Floor 1');

INSERT INTO employees
    (first_name, last_name, email,                    department_id, salary,    hire_date,    is_active)
VALUES
    ('Alice',   'Johnson',  'alice@company.com',       1,             95000.00,  '2020-03-15',  TRUE),
    ('Bob',     'Smith',    'bob@company.com',          1,             88000.00,  '2019-07-01',  TRUE),
    ('Carol',   'White',    'carol@company.com',        1,             91000.00,  '2021-01-10',  TRUE),
    ('David',   'Brown',    'david@company.com',        2,             72000.00,  '2018-11-20',  TRUE),
    ('Eva',     'Davis',    'eva@company.com',          2,             68000.00,  '2022-05-30',  TRUE),
    ('Frank',   'Miller',   'frank@company.com',        2,             75000.00,  '2020-08-14',  TRUE),
    ('Grace',   'Wilson',   'grace@company.com',        3,             65000.00,  '2017-04-22',  TRUE),
    ('Henry',   'Moore',    'henry@company.com',        3,             67000.00,  '2023-02-01',  FALSE),
    ('Iris',    'Taylor',   'iris@company.com',         3,             70000.00,  '2021-09-18',  TRUE),
    ('James',   'Anderson', 'james@company.com',        NULL,          80000.00,  '2024-01-05',  TRUE);

-- Assign managers (Alice manages Engineering, David manages Marketing, Grace manages HR)
UPDATE departments SET manager_id = 1 WHERE name = 'Engineering';
UPDATE departments SET manager_id = 4 WHERE name = 'Marketing';
UPDATE departments SET manager_id = 7 WHERE name = 'HR';