-- STEP 1: Create departments WITHOUT the FK to doctors
CREATE TABLE departments (
    id              BIGSERIAL       NOT NULL,
    name            VARCHAR(100)    NOT NULL,
    head_doctor_id  BIGINT,             -- FK added later

    CONSTRAINT pk_departments       PRIMARY KEY (id),
    CONSTRAINT uq_departments_name  UNIQUE (name)
);

-- STEP 2: Create doctors referencing departments
CREATE TABLE doctors (
    id              BIGSERIAL       NOT NULL,
    name            VARCHAR(100)    NOT NULL,
    specialization  VARCHAR(100)    NOT NULL,
    department_id   BIGINT          NOT NULL,

    CONSTRAINT pk_doctors               PRIMARY KEY (id),
    CONSTRAINT fk_doctors_department    FOREIGN KEY (department_id)
        REFERENCES departments (id)
        ON DELETE RESTRICT
);

-- STEP 3: Now add the FK back to departments
ALTER TABLE departments
    ADD CONSTRAINT fk_departments_head_doctor
    FOREIGN KEY (head_doctor_id)
    REFERENCES doctors (id)
    ON DELETE SET NULL;


    -- Insert department first (no head doctor yet)
INSERT INTO departments (name) VALUES ('Cardiology');

-- Insert doctor referencing that department
INSERT INTO doctors (name, specialization, department_id)
VALUES ('Dr. Smith', 'Cardiology', 1);

-- Now assign head doctor to department
UPDATE departments SET head_doctor_id = 1 WHERE id = 1;

-- Verify
SELECT
    d.name          AS department,
    doc.name        AS head_doctor
FROM departments d
LEFT JOIN doctors doc ON d.head_doctor_id = doc.id;


-- Drop method 1 tables first
ALTER TABLE IF EXISTS departments
    DROP CONSTRAINT IF EXISTS fk_departments_head_doctor;
DROP TABLE IF EXISTS doctors;
DROP TABLE IF EXISTS departments;

-- Create departments WITH deferrable constraint
CREATE TABLE departments (
    id              BIGSERIAL       NOT NULL,
    name            VARCHAR(100)    NOT NULL,
    head_doctor_id  BIGINT,

    CONSTRAINT pk_departments           PRIMARY KEY (id),
    CONSTRAINT uq_departments_name      UNIQUE (name),
    CONSTRAINT fk_departments_head_doctor FOREIGN KEY (head_doctor_id)
        REFERENCES doctors (id)
        ON DELETE SET NULL
        DEFERRABLE INITIALLY DEFERRED   -- checked at COMMIT not at INSERT
);

CREATE TABLE doctors (
    id              BIGSERIAL       NOT NULL,
    name            VARCHAR(100)    NOT NULL,
    specialization  VARCHAR(100)    NOT NULL,
    department_id   BIGINT          NOT NULL,

    CONSTRAINT pk_doctors               PRIMARY KEY (id),
    CONSTRAINT fk_doctors_department    FOREIGN KEY (department_id)
        REFERENCES departments (id)
        ON DELETE RESTRICT
        DEFERRABLE INITIALLY DEFERRED   -- checked at COMMIT not at INSERT
);


BEGIN;

    -- Insert department referencing a doctor that doesn't exist yet
    -- This would normally FAIL — but FK is deferred until COMMIT
    INSERT INTO departments (id, name, head_doctor_id)
    VALUES (1, 'Neurology', 2);

    -- Insert doctor referencing the department above
    INSERT INTO doctors (id, name, specialization, department_id)
    VALUES (2, 'Dr. Jones', 'Neurology', 1);

COMMIT;
-- FK checks run HERE — both rows exist now → passes ✅

-- Verify
SELECT
    d.name          AS department,
    doc.name        AS head_doctor
FROM departments d
LEFT JOIN doctors doc ON d.head_doctor_id = doc.id;


