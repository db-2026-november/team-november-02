# TEAMWORK - Topic 04 (SQL DDL)

## Склад команди
- Команда: Rostyslav Prorochenko, Liliia Uboha, Vitaliy-Yuriy Mykhalyak, Vitalii Meshko
- Варіант предметної області: Variant 2 — Fitness Center Management

## Таблиця внесків
| Учасник | Роль у команді | Що зроблено | Артефакти / файли |
|---|---|---|---|
| Liliia Uboha | DDL | Створено таблиці Trainers (MVP) та TrainerSpecializations (Final) у PostgreSQL. Визначено первинні та зовнішні ключі, обмеження NOT NULL та UNIQUE. Перевірено структуру таблиць у Supabase. | DDL SQL file |
| Rostyslav Prorochenko | DDL | Створено таблиці Attendance (MVP) та PersonalTraining (Final) у PostgreSQL. Додано зовнішні ключі на members і Trainers та обмеження NOT NULL. Через розширення btree_gist додано два обмеження EXCLUDE, які не дають клієнту або тренеру мати тренування, що перекриваються в часі (тривалість тренування — 1 година). | `ddl.sql` |
| Vitalii Meshko | DDL | Створено таблиці Classes (MVP), Equipment та Class_Equipment (Final) у PostgreSQL. Визначено первинні та зовнішні ключі, обмеження NOT NULL і CHECK. Реалізовано зв’язок Many-to-Many між Classes та Equipment через проміжну таблицю зі складеним первинним ключем. Додано індекс для прискорення пошуку занять за датою та часом початку. | `ddl.sql` |
| Vitalii-Yuriy Mykhalyak | DDL | Створено таблиці members, memberships (MVP) та progress (Final) у PostgreSQL. Визначено первинні та зовнішні ключі, обмеження NOT NULL, UNIQUE та CHECK (зокрема для валідації email, непорожнього імені та коректності дат). Додано індекси для прискорення пошуку абонементів і записів прогресу за клієнтом та датою. Перевірено структуру таблиць у Supabase. | `ddl.sql` |

## Контекст теми
Опишіть, хто відповідав за: створення таблиць, PK/FK, constraints, indexes, порядок секцій у `ddl.sql` та перевірку виконання скрипта у PostgreSQL.

## Коротке обґрунтування командного підходу
1. Як ви розподілили DDL-об'єкти між учасниками: ...
2. Чому обрали саме такий поділ роботи: ...
3. Як перевіряли відповідність DDL вашій ER-діаграмі: ...
