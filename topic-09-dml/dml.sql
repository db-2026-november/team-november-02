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
     CURRENT_DATE + 1 + TIME '08:00',
     CURRENT_DATE + 1 + TIME '09:00'),
    ('Strength Basics', 'weekly', 2,
     CURRENT_DATE + 1 + TIME '18:00',
     CURRENT_DATE + 1 + TIME '18:50'),
    ('Mat Pilates', 'weekly', 3,
     CURRENT_DATE + 2 + TIME '09:00',
     CURRENT_DATE + 2 + TIME '09:55'),
    ('Indoor Cycling', 'weekly', 4,
     CURRENT_DATE + 2 + TIME '19:00',
     CURRENT_DATE + 2 + TIME '19:45'),
    ('Step Aerobics', 'weekly', 5,
     CURRENT_DATE + 3 + TIME '17:00',
     CURRENT_DATE + 3 + TIME '17:45'),
    ('Squats with a Ball', 'biweekly', 6,
     CURRENT_DATE + 3 + TIME '18:00',
     CURRENT_DATE + 3 + TIME '19:00'),
    ('Stretching', 'weekly', 7,
     CURRENT_DATE + 4 + TIME '08:00',
     CURRENT_DATE + 4 + TIME '08:45'),
    ('Dance Fitness', 'weekly', 8,
     CURRENT_DATE + 4 + TIME '18:00',
     CURRENT_DATE + 4 + TIME '18:30'),
    ('Core Stability', 'biweekly', 9,
     CURRENT_DATE + 5 + TIME '17:00',
     CURRENT_DATE + 5 + TIME '17:45'),
    ('Foam Rolling', 'once', 10,
     CURRENT_DATE + 6 + TIME '10:00',
     CURRENT_DATE + 6 + TIME '10:40'),
    ('Yoga Workshop', 'once', 1,
     CURRENT_DATE + 6 + TIME '12:00',
     CURRENT_DATE + 6 + TIME '13:30'),
    ('Beginner Pilates', 'once', 3,
     CURRENT_DATE + 7 + TIME '11:00',
     CURRENT_DATE + 7 + TIME '12:00');

-- 3. Class equipment
-- додаєм пари «заняття — інвентар», для яких потрібна однакова кількість інвентарю.
INSERT INTO class_equipment (class_id, equipment_id, quantity_required)
SELECT c.class_id, e.equipment_id, 12
FROM classes c
CROSS JOIN equipment e
WHERE (c.name IN ('Morning Yoga', 'Mat Pilates', 'Core Stability') AND e.name = 'Yoga mat')
   OR (c.name IN ('Strength Basics', 'Core Stability') AND e.name = 'Resistance band')
   OR (c.name = 'Mat Pilates' AND e.name = 'Pilates ring');

-- Для Morning Yoga кожному учаснику потрібно два блоки, для Strength Basics — дві гантелі.
INSERT INTO class_equipment (class_id, equipment_id, quantity_required)
SELECT c.class_id, e.equipment_id, 24
FROM classes c
CROSS JOIN equipment e
WHERE (c.name = 'Morning Yoga' AND e.name = 'Yoga block')
   OR (c.name = 'Strength Basics' AND e.name = 'Dumbbell 3 kg');

INSERT INTO class_equipment (class_id, equipment_id, quantity_required)
SELECT c.class_id, e.equipment_id, 10
FROM classes c
CROSS JOIN equipment e
WHERE (c.name = 'Squats with a Ball' AND e.name = 'Fitness ball')
   OR (c.name = 'Foam Rolling' AND e.name IN ('Foam roller', 'Yoga mat'))
   OR (c.name = 'Beginner Pilates' AND e.name IN ('Yoga mat', 'Pilates ring'));

INSERT INTO class_equipment (class_id, equipment_id, quantity_required)
SELECT c.class_id, e.equipment_id, 14
FROM classes c
CROSS JOIN equipment e
WHERE c.name = 'Indoor Cycling' AND e.name = 'Indoor bike';

INSERT INTO class_equipment (class_id, equipment_id, quantity_required)
SELECT c.class_id, e.equipment_id, 15
FROM classes c
CROSS JOIN equipment e
WHERE c.name = 'Stretching' AND e.name IN ('Yoga mat', 'Yoga strap');

INSERT INTO class_equipment (class_id, equipment_id, quantity_required)
SELECT c.class_id, e.equipment_id, 16
FROM classes c
CROSS JOIN equipment e
WHERE (c.name = 'Step Aerobics' AND e.name = 'Step platform')
   OR (c.name = 'Yoga Workshop' AND e.name IN ('Yoga mat', 'Yoga strap'));

INSERT INTO class_equipment (class_id, equipment_id, quantity_required)
SELECT c.class_id, e.equipment_id, 32
FROM classes c
CROSS JOIN equipment e
WHERE c.name = 'Yoga Workshop' AND e.name = 'Yoga block';

-- 4. Updates
-- Двоє відвідувачів взяли по килимку для йоги.
UPDATE equipment
SET quantity_free = quantity_free - 2
WHERE name = 'Yoga mat' AND quantity_free >= 2;

-- Переносимо початок і завершення Yoga Workshop на 30 хвилин пізніше.
UPDATE classes
SET starts_at = CURRENT_DATE + 6 + TIME '12:30',
    ends_at = CURRENT_DATE + 6 + TIME '14:00'
WHERE name = 'Yoga Workshop' AND starts_at = CURRENT_DATE + 6 + TIME '12:00';

-- До групи Beginner Pilates приєдналися ще двоє учасників. Кожному потрібні килимок і кільце.
UPDATE class_equipment
SET quantity_required = quantity_required + 2
WHERE class_id IN (SELECT class_id FROM classes WHERE name = 'Beginner Pilates');

-- 5. Deletions
-- Скасовуємо заняття Foam Rolling. ON DELETE CASCADE автоматично видалить пов’язані записи з class_equipment.
DELETE FROM classes
WHERE name = 'Foam Rolling' AND starts_at = CURRENT_DATE + 6 + TIME '10:00';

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