-- По десять питомцев на каждого из 10 000 синтетических владельцев.
-- Начальные записи и триггер аудита питомцев сохраняются.
WITH generated_owners AS (
    INSERT INTO owners (full_name, phone, address)
    SELECT 'Владелец № ' || n,
           '+7800555' || lpad((n - 1)::text, 4, '0'),
           'ул. Ветеринарная, ' || n
    FROM generate_series(1, 10000) AS series(n)
    ON CONFLICT (phone) DO UPDATE SET phone = EXCLUDED.phone
    RETURNING id, right(phone, 4)::integer AS owner_number
),
generated_pets AS (
    SELECT o.id AS owner_id, o.owner_number * 10 + p.n AS n
    FROM generated_owners AS o
    CROSS JOIN generate_series(1, 10) AS p(n)
)
INSERT INTO pets (owner_id, name, species, birth_date, microchip_number, notes)
SELECT owner_id,
       (ARRAY['Рекс', 'Мурка', 'Барсик', 'Кеша', 'Буся'])[1 + n % 5] || ' ' || n,
       CASE
           WHEN n % 10 < 6 THEN 'Собака'
           WHEN n % 10 < 9 THEN 'Кошка'
           ELSE 'Попугай'
       END,
       DATE '2024-01-01' - n % 3650,
       'LAB5-' || lpad(n::text, 6, '0'),
       CASE
           WHEN n % 2000 = 0 THEN 'Хронический дерматит, требуется повторный осмотр'
           WHEN n % 4 = 0 THEN 'Рекомендован контроль веса'
           ELSE 'Плановый осмотр, жалоб нет'
       END
FROM generated_pets
ORDER BY n
ON CONFLICT (microchip_number) DO NOTHING;
