-- Chapter: who does the work? (run from the repo root)
CREATE SECRET (TYPE postgres, HOST '127.0.0.1', PORT 5438, DATABASE 'shop', USER 'shop', PASSWORD 'shop_dev_pw');
ATTACH '' AS pg (TYPE postgres, READ_ONLY);

-- 1. Revenue per month: DuckDB rewrites this into Postgres SQL and Postgres runs it.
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

-- 2. Median order value per month: Postgres can't run DuckDB's median, so DuckDB pulls the rows.
.timer off
EXPLAIN
SELECT date_trunc('month', created_at) AS month, median(amount) AS median_order
FROM pg.orders GROUP BY 1 ORDER BY 1;
.timer on
SELECT date_trunc('month', created_at) AS month, median(amount) AS median_order
FROM pg.orders GROUP BY 1 ORDER BY 1;
SELECT date_trunc('month', created_at) AS month, median(amount) AS median_order
FROM pg.orders GROUP BY 1 ORDER BY 1;
SELECT date_trunc('month', created_at) AS month, median(amount) AS median_order
FROM pg.orders GROUP BY 1 ORDER BY 1;

-- 3. Join live Postgres data to a local marketing CSV: return on ad spend per country.
.timer off
SELECT * FROM 'data/ad_spend.csv' LIMIT 3;
EXPLAIN
SELECT c.country, sum(o.amount) AS revenue, a.spend,
       round(sum(o.amount) / a.spend, 2) AS roas
FROM pg.orders o
JOIN pg.customers c ON c.id = o.customer_id
JOIN (SELECT country, sum(ad_spend_usd)::DECIMAL(12,2) AS spend FROM 'data/ad_spend.csv' GROUP BY 1) a
  ON a.country = c.country
GROUP BY c.country, a.spend ORDER BY roas DESC;
.timer on
SELECT c.country, sum(o.amount) AS revenue, a.spend,
       round(sum(o.amount) / a.spend, 2) AS roas
FROM pg.orders o
JOIN pg.customers c ON c.id = o.customer_id
JOIN (SELECT country, sum(ad_spend_usd)::DECIMAL(12,2) AS spend FROM 'data/ad_spend.csv' GROUP BY 1) a
  ON a.country = c.country
GROUP BY c.country, a.spend ORDER BY roas DESC;
SELECT c.country, sum(o.amount) AS revenue, a.spend,
       round(sum(o.amount) / a.spend, 2) AS roas
FROM pg.orders o
JOIN pg.customers c ON c.id = o.customer_id
JOIN (SELECT country, sum(ad_spend_usd)::DECIMAL(12,2) AS spend FROM 'data/ad_spend.csv' GROUP BY 1) a
  ON a.country = c.country
GROUP BY c.country, a.spend ORDER BY roas DESC;
SELECT c.country, sum(o.amount) AS revenue, a.spend,
       round(sum(o.amount) / a.spend, 2) AS roas
FROM pg.orders o
JOIN pg.customers c ON c.id = o.customer_id
JOIN (SELECT country, sum(ad_spend_usd)::DECIMAL(12,2) AS spend FROM 'data/ad_spend.csv' GROUP BY 1) a
  ON a.country = c.country
GROUP BY c.country, a.spend ORDER BY roas DESC;
