-- Поиск по владельцу, покрывающий запрос карточки и внешний ключ pets.
CREATE INDEX IF NOT EXISTS pets_owner_card_idx ON pets (owner_id) INCLUDE (name, species);

-- Сначала равенство по виду, затем диапазон дат рождения.
CREATE INDEX IF NOT EXISTS pets_species_birth_date_idx ON pets (species, birth_date);

CREATE INDEX IF NOT EXISTS pets_lower_name_idx ON pets (lower(name));

-- Внешние ключи. Для visit_procedures(visit_id) уже подходит первичный ключ.
CREATE INDEX IF NOT EXISTS visits_pet_id_idx ON visits (pet_id);
CREATE INDEX IF NOT EXISTS visits_doctor_id_idx ON visits (doctor_id);
CREATE INDEX IF NOT EXISTS visit_procedures_procedure_id_idx ON visit_procedures (procedure_id);

CREATE INDEX IF NOT EXISTS pets_notes_fts_idx ON pets
    USING gin (to_tsvector('russian', coalesce(notes, '')));

VACUUM (ANALYZE) pets;
ANALYZE visits;
ANALYZE visit_procedures;
