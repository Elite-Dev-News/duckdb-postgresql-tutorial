-- The fix: cap DuckDB's connection pool BEFORE you attach.
SET pg_pool_max_connections = 8;
CREATE SECRET (TYPE postgres, HOST '127.0.0.1', PORT 5438, DATABASE 'shop', USER 'shop', PASSWORD 'shop_dev_pw');
ATTACH '' AS pg (TYPE postgres, READ_ONLY);
SELECT current_setting('threads') AS threads, current_setting('pg_pool_max_connections') AS pool_max;
.timer on
SELECT details->>'channel' AS channel, median(amount) AS median_order, count(DISTINCT customer_id) AS customers
FROM pg.orders GROUP BY 1 ORDER BY 1;
