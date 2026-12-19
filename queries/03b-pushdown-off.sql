-- Optional: switch remote pushdown off (must be set BEFORE the ATTACH).
-- Now DuckDB pulls the two columns over parallel connections and groups them itself.
SET pg_enable_remote_pushdown = false;
CREATE SECRET (TYPE postgres, HOST '127.0.0.1', PORT 5438, DATABASE 'shop', USER 'shop', PASSWORD 'shop_dev_pw');
ATTACH '' AS pg (TYPE postgres, READ_ONLY);
EXPLAIN
SELECT date_trunc('month', created_at) AS month, sum(amount) AS revenue
FROM pg.orders GROUP BY 1 ORDER BY 1;
.timer on
SELECT date_trunc('month', created_at) AS month, sum(amount) AS revenue
FROM pg.orders GROUP BY 1 ORDER BY 1;
SELECT date_trunc('month', created_at) AS month, sum(amount) AS revenue
FROM pg.orders GROUP BY 1 ORDER BY 1;
SELECT date_trunc('month', created_at) AS month, sum(amount) AS revenue
FROM pg.orders GROUP BY 1 ORDER BY 1;
