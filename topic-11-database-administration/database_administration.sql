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

-- ROLE: trainer
-- Purpose: Manage class schedules and check equipment availability.
-- Permissions:
--   - SELECT on classes to view class information.
--   - SELECT on equipment to check equipment availability.
--   - UPDATE on starts_at and ends_at to adjust class times.
-- Restrictions:
--   - Cannot modify equipment records.
--   - Cannot reassign trainers.

CREATE ROLE trainer;

-- ROLE: receptionist
-- Purpose: Assist customers by providing class schedule information.
-- Permissions:
--   - SELECT on classes to view class schedules.
-- Restrictions:
--   - No access to equipment inventory.

CREATE ROLE receptionist;


GRANT USAGE ON SCHEMA public TO trainer, receptionist;

-- Allow trainers to read and update classes and equipment.
GRANT SELECT ON classes TO trainer;

GRANT SELECT (equipment_id, name, status, quantity_total, quantity_free)
ON equipment TO trainer;

GRANT UPDATE (starts_at, ends_at) ON classes TO trainer;

-- Allow receptionists to read class schedules.
GRANT SELECT (class_id, name, schedule, trainer_id, starts_at, ends_at)
ON classes TO receptionist;

-- 2.Users
CREATE USER olena;
GRANT trainer TO olena;

-- Create a receptionist account and assign the corresponding role.
CREATE USER emma;
GRANT receptionist TO emma;

-- 3.Revoke

-- Restrict access to internal inventory accounting information.
REVOKE SELECT (quantity_total) ON equipment FROM trainer;

-- Restrict access to internal trainer identifiers.
REVOKE SELECT (trainer_id) ON classes FROM receptionist;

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