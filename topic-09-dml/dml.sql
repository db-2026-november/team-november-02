-- ================================================================
-- SQL DML TEMPLATE (TOPIC 09)
-- ================================================================
-- WHAT SHOULD BE ADDED HERE:
-- 1) INSERT scripts for all required tables in your database.
-- 2) At least 10 records per table with meaningful, realistic values.
-- 3) UPDATE / DELETE scripts where they are relevant to business logic.
-- 4) If UPDATE / DELETE are not relevant for a table, add a short note
--    in documentation explaining why.
-- 5) Comments by section so the script is easy to read and run.
--
-- SCRIPT GOALS:
-- - Populate the database with usable test data.
-- - Validate constraints through realistic DML scenarios.
-- - Support the core functionality of your application.
--
-- RECOMMENDED ORDER:
-- 1) Reference data (lookups/dictionaries)
-- 2) Core entities
-- 3) Transactional data
-- 4) Optional UPDATE / DELETE checks
--
-- IMPORTANT:
-- - Use anonymized or privacy-safe sample data where possible.
-- - The script must execute in PostgreSQL.
-- - Submit this as one SQL file.
-- ================================================================

-- Add your DML below this line

-- ================================================================
-- Vitalii Meshko - Classes, Equipment, ClassEquipment
-- ================================================================

-- 1. Equipment
INSERT INTO equipment (name, status, quantity_total, quantity_free)
VALUES
    ('Yoga mat', 'operational', 30, 26),
    ('Yoga block', 'operational', 36, 32),
    ('Yoga strap', 'operational', 18, 16),
    ('Resistance band', 'operational', 24, 20),
    ('Pilates ring', 'operational', 15, 12),
    ('Dumbbell 3 kg', 'operational', 32, 28),
    ('Fitness ball', 'operational', 14, 12),
    ('Step platform', 'operational', 16, 16),
    ('Indoor bike', 'operational', 15, 14),
    ('Foam roller', 'operational', 20, 18),
    ('Rowing machine', 'maintenance', 2, 0),
    ('Treadmill', 'broken', 1, 0);

-- 2. Classes
-- Розклад на 7 днів від завтра.
INSERT INTO classes (name, schedule, trainer_id, starts_at, ends_at)
VALUES
    ('Morning Yoga', 'weekly', 1,
     (CURRENT_DATE + 1) + '08:00'::TIME,
     (CURRENT_DATE + 1) + '09:00'::TIME),
    ('Strength Basics', 'weekly', 2,
     (CURRENT_DATE + 1) + '18:00'::TIME,
     (CURRENT_DATE + 1) + '18:50'::TIME),
    ('Mat Pilates', 'weekly', 3,
     (CURRENT_DATE + 2) + '09:00'::TIME,
     (CURRENT_DATE + 2) + '09:55'::TIME),
    ('Indoor Cycling', 'weekly', 4,
     (CURRENT_DATE + 2) + '19:00'::TIME,
     (CURRENT_DATE + 2) + '19:45'::TIME),
    ('Step Aerobics', 'weekly', 5,
     (CURRENT_DATE + 3) + '17:00'::TIME,
     (CURRENT_DATE + 3) + '17:45'::TIME),
    ('Squats with a Ball', 'biweekly', 6,
     (CURRENT_DATE + 3) + '18:00'::TIME,
     (CURRENT_DATE + 3) + '19:00'::TIME),
    ('Stretching', 'weekly', 7,
     (CURRENT_DATE + 4) + '08:00'::TIME,
     (CURRENT_DATE + 4) + '08:45'::TIME),
    ('Dance Fitness', 'weekly', 8,
     (CURRENT_DATE + 4) + '18:00'::TIME,
     (CURRENT_DATE + 4) + '18:30'::TIME),
    ('Core Stability', 'biweekly', 9,
     (CURRENT_DATE + 5) + '17:00'::TIME,
     (CURRENT_DATE + 5) + '17:45'::TIME),
    ('Foam Rolling', 'once', 10,
     (CURRENT_DATE + 6) + '10:00'::TIME,
     (CURRENT_DATE + 6) + '10:40'::TIME),
    ('Yoga Workshop', 'once', 1,
     (CURRENT_DATE + 6) + '12:00'::TIME,
     (CURRENT_DATE + 6) + '13:30'::TIME),
    ('Beginner Pilates', 'once', 3,
     (CURRENT_DATE + 7) + '11:00'::TIME,
     (CURRENT_DATE + 7) + '12:00'::TIME);

