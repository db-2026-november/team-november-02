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
  class_id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  schedule VARCHAR(50) NOT NULL CHECK (schedule IN ('once', 'weekly', 'biweekly')),
  trainer_id INT NOT NULL,
  starts_at TIMESTAMP NOT NULL,
  ends_at TIMESTAMP NOT NULL CHECK (ends_at > starts_at),

  FOREIGN KEY (trainer_id) REFERENCES Trainers(trainer_id) ON DELETE RESTRICT
);

-- Final Version
CREATE TABLE Equipment (
  equipment_id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  status VARCHAR(50) NOT NULL CHECK (status IN ('operational', 'maintenance', 'broken')),
  quantity_total INT NOT NULL CHECK (quantity_total >= 0),
  quantity_free INT NOT NULL CHECK (quantity_free >= 0),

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
-- Vitaliy-Yuriy Mykhalyak - members, memberships, progress
-- ================================================================

-- MVP
CREATE TABLE members (
    member_id   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL CHECK (LENGTH(TRIM(full_name)) > 0),
    email       VARCHAR(100) NOT NULL UNIQUE CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    phone       VARCHAR(20)  NOT NULL
);

-- MVP
CREATE TABLE memberships (
    membership_id   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    member_id       INT           NOT NULL,
    membership_type VARCHAR(20)   NOT NULL CHECK (membership_type IN ('monthly', 'yearly', 'premium')),
    start_date      DATE          NOT NULL,
    end_date        DATE          NOT NULL,
    price           NUMERIC(8, 2) NOT NULL CHECK (price >= 0),
    status          VARCHAR(20)   NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'expired', 'frozen')),

    FOREIGN KEY (member_id)
        REFERENCES members(member_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CHECK (end_date >= start_date)
);

-- Final Version
CREATE TABLE progress (
    progress_id        INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    member_id          INT           NOT NULL,
    record_date        DATE          NOT NULL DEFAULT CURRENT_DATE,
    weight_kg          NUMERIC(5, 2) CHECK (weight_kg IS NULL OR (weight_kg > 0 AND weight_kg <= 500)),
    body_fat_pct       NUMERIC(4, 2) CHECK (body_fat_pct IS NULL OR (body_fat_pct >= 0 AND body_fat_pct <= 100)),
    fitness_goal       VARCHAR(255),
    goal_achieved_date DATE,

    FOREIGN KEY (member_id)
        REFERENCES members(member_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CHECK (goal_achieved_date IS NULL OR goal_achieved_date >= record_date)
);

-- Індекси
-- Пошук абонементів конкретного клієнта
CREATE INDEX idx_memberships_member_id ON memberships (member_id);

-- Пошук абонементів за статусом і датою завершення
CREATE INDEX idx_memberships_status_end_date ON memberships (status, end_date);

-- Пошук записів прогресу конкретного клієнта
CREATE INDEX idx_progress_member_id ON progress (member_id);

-- Пошук історії прогресу клієнта за датою (від новіших до старіших)
CREATE INDEX idx_progress_member_record_date ON progress (member_id, record_date DESC);
