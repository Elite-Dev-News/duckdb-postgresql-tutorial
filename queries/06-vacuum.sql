-- Chapter: an open DuckDB transaction stops VACUUM from cleaning up (run from the repo root)
-- A throwaway table the app purges often: 100,000 cart events.
.shell docker compose exec -T db psql -U shop -d shop -c "DROP TABLE IF EXISTS cart_events" -c "CREATE TABLE cart_events AS SELECT g AS id, now() AS added_at FROM generate_series(1, 100000) AS g"

CREATE SECRET (TYPE postgres, HOST '127.0.0.1', PORT 5438, DATABASE 'shop', USER 'shop', PASSWORD 'shop_dev_pw');
ATTACH '' AS pg (TYPE postgres, READ_ONLY);

-- DuckDB opens a transaction and reads (think: a long report, or a notebook left open).
BEGIN;
SELECT count(*) AS cart_events FROM pg.cart_events;

-- Meanwhile the app deletes half the rows, and VACUUM runs.
.shell docker compose exec -T db psql -U shop -d shop -c "DELETE FROM cart_events WHERE id <= 50000"
.shell docker compose exec -T db psql -U shop -d shop -c "VACUUM (VERBOSE) cart_events" 2>&1 | grep tuples:
.shell docker compose exec -T db psql -U shop -d shop -c "SELECT application_name, state, backend_xmin FROM pg_stat_activity WHERE application_name = 'DuckDB'"

-- DuckDB finishes. Now VACUUM can remove the dead rows.
COMMIT;
.shell docker compose exec -T db psql -U shop -d shop -c "VACUUM (VERBOSE) cart_events" 2>&1 | grep tuples:

.shell docker compose exec -T db psql -U shop -d shop -c "DROP TABLE cart_events"