-- 3. Class equipment
-- додаєм пари «заняття — інвентар», для яких потрібна однакова кількість інвентарю.
-- Для Morning Yoga кожному учаснику потрібно два блоки, для Strength Basics — дві гантелі.
INSERT INTO class_equipment (class_id, equipment_id, quantity_required)
VALUES
    ((SELECT class_id FROM classes WHERE name = 'Morning Yoga'), (SELECT equipment_id FROM equipment WHERE name = 'Yoga mat'), 12),
    ((SELECT class_id FROM classes WHERE name = 'Morning Yoga'), (SELECT equipment_id FROM equipment WHERE name = 'Yoga block'), 24),
    ((SELECT class_id FROM classes WHERE name = 'Strength Basics'), (SELECT equipment_id FROM equipment WHERE name = 'Dumbbell 3 kg'), 24),
    ((SELECT class_id FROM classes WHERE name = 'Strength Basics'), (SELECT equipment_id FROM equipment WHERE name = 'Resistance band'), 12),
    ((SELECT class_id FROM classes WHERE name = 'Mat Pilates'), (SELECT equipment_id FROM equipment WHERE name = 'Yoga mat'), 12),
    ((SELECT class_id FROM classes WHERE name = 'Mat Pilates'), (SELECT equipment_id FROM equipment WHERE name = 'Pilates ring'), 12),
    ((SELECT class_id FROM classes WHERE name = 'Indoor Cycling'), (SELECT equipment_id FROM equipment WHERE name = 'Indoor bike'), 14),
    ((SELECT class_id FROM classes WHERE name = 'Step Aerobics'), (SELECT equipment_id FROM equipment WHERE name = 'Step platform'), 16),
    ((SELECT class_id FROM classes WHERE name = 'Squats with a Ball'), (SELECT equipment_id FROM equipment WHERE name = 'Fitness ball'), 10),
    ((SELECT class_id FROM classes WHERE name = 'Stretching'), (SELECT equipment_id FROM equipment WHERE name = 'Yoga mat'), 15),
    ((SELECT class_id FROM classes WHERE name = 'Stretching'), (SELECT equipment_id FROM equipment WHERE name = 'Yoga strap'), 15),
    ((SELECT class_id FROM classes WHERE name = 'Core Stability'), (SELECT equipment_id FROM equipment WHERE name = 'Yoga mat'), 12),
    ((SELECT class_id FROM classes WHERE name = 'Core Stability'), (SELECT equipment_id FROM equipment WHERE name = 'Resistance band'), 12),
    ((SELECT class_id FROM classes WHERE name = 'Foam Rolling'), (SELECT equipment_id FROM equipment WHERE name = 'Foam roller'), 10),
    ((SELECT class_id FROM classes WHERE name = 'Foam Rolling'), (SELECT equipment_id FROM equipment WHERE name = 'Yoga mat'), 10),
    ((SELECT class_id FROM classes WHERE name = 'Yoga Workshop'), (SELECT equipment_id FROM equipment WHERE name = 'Yoga mat'), 16),
    ((SELECT class_id FROM classes WHERE name = 'Yoga Workshop'), (SELECT equipment_id FROM equipment WHERE name = 'Yoga block'), 32),
    ((SELECT class_id FROM classes WHERE name = 'Yoga Workshop'), (SELECT equipment_id FROM equipment WHERE name = 'Yoga strap'), 16),
    ((SELECT class_id FROM classes WHERE name = 'Beginner Pilates'), (SELECT equipment_id FROM equipment WHERE name = 'Yoga mat'), 10),
    ((SELECT class_id FROM classes WHERE name = 'Beginner Pilates'), (SELECT equipment_id FROM equipment WHERE name = 'Pilates ring'), 10)
ON CONFLICT (class_id, equipment_id) DO NOTHING;
-- 4. Updates
-- Двоє відвідувачів взяли по килимку для йоги.
UPDATE equipment
SET quantity_free = quantity_free - 2
WHERE name = 'Yoga mat' AND quantity_free = 26;

-- Переносимо початок і завершення Yoga Workshop на 30 хвилин пізніше.
UPDATE classes
SET starts_at = starts_at + INTERVAL '30 minutes',
    ends_at = ends_at + INTERVAL '30 minutes'
WHERE name = 'Yoga Workshop' AND starts_at = (CURRENT_DATE + 6) + '12:00'::TIME;

SELECT name, starts_at, ends_at
FROM classes
WHERE name = 'Yoga Workshop';

-- До групи Beginner Pilates приєдналися ще двоє учасників. Кожному потрібні килимок і кільце.
UPDATE class_equipment
SET quantity_required = quantity_required + 2
WHERE class_id IN (SELECT class_id FROM classes WHERE name = 'Beginner Pilates')
  AND quantity_required = 10;

-- 5. Deletions
-- Скасовуємо заняття Foam Rolling. ON DELETE CASCADE автоматично видалить пов’язані записи з class_equipment.
DELETE FROM classes
WHERE name = 'Foam Rolling' AND starts_at = (CURRENT_DATE + 6) + '10:00'::TIME;

-- Списуємо зламану бігову доріжку.
DELETE FROM equipment
WHERE name = 'Treadmill' AND status = 'broken';

-- 6. Optional constraint test
-- INSERT INTO equipment (name, status, quantity_total, quantity_free)
-- VALUES ('Test mat', 'operational', 5, 6);

-- Після видалення маємо 11 занять, 11 видів інвентарю та 18 зв’язків між ними.
SELECT COUNT(*) AS classes_count FROM classes;
SELECT COUNT(*) AS equipment_count FROM equipment;
SELECT COUNT(*) AS links_count FROM class_equipment;

-- ================================================================
