-- Resolve existing duplicate names (case-insensitive, ignoring outer spaces)
-- before applying this migration if the unique index reports a conflict.
-- Find candidate duplicates first with:
-- SELECT LOWER(TRIM(name)) AS normalized_name, COUNT(*) AS duplicates
-- FROM plant_locations
-- GROUP BY LOWER(TRIM(name))
-- HAVING COUNT(*) > 1;
ALTER TABLE plant_locations
  ADD COLUMN normalized_name VARCHAR(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin
    GENERATED ALWAYS AS (LOWER(TRIM(name))) STORED,
  ADD UNIQUE KEY uq_plant_locations_normalized_name (normalized_name);
