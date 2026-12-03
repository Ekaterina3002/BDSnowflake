BEGIN;

SET DateStyle TO 'ISO, MDY';

TRUNCATE TABLE public.mock_data RESTART IDENTITY;

DO $$
DECLARE
    file_name TEXT;
    column_list TEXT;
BEGIN
    SELECT string_agg(quote_ident(column_name), ', '
                      ORDER BY ordinal_position)
    INTO column_list
    FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'mock_data'
      AND column_name NOT IN ('row_id', 'source_file');

    FOR file_name IN
        SELECT name
        FROM pg_ls_dir('/data') AS files(name)
        WHERE name LIKE '%.csv'
        ORDER BY name
    LOOP
        EXECUTE format(
            'ALTER TABLE public.mock_data
             ALTER COLUMN source_file SET DEFAULT %L',
            file_name
        );

        EXECUTE format(
            'COPY public.mock_data (%s)
             FROM %L
             WITH (FORMAT CSV, HEADER TRUE, ENCODING ''UTF8'')',
            column_list,
            '/data/' || file_name
        );

        RAISE NOTICE 'Imported: %', file_name;
    END LOOP;

    ALTER TABLE public.mock_data
        ALTER COLUMN source_file DROP DEFAULT;
END $$;

COMMIT;
