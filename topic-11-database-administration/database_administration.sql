-- ================================================================
-- DATABASE ADMINISTRATION TEMPLATE (TOPIC 11)
-- ================================================================
-- WHAT SHOULD BE ADDED HERE:
-- 1) CREATE ROLE statements for at least 2 distinct roles.
--    Example roles: read-only analyst, read-write editor.
--
-- 2) GRANT statements assigning appropriate permissions to each role:
--    - Read-only role: GRANT SELECT ON ALL TABLES IN SCHEMA ...
--    - Read-write role: GRANT SELECT, INSERT, UPDATE, DELETE ...
--
-- 3) CREATE USER statements for at least 2 users.
--    Each user must be assigned to one of the defined roles.
--
-- 4) Comments before each section explaining the rationale:
--    - Why this role exists
--    - What access it should and should not have
--
-- RECOMMENDED ORDER:
-- 1) Roles + their GRANTs
-- 2) Users + GRANT ROLE TO USER
-- 3) Optional: REVOKE statements for fine-grained restrictions
-- 4) Optional cleanup block (commented out by default):
--    -- DROP USER ...; DROP ROLE ...;
--
-- IMPORTANT:
-- - Use explicit GRANT / REVOKE statements — do not rely on defaults.
-- - Roles must have meaningfully different permission levels.
-- - Script must execute in PostgreSQL without errors.
-- ================================================================

-- Add your script below this line


-- ================================================================
-- Vitalii Meshko
-- ================================================================

-- 1.Roles

-- Trainers manage class schedules and check equipment availability.
CREATE ROLE trainer;
-- Receptionists check class schedules to assist customers
CREATE ROLE receptionist;

GRANT USAGE ON SCHEMA public TO trainer, receptionist;
-- Allow trainers to read and update classes and equipment.
GRANT SELECT, UPDATE ON classes, equipment TO trainer;
-- Allow receptionists to read class schedules.
GRANT SELECT ON classes TO receptionist;

-- 2.Users
CREATE USER olena;
GRANT trainer TO olena;

-- Create a receptionist account and assign the corresponding role.
CREATE USER emma;
GRANT receptionist TO emma;

-- 3.Revoke

-- Prevent trainers from modifying equipment records.
REVOKE UPDATE ON equipment FROM trainer;

--4.Cleanup

-- Remove user accounts.
-- DROP USER IF EXISTS olena;
-- DROP USER IF EXISTS emma;

-- Remove table privileges.
-- REVOKE ALL ON classes, equipment FROM trainer;
-- REVOKE ALL ON classes FROM receptionist;

-- Additional cleanup for custom schemas.
-- REVOKE USAGE ON SCHEMA public FROM trainer, receptionist;

-- Remove roles.
-- DROP ROLE IF EXISTS trainer;
-- DROP ROLE IF EXISTS receptionist;