-- Chapter: three type traps (run from the repo root)
CREATE SECRET (TYPE postgres, HOST '127.0.0.1', PORT 5438, DATABASE 'shop', USER 'shop', PASSWORD 'shop_dev_pw');
ATTACH '' AS pg (TYPE postgres, READ_ONLY);

-- Trap 1: numeric WITHOUT precision arrives as DOUBLE, so digits get rounded away.
.shell docker compose exec -T db psql -U shop -d shop -c "SELECT * FROM fx_rates"
SELECT currency, usd_rate, typeof(usd_rate) AS duckdb_type FROM pg.fx_rates;
-- Fix: read it as text (set BEFORE attaching), then cast to an exact DECIMAL yourself.
DETACH pg;
SET pg_numeric_as_varchar = true;
ATTACH '' AS pg (TYPE postgres, READ_ONLY);
SELECT currency, usd_rate, typeof(usd_rate) AS duckdb_type, usd_rate::DECIMAL(38,28) AS exact FROM pg.fx_rates;
-- (numeric(10,2) columns like orders.amount are fine: they arrive as DECIMAL(10,2).)

-- Trap 2: jsonb arrives as plain VARCHAR, not DuckDB's JSON type.
SELECT details, typeof(details) AS duckdb_type FROM pg.orders ORDER BY id LIMIT 2;
-- ->> still works on the text; cast with ::JSON when you want real JSON.
SELECT details->>'channel' AS channel, (details::JSON->'items')::INT AS items FROM pg.orders ORDER BY id LIMIT 2;

-- Trap 3: timestamptz is an instant; "which day" depends on DuckDB's TimeZone setting.
SET TimeZone = 'UTC';
SELECT created_at::DATE AS day, count(*) AS orders, sum(amount) AS revenue
FROM pg.orders WHERE created_at >= '2026-12-01 00:00:00+00' AND created_at < '2026-12-03 00:00:00+00'
GROUP BY 1 ORDER BY 1;
SET TimeZone = 'America/Los_Angeles';
SELECT created_at::DATE AS day, count(*) AS orders, sum(amount) AS revenue
FROM pg.orders WHERE created_at >= '2026-12-01 00:00:00+00' AND created_at < '2026-12-03 00:00:00+00'
GROUP BY 1 ORDER BY 1;
-- Same rows, different day totals. Pick one zone for reports: SET TimeZone = 'UTC';
