-- ============================================================
-- hospital_indexes.sql
-- ============================================================

-- 1. Find all appointments for a doctor on a given date
CREATE INDEX idx_appointments_doctor_date
    ON appointments (doctor_id, DATE(scheduled_at));

-- 2. Find all appointments for a patient
CREATE INDEX idx_appointments_patient
    ON appointments (patient_id);

-- 3. Find a patient's full medical history
--    (via appointment → medical_records)
CREATE INDEX idx_medical_records_appointment
    ON medical_records (appointment_id);

-- 4. Find available wards (current_occupancy < capacity)
CREATE INDEX idx_wards_availability
    ON wards (current_occupancy, capacity)
    WHERE current_occupancy < capacity;

-- 5. Look up a doctor by license number
CREATE UNIQUE INDEX idx_doctors_license
    ON doctors (license_number);

-- 6. Find all admissions for a patient
CREATE INDEX idx_admissions_patient
    ON admissions (patient_id);

-- 7. Find active admissions (not yet discharged)
CREATE INDEX idx_admissions_active
    ON admissions (ward_id)
    WHERE discharged_at IS NULL;