CREATE TABLE departments (
    id          BIGSERIAL       NOT NULL,
    name        VARCHAR(100)    NOT NULL,
    location    VARCHAR(150)    NOT NULL,
    manager_id  BIGINT,                    -- FK added later (circular dependency)

    CONSTRAINT pk_departments        PRIMARY KEY (id),
    CONSTRAINT uq_departments_name   UNIQUE (name)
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

   
  \i setup.sql
\i setup.sql
\i setup.sql

-- Should always end with:
SELECT * FROM departments;
SELECT * FROM employees;