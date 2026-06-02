SQL DDL Exercise:



# Exercises: CREATE TABLE

## Exercise 1 — Employee Directory

Create a `departments` table (id, name, location, manager_id) and an `employees` table (id, first_name, last_name, email, department_id, salary, hire_date, is_active). Apply naming conventions, use correct types, and name all constraints. The `manager_id` in departments is a self-referential FK to `employees.id` — think carefully about the order of creation and how to handle the circular dependency.

## Exercise 2 — Idempotent Script

Take the employee directory from Exercise 1 and create a `setup.sql` script that can be run repeatedly without error. It must:
1. Drop all tables in the correct order (handle FK dependencies)
2. Recreate them
3. Insert 3 departments and 10 employees

Run the script three times in succession and verify no errors occur.

## Exercise 3 — Naming Convention Audit

The following table definition violates naming conventions. Rewrite it correctly:

sql
CREATE TABLE "UserData" (
    "ID" SERIAL PRIMARY KEY,
    "EmailAddress" VARCHAR(100),
    "JoinDate" TIMESTAMP,
    "isActive" BOOLEAN,
    deptId INT,
    UNIQUE("EmailAddress")
);


List every naming violation you fix and explain the rule behind each correction.

## Exercise 4 — Schema Separation

Create two schemas: `app` and `reporting`. In `app`, create `users` and `orders` tables. In `reporting`, create a `daily_summary` table. Write a `CREATE TABLE AS SELECT` that populates `reporting.daily_summary` from `app.orders` by aggregating orders by day. Verify you can query it with and without schema qualification (by setting the search path).

## Exercise 5 — Column vs Table Constraints

For a `flight_bookings` table (passenger_id, flight_id, seat_number, class, price, booked_at, status):
1. Write the definition using column-level constraints only
2. Rewrite using table-level named constraints only
3. Identify which approach is preferable for each constraint and why
4. Add a composite unique constraint ensuring no two passengers book the same seat on the same flight