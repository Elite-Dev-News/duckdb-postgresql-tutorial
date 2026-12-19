-- Chapter: copy once to Parquet, then analyse the file (run from the repo root)
CREATE SECRET (TYPE postgres, HOST '127.0.0.1', PORT 5438, DATABASE 'shop', USER 'shop', PASSWORD 'shop_dev_pw');
ATTACH '' AS pg (TYPE postgres, READ_ONLY);
.timer on
COPY (FROM pg.orders) TO 'orders.parquet' (FORMAT parquet, COMPRESSION zstd);
COPY (FROM pg.orders) TO 'orders.parquet' (FORMAT parquet, COMPRESSION zstd);
COPY (FROM pg.orders) TO 'orders.parquet' (FORMAT parquet, COMPRESSION zstd);
COPY (FROM pg.customers) TO 'customers.parquet' (FORMAT parquet, COMPRESSION zstd);
.timer off
SELECT count(*) AS orders FROM 'orders.parquet';
DESCRIBE FROM 'orders.parquet';
.timer on
-- Same three questions, now from the files: no Postgres involved.
SELECT date_trunc('month', created_at) AS month, sum(amount) AS revenue
FROM 'orders.parquet' GROUP BY 1 ORDER BY 1;
SELECT date_trunc('month', created_at) AS month, sum(amount) AS revenue
FROM 'orders.parquet' GROUP BY 1 ORDER BY 1;
SELECT date_trunc('month', created_at) AS month, sum(amount) AS revenue
FROM 'orders.parquet' GROUP BY 1 ORDER BY 1;
SELECT date_trunc('month', created_at) AS month, median(amount) AS median_order
FROM 'orders.parquet' GROUP BY 1 ORDER BY 1;
SELECT date_trunc('month', created_at) AS month, median(amount) AS median_order
FROM 'orders.parquet' GROUP BY 1 ORDER BY 1;
SELECT date_trunc('month', created_at) AS month, median(amount) AS median_order
FROM 'orders.parquet' GROUP BY 1 ORDER BY 1;
SELECT c.country, sum(o.amount) AS revenue, a.spend,
       round(sum(o.amount) / a.spend, 2) AS roas
FROM 'orders.parquet' o
JOIN 'customers.parquet' c ON c.id = o.customer_id
JOIN (SELECT country, sum(ad_spend_usd)::DECIMAL(12,2) AS spend FROM 'data/ad_spend.csv' GROUP BY 1) a
  ON a.country = c.country
GROUP BY c.country, a.spend ORDER BY roas DESC;
SELECT c.country, sum(o.amount) AS revenue, a.spend,
       round(sum(o.amount) / a.spend, 2) AS roas
FROM 'orders.parquet' o
JOIN 'customers.parquet' c ON c.id = o.customer_id
JOIN (SELECT country, sum(ad_spend_usd)::DECIMAL(12,2) AS spend FROM 'data/ad_spend.csv' GROUP BY 1) a
  ON a.country = c.country
GROUP BY c.country, a.spend ORDER BY roas DESC;
SELECT c.country, sum(o.amount) AS revenue, a.spend,
       round(sum(o.amount) / a.spend, 2) AS roas
FROM 'orders.parquet' o
JOIN 'customers.parquet' c ON c.id = o.customer_id
JOIN (SELECT country, sum(ad_spend_usd)::DECIMAL(12,2) AS spend FROM 'data/ad_spend.csv' GROUP BY 1) a
  ON a.country = c.country
GROUP BY c.country, a.spend ORDER BY roas DESC;
