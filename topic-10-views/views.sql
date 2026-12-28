-- ================================================================
-- SQL VIEWS TEMPLATE (TOPIC 10)
-- ================================================================
-- WHAT SHOULD BE ADDED HERE:
-- 1) CREATE VIEW scripts for required view types:
--    - Horizontal view (select specific columns)
--    - Vertical view (filter specific rows)
--    - Mixed view (columns + row filters)
--    - Join-based view (multiple tables)
--    - Subquery-based view
--    - UNION-based view
--    - View based on another view
--    - Updatable view with WITH CHECK OPTION
--
-- 2) Comments before each view explaining:
--    - Purpose of the view
--    - How it supports your project design
--
-- 3) Optional demo SELECT statements to show view output.
--
-- RECOMMENDED ORDER:
-- 1) Simple views (horizontal / vertical / mixed)
-- 2) Join and subquery views
-- 3) UNION and layered views
-- 4) CHECK OPTION view
--
-- IMPORTANT:
-- - Script must execute in PostgreSQL without errors.
-- - Keep naming consistent and readable.
-- - Submit all views in this single SQL file.
-- ================================================================

-- Add your CREATE VIEW statements below this line

-- ================================================================
-- Vitalii Meshko - Classes, Equipment, ClassEquipment
-- ================================================================

-- Horizontal view
-- Відображає загальний розклад занять фітнес-центру.
CREATE OR REPLACE VIEW class_schedule AS
SELECT name, schedule, starts_at, ends_at
FROM classes
ORDER BY starts_at;

-- Vertical view
-- Відображає обладнання, яке потребує ремонту або обслуговування.
CREATE OR REPLACE VIEW maintenance_equipment AS
SELECT *
FROM equipment
WHERE status IN ('maintenance', 'broken');

-- Mixed view
-- три найближчі заняття, які ще не розпочалися
CREATE OR REPLACE VIEW nearest_classes AS
SELECT name, starts_at
FROM classes
WHERE starts_at > CURRENT_TIMESTAMP
ORDER BY starts_at ASC
LIMIT 3;

-- Join-based view
-- Відображає перелік обладнання, необхідного для кожного заняття.
CREATE OR REPLACE VIEW class_equipment_details AS
SELECT c.name AS class_name, e.name AS equipment_name, ce.quantity_required, e.quantity_free
FROM classes AS c
LEFT JOIN class_equipment AS ce ON c.class_id = ce.class_id
LEFT JOIN equipment AS e ON e.equipment_id = ce.equipment_id;

-- Mixed view
-- Відображає кількість та відсоток доступного справного обладнання.
CREATE OR REPLACE VIEW equipment_availability AS
SELECT name, quantity_total, quantity_free, quantity_free * 100.0 / NULLIF(quantity_total, 0) AS available_percentage
FROM equipment
WHERE status = 'operational';

-- View based on another view
-- Відображає обладнання, доступність якого нижча за 20%.
CREATE OR REPLACE VIEW scarce_equipment AS
SELECT name, ROUND(available_percentage, 2) AS available_percentage
FROM equipment_availability
WHERE available_percentage < 20
ORDER BY available_percentage;

-- Updatable view with WITH CHECK OPTION
-- Містить лише справне обладнання та дозволяє змінювати його кількість
CREATE OR REPLACE VIEW operational_equipment AS
SELECT name, quantity_free, status
FROM equipment
WHERE status = 'operational'
WITH CHECK OPTION;

-- ================================================================
