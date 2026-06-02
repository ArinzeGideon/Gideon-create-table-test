# Hospital Management System — Design Notes

## 1. Circular Dependency: departments ↔ doctors

### The Problem
- `departments.head_doctor_id` references `doctors.id`
- `doctors.department_id` references `departments.id`

### Solution Chosen: Nullable FK + ALTER TABLE
I used Method 1 — create `departments` without the FK to doctors,
create `doctors` referencing departments, then ALTER TABLE to add
the FK back.

**Why not deferrable constraints?**
The nullable FK approach is simpler and more explicit. Deferrable
constraints require every developer to understand transaction-level
FK checking. The nullable FK approach works without any special
transaction handling and is easier to maintain.

**Insert order with this approach:**
1. Insert department (no head doctor yet)
2. Insert doctors referencing that department
3. UPDATE department to set head_doctor_id

---

## 2. Why JSONB for prescribed_medications?

Prescriptions vary widely between appointments:
- Some have 1 medication, some have 10
- Each medication has different fields
  (name, dosage, frequency, duration, instructions)
- The structure is not fixed or predictable

Using JSONB allows:
- Flexible schema per record
- Full indexing with GIN indexes if needed
- Easy querying with PostgreSQL JSON operators

**Alternative considered:** a separate `prescriptions` table.
This would be better if we needed to query individual medications
frequently (e.g. "find all patients prescribed Drug X"). For now,
JSONB keeps the schema simpler.

**Example JSONB value:**
```json
[
  {
    "name": "Amoxicillin",
    "dosage": "500mg",
    "frequency": "3x daily",
    "duration": "7 days"
  },
  {
    "name": "Ibuprofen",
    "dosage": "400mg",
    "frequency": "as needed",
    "duration": "5 days"
  }
]
```

---

## 3. ON DELETE Rules — Every FK Explained

| Table | FK Column | Rule | Reason |
|---|---|---|---|
| `doctors` | `department_id` | RESTRICT | Cannot delete a department that still has doctors — reassign them first |
| `departments` | `head_doctor_id` | SET NULL | If head doctor is deleted, department still exists — just has no head |
| `appointments` | `patient_id` | RESTRICT | Medical history must be preserved — never delete a patient with appointments |
| `appointments` | `doctor_id` | RESTRICT | Cannot delete a doctor who has appointments on record |
| `medical_records` | `appointment_id` | RESTRICT | Medical records are permanent — never cascade delete them |
| `admissions` | `patient_id` | RESTRICT | Admission records must be preserved for legal/medical reasons |
| `admissions` | `ward_id` | RESTRICT | Cannot delete a ward with active or historical admissions |
| `admissions` | `doctor_id` | RESTRICT | Admitting doctor is part of the permanent medical record |