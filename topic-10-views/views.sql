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

-- Mixed view
-- Призначення: відображає три найближчі заняття, які ще не розпочалися.
-- Пов'язані таблиці: classes.
-- Бізнес-логіка: дозволяє відвідувачам швидко отримати інформацію
-- про найближчі заняття. Може використовуватися на інформаційному
-- табло фітнес-центру або на головній сторінці сайту.

CREATE OR REPLACE VIEW nearest_classes AS
SELECT name, starts_at
FROM classes
WHERE starts_at > CURRENT_TIMESTAMP
ORDER BY starts_at ASC
LIMIT 3;

-- Horizontal view
-- Призначення: відображає загальний розклад занять фітнес-центру.
-- Пов'язані таблиці: classes.
-- Бізнес-логіка: допомагає відвідувачам планувати тренування
-- відповідно до часу та періодичності проведення занять.
-- Приховує внутрішні ідентифікатори занять і тренерів.

CREATE OR REPLACE VIEW class_schedule AS
SELECT name, schedule, starts_at, ends_at
FROM classes
ORDER BY starts_at;

-- Vertical view
-- Призначення: відображає обладнання, яке потребує ремонту
-- або перебуває на технічному обслуговуванні.
-- Пов'язані таблиці: equipment.
-- Бізнес-логіка: допомагає технічному персоналу контролювати
-- стан обладнання, планувати ремонтні роботи.

CREATE OR REPLACE VIEW maintenance_equipment AS
SELECT *
FROM equipment
WHERE status IN ('maintenance', 'broken');

-- Join-based view
-- Призначення: відображає перелік обладнання, необхідного
-- для проведення кожного заняття.
-- Пов'язані таблиці: classes, class_equipment, equipment.
-- Бізнес-логіка: допомагає тренерам підготувати необхідний
-- інвентар перед початком заняття та порівняти потрібну
-- кількість обладнання з доступною.
-- Враховує також заняття, які не потребують інвентарю (LEFT JOIN).

CREATE OR REPLACE VIEW class_equipment_details AS
SELECT c.name AS class_name, e.name AS equipment_name,
       ce.quantity_required, e.quantity_free
FROM classes AS c
LEFT JOIN class_equipment AS ce ON c.class_id = ce.class_id
LEFT JOIN equipment AS e ON e.equipment_id = ce.equipment_id;

-- Mixed view
-- Призначення: відображає кількість та відсоток доступного
-- справного обладнання.
-- Пов'язані таблиці: equipment.
-- Бізнес-логіка: дозволяє адміністрації контролювати рівень
-- використання інвентарю та визначати, які види обладнання
-- мають найменший запас вільних одиниць.

CREATE OR REPLACE VIEW equipment_availability AS
SELECT name, quantity_total, quantity_free, quantity_free * 100.0 / NULLIF(quantity_total, 0) AS available_percentage
FROM equipment
WHERE status = 'operational';

-- View based on another view
-- Призначення: відображає обладнання, доступність якого нижча за 20%.
-- Базове представлення: equipment_availability.
-- Пов'язані таблиці: equipment.
-- Бізнес-логіка: допомагає адміністрації своєчасно виявляти
-- дефіцит обладнання, планувати додаткові закупівлі та уникати
-- нестачі інвентарю під час групових занять.

CREATE OR REPLACE VIEW scarce_equipment AS
SELECT name, ROUND(available_percentage, 2) AS available_percentage
FROM equipment_availability
WHERE available_percentage < 20
ORDER BY available_percentage;

-- Updatable view with CHECK OPTION
-- Призначення: відображає лише справне обладнання та дозволяє
-- оновлювати інформацію про його доступну кількість.
-- Пов'язані таблиці: equipment.
-- Бізнес-логіка: дозволяє персоналу вести облік справного
-- інвентарю під час його видачі та повернення.

CREATE OR REPLACE VIEW operational_equipment AS
SELECT name, quantity_free, status
FROM equipment
WHERE status = 'operational'
WITH CHECK OPTION;

-- Demo queries

-- Три найближчі заняття
SELECT * FROM nearest_classes;

-- Розклад майбутніх занять
SELECT *
FROM class_schedule
WHERE starts_at > CURRENT_TIMESTAMP
ORDER BY starts_at
LIMIT 5;

-- Обладнання, яке потребує ремонту або обслуговування
SELECT * FROM maintenance_equipment;

-- Обладнання, необхідне для заняття Morning Yoga
SELECT *
FROM class_equipment_details
WHERE class_name = 'Morning Yoga';

-- Доступність обладнання у відсотках
SELECT *
FROM equipment_availability
ORDER BY available_percentage ASC;

-- Обладнання, доступність якого нижча за 20%
SELECT * FROM scarce_equipment;

-- Справне обладнання, доступне для використання
SELECT *
FROM operational_equipment
WHERE quantity_free > 0;

-- Приклад дозволеного оновлення
-- UPDATE operational_equipment
-- SET quantity_free = quantity_free - 1
-- WHERE name = 'Yoga mat' AND quantity_free > 0;

-- Приклад порушення WITH CHECK OPTION
-- UPDATE operational_equipment
-- SET status = 'broken'
-- WHERE name = 'Yoga mat';

-- ================================================================
