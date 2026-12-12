-- ================================================================
-- SQL DDL TEMPLATE (TOPIC 04)
-- ================================================================
-- WHAT SHOULD BE ADDED HERE:
-- 1) Full PostgreSQL DDL for your finalized schema.
-- 2) CREATE TABLE statements for all entities from your ER diagram.
-- 3) Primary keys, foreign keys, NOT NULL, UNIQUE, CHECK constraints.
-- 4) Indexes for important search/join columns.
-- 5) Clean structure and comments (group by tables/constraints/indexes).
--
-- RECOMMENDED ORDER:
-- 1) Tables
-- 2) Constraints (if not inline)
-- 3) Indexes
--
-- TEAM NOTE:
-- Add short attribution comments for who implemented which part.
-- Example:
-- [Name] - users, roles, permissions tables
-- [Name] - orders, payments, invoices tables
--
-- IMPORTANT:
-- The script must run in PostgreSQL and produce a working schema that
-- matches your approved ER diagram and conceptual schema.
-- Submit this as one SQL file.
-- ================================================================

-- Add your DDL below this line

 ================================================================
-- Liliia Uboha - Trainers, TrainerSpecializations

-- MVP
CREATE TABLE trainers (
    trainer_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL
);

-- Final Version
CREATE TABLE trainer_specializations (
    specialization_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    trainer_id INT NOT NULL,
    specialization VARCHAR(100) NOT NULL,

    FOREIGN KEY (trainer_id)
        REFERENCES trainers(trainer_id),

    UNIQUE (trainer_id, specialization)
);

 ================================================================

-- ================================================================
-- Rostyslav Prorochenko - Attendance, PersonalTraining

-- Дозволяє порівнювати integer через = в індексі GiST (потрібно для EXCLUDE)
CREATE EXTENSION IF NOT EXISTS btree_gist;

-- MVP
CREATE TABLE Attendance (
  member_id     integer   NOT NULL,
  attended_date timestamp NOT NULL
);

-- Final Version
CREATE TABLE PersonalTraining (
  member_id     integer   NOT NULL,
  trainer_id    integer   NOT NULL,
  training_date timestamp NOT NULL
);

-- Зовнішні ключі
ALTER TABLE Attendance       ADD FOREIGN KEY (member_id)  REFERENCES members (member_id);
ALTER TABLE PersonalTraining ADD FOREIGN KEY (member_id)  REFERENCES members (member_id);
ALTER TABLE PersonalTraining ADD FOREIGN KEY (trainer_id) REFERENCES Trainers (trainer_id);

-- Клієнт не може мати тренувань, що перекриваються: [training_date, training_date + 1h)
ALTER TABLE PersonalTraining ADD EXCLUDE USING gist (member_id WITH =, tsrange(training_date, training_date + interval '1 hour', '[)') WITH &&);

-- Тренер не може мати тренувань, що перекриваються: [training_date, training_date + 1h)
ALTER TABLE PersonalTraining ADD EXCLUDE USING gist (trainer_id WITH =, tsrange(training_date, training_date + interval '1 hour', '[)') WITH &&);

-- ================================================================
-- Vitalii Meshko - Classes, Equipment, ClassEquipment
-- ================================================================

-- MVP
CREATE TABLE Classes (
  class_id SERIAL,
  name VARCHAR(100) NOT NULL,
  schedule VARCHAR(50) NOT NULL CHECK (schedule IN ('once', 'weekly', 'biweekly')),
  trainer_id INT NOT NULL,
  starts_at TIMESTAMP NOT NULL,
  ends_at TIMESTAMP NOT NULL CHECK (ends_at > starts_at),

  PRIMARY KEY (class_id),
  FOREIGN KEY (trainer_id) REFERENCES Trainers(trainer_id)
);

-- Final Version
CREATE TABLE Equipment (
  equipment_id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  status VARCHAR(50) NOT NULL CHECK (status IN ('operational', 'maintenance', 'broken')),
  quantity_total INT NOT NULL CHECK (quantity_total >= 0),
  quantity_free INT NOT NULL CHECK (quantity_free >= 0),

  PRIMARY KEY (equipment_id),
  CHECK (quantity_free <= quantity_total)
);

CREATE TABLE Class_Equipment (
  class_id INT NOT NULL,
  equipment_id INT NOT NULL,
  quantity_required INT NOT NULL CHECK (quantity_required > 0),

  PRIMARY KEY (class_id, equipment_id),
  FOREIGN KEY (class_id) REFERENCES Classes(class_id) ON DELETE CASCADE,
  FOREIGN KEY (equipment_id) REFERENCES Equipment(equipment_id) ON DELETE CASCADE
);

-- Indexes
-- Пошук занять за часом початку
CREATE INDEX idx_classes_start ON Classes (starts_at);

-- Пошук занять конкретного тренера
CREATE INDEX idx_classes_trainer ON Classes (trainer_id);

-- ================================================================
