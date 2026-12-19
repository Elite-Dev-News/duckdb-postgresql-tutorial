-- Chapter: DuckDB caches the Postgres schema (run from the repo root)
CREATE SECRET (TYPE postgres, HOST '127.0.0.1', PORT 5438, DATABASE 'shop', USER 'shop', PASSWORD 'shop_dev_pw');
ATTACH '' AS pg (TYPE postgres, READ_ONLY);
SELECT current_setting('pg_staleness_query_enabled') AS staleness_check;
SELECT * FROM pg.customers ORDER BY id LIMIT 1;

-- A migration adds a column while this DuckDB session is open.
.shell docker compose exec -T db psql -U shop -d shop -c "ALTER TABLE customers ADD COLUMN tier text NOT NULL DEFAULT 'bronze'"
SELECT * FROM pg.customers ORDER BY id LIMIT 1;

-- Clear the cached schema and ask again.
CALL postgres_clear_cache();
SELECT * FROM pg.customers ORDER BY id LIMIT 1;

-- The migration is rolled back: the column DuckDB now remembers is gone.
.shell docker compose exec -T db psql -U shop -d shop -c "ALTER TABLE customers DROP COLUMN tier"
SELECT * FROM pg.customers ORDER BY id LIMIT 1;
CALL postgres_clear_cache();
SELECT * FROM pg.customers ORDER BY id LIMIT 1;
