-- ============================================================
-- hospital_schema.sql
-- Hospital Management System
-- ============================================================

-- ------------------------------------------------------------
-- STEP 1: Drop in correct order (reverse dependency)
-- ------------------------------------------------------------
ALTER TABLE IF EXISTS departments
    DROP CONSTRAINT IF EXISTS fk_departments_head_doctor;

DROP TABLE IF EXISTS admissions;
DROP TABLE IF EXISTS medical_records;
DROP TABLE IF EXISTS appointments;
DROP TABLE IF EXISTS doctors;
DROP TABLE IF EXISTS departments;
DROP TABLE IF EXISTS wards;
DROP TABLE IF EXISTS patients;

-- ------------------------------------------------------------
-- STEP 2: Create tables
-- ------------------------------------------------------------

CREATE TABLE patients (
    id                  BIGSERIAL       NOT NULL,
    first_name          VARCHAR(50)     NOT NULL,
    last_name           VARCHAR(50)     NOT NULL,
    date_of_birth       DATE            NOT NULL,
    blood_type          CHAR(3)         NOT NULL,
    email               VARCHAR(150),
    phone               VARCHAR(20),
    emergency_contact   VARCHAR(150),
    created_at          TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_patients              PRIMARY KEY (id),
    CONSTRAINT uq_patients_email        UNIQUE (email),
    CONSTRAINT chk_patients_blood_type  CHECK (blood_type IN (
        'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
    ))
);

-- Departments without head_doctor FK first (circular dependency)
CREATE TABLE departments (
    id              BIGSERIAL       NOT NULL,
    name            VARCHAR(100)    NOT NULL,
    floor           INT             NOT NULL,
    phone           VARCHAR(20)     NOT NULL,
    head_doctor_id  BIGINT,             -- FK added after doctors

    CONSTRAINT pk_departments       PRIMARY KEY (id),
    CONSTRAINT uq_departments_name  UNIQUE (name),
    CONSTRAINT chk_departments_floor CHECK (floor > 0)
);

CREATE TABLE doctors (
    id              BIGSERIAL       NOT NULL,
    first_name      VARCHAR(50)     NOT NULL,
    last_name       VARCHAR(50)     NOT NULL,
    specialization  VARCHAR(100)    NOT NULL,
    license_number  VARCHAR(50)     NOT NULL,
    department_id   BIGINT          NOT NULL,
    created_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_doctors               PRIMARY KEY (id),
    CONSTRAINT uq_doctors_license       UNIQUE (license_number),
    CONSTRAINT fk_doctors_department    FOREIGN KEY (department_id)
        REFERENCES departments (id)
        ON DELETE RESTRICT
);

-- Now add head_doctor FK back to departments
ALTER TABLE departments
    ADD CONSTRAINT fk_departments_head_doctor
    FOREIGN KEY (head_doctor_id)
    REFERENCES doctors (id)
    ON DELETE SET NULL;

CREATE TABLE wards (
    id                  BIGSERIAL       NOT NULL,
    name                VARCHAR(100)    NOT NULL,
    capacity            INT             NOT NULL,
    current_occupancy   INT             NOT NULL DEFAULT 0,
    type                VARCHAR(20)     NOT NULL,

    CONSTRAINT pk_wards                     PRIMARY KEY (id),
    CONSTRAINT uq_wards_name                UNIQUE (name),
    CONSTRAINT chk_wards_capacity           CHECK (capacity > 0),
    CONSTRAINT chk_wards_occupancy          CHECK (current_occupancy >= 0),
    CONSTRAINT chk_wards_occupancy_max      CHECK (current_occupancy <= capacity),
    CONSTRAINT chk_wards_type               CHECK (type IN (
        'ICU', 'general', 'maternity', 'pediatric', 'surgical'
    ))
);

CREATE TABLE appointments (
    id              BIGSERIAL       NOT NULL,
    patient_id      BIGINT          NOT NULL,
    doctor_id       BIGINT          NOT NULL,
    scheduled_at    TIMESTAMPTZ     NOT NULL,
    status          VARCHAR(20)     NOT NULL DEFAULT 'scheduled',
    room            VARCHAR(20),
    notes           TEXT,
    created_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_appointments          PRIMARY KEY (id),
    CONSTRAINT chk_appointments_status  CHECK (status IN (
        'scheduled', 'confirmed', 'in_progress',
        'completed', 'cancelled', 'no_show'
    )),
    CONSTRAINT fk_appointments_patient  FOREIGN KEY (patient_id)
        REFERENCES patients (id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_appointments_doctor   FOREIGN KEY (doctor_id)
        REFERENCES doctors (id)
        ON DELETE RESTRICT
);

CREATE TABLE medical_records (
    id                      BIGSERIAL       NOT NULL,
    appointment_id          BIGINT          NOT NULL,
    diagnosis_codes         TEXT[]          NOT NULL,
    treatment_notes         TEXT,
    prescribed_medications  JSONB,
    created_at              TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_medical_records               PRIMARY KEY (id),
    CONSTRAINT uq_medical_records_appointment   UNIQUE (appointment_id),
    CONSTRAINT fk_medical_records_appointment   FOREIGN KEY (appointment_id)
        REFERENCES appointments (id)
        ON DELETE RESTRICT
);

CREATE TABLE admissions (
    id              BIGSERIAL       NOT NULL,
    patient_id      BIGINT          NOT NULL,
    ward_id         BIGINT          NOT NULL,
    doctor_id       BIGINT          NOT NULL,
    admitted_at     TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    discharged_at   TIMESTAMPTZ,
    notes           TEXT,

    CONSTRAINT pk_admissions                PRIMARY KEY (id),
    CONSTRAINT chk_admissions_dates         CHECK (
        discharged_at IS NULL OR discharged_at > admitted_at
    ),
    CONSTRAINT fk_admissions_patient        FOREIGN KEY (patient_id)
        REFERENCES patients (id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_admissions_ward           FOREIGN KEY (ward_id)
        REFERENCES wards (id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_admissions_doctor         FOREIGN KEY (doctor_id)
        REFERENCES doctors (id)
        ON DELETE RESTRICT
);