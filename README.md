# Gideon-create-table-test

Employee Directory
Built employees and departments tables with a circular FK. Solved by creating employees first (no dept FK), then departments, then adding the FK back with ALTER TABLE.
Exercise 2 — Idempotent Script
Made a setup.sql that drops the circular FK first, then both tables, recreates them, seeds 3 departments and 10 employees, and assigns managers at the end. Safe to run repeatedly.
Exercise 3 — Naming Audit
Fixed 8 violations on the UserData table — all names converted to snake_case, quotes removed, and all constraints explicitly named using pk_, uq_ prefixes.
Exercise 4 — Schema Separation
Created app and reporting schemas, built users and orders in app, then used CREATE TABLE AS SELECT to aggregate orders by day into reporting.daily_summary. Demonstrated querying with and without schema prefix using SET search_path.
Exercise 5 — Column vs Table Constraints
Wrote flight_bookings both ways. Key takeaway: NOT NULL and simple CHECK go inline; FK, UNIQUE, and composite constraints belong at table level with explicit names. Added a composite unique on (flight_id, seat_number) to prevent double-booking.
