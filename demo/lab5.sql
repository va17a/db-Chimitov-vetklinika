-- 1. Проверяем объём главной таблицы.
SELECT count(*) AS pets_count FROM pets;

-- 2. Карточка владельца: все поля питомцев до индекса.
BEGIN;
DROP INDEX pets_owner_card_idx;
-- expect: plan seq
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM pets WHERE owner_id = 1;
ROLLBACK;

-- 3. Карточка владельца после создания индекса.
-- expect: plan index
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM pets WHERE owner_id = 1;

-- 4. Собаки, родившиеся в заданный день, до составного индекса.
BEGIN;
DROP INDEX pets_species_birth_date_idx;
-- expect: plan seq
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM pets
WHERE species = 'Собака'
  AND birth_date >= DATE '2024-01-01'
  AND birth_date < DATE '2024-01-02';
ROLLBACK;

-- 5. Тот же отбор после создания составного индекса.
-- expect: plan index
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM pets
WHERE species = 'Собака'
  AND birth_date >= DATE '2024-01-01'
  AND birth_date < DATE '2024-01-02';

-- 6. Поиск по кличке без учёта регистра до функционального индекса.
BEGIN;
DROP INDEX pets_lower_name_idx;
-- expect: plan seq
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM pets WHERE lower(name) = lower('БАРСИК 4242');
ROLLBACK;

-- 7. Та же кличка после создания функционального индекса (★).
-- expect: plan pets_lower_name_idx
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM pets WHERE lower(name) = lower('БАРСИК 4242');

-- 8. Поиск всех собак: чтение большей части таблицы последовательным перебором.
-- expect: plan seq
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM pets WHERE species = 'Собака';

-- 9. Имя и вид питомца уже хранятся в покрывающем индексе (★).
VACUUM (ANALYZE) pets;
-- expect: plan only
EXPLAIN (ANALYZE, BUFFERS)
SELECT name, species FROM pets WHERE owner_id = 1;

-- 10. Полнотекстовый поиск по заметкам использует GIN (★★).
-- expect: plan pets_notes_fts_idx
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, name, notes
FROM pets
WHERE to_tsvector('russian', coalesce(notes, ''))
      @@ plainto_tsquery('russian', 'дерматит');

-- 11. Поиск той же подстроки через LIKE использует последовательное чтение.
-- expect: plan seq
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, name, notes
FROM pets
WHERE notes LIKE '%дерматит%';

-- 12. Размер таблицы, всех её индексов и отдельных индексов.
SELECT pg_size_pretty(pg_table_size('pets')) AS table_size,
       pg_size_pretty(pg_indexes_size('pets')) AS indexes_size;

SELECT indexrelid::regclass AS index_name,
       pg_size_pretty(pg_relation_size(indexrelid)) AS index_size
FROM pg_index
WHERE indrelid = 'pets'::regclass
ORDER BY indexrelid::regclass::text;
