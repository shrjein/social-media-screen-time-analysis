-- List every column of the table with its data type
-- (reads Postgres's built-in catalog, not the data itself)
SELECT
    ordinal_position,
    column_name,
    data_type,
    is_nullable,
    character_maximum_length,
    numeric_precision,
    numeric_scale
FROM information_schema.columns
WHERE table_schema = 'analytics'
  AND table_name = 'raw_social_media_screen_time'
ORDER BY ordinal_position;
