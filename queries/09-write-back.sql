-- Chapter: write a summary table back into Postgres (run from the repo root, after 04-parquet.sql)
SET TimeZone = 'UTC';
CREATE SECRET (TYPE postgres, HOST '127.0.0.1', PORT 5438, DATABASE 'shop', USER 'shop', PASSWORD 'shop_dev_pw');
ATTACH '' AS pg (TYPE postgres, READ_ONLY);

-- The read-only attach refuses every write.
CREATE TABLE pg.daily_revenue AS SELECT 1 AS x;

-- A second, read-write attach of the same database (same secret).
ATTACH '' AS pg_rw (TYPE postgres);
DROP TABLE IF EXISTS pg_rw.daily_revenue;
.timer on
CREATE TABLE pg_rw.daily_revenue AS
SELECT created_at::DATE AS day, count(*) AS orders, sum(amount) AS revenue
FROM 'orders.parquet'
WHERE status IN ('paid', 'shipped')
GROUP BY 1 ORDER BY 1;
.timer off

-- Check from the Postgres side: a normal table your app can read.
.shell docker compose exec -T db psql -U shop -d shop -c "\d daily_revenue" -c "SELECT * FROM daily_revenue ORDER BY day DESC LIMIT 3"
