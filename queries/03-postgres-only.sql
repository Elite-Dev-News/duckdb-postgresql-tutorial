-- The same questions asked straight to Postgres, for comparison:
--   docker compose exec -T db psql -U shop -d shop -e < queries/03-postgres-only.sql
\timing on
SELECT date_trunc('month', created_at) AS month, sum(amount) AS revenue
FROM orders GROUP BY 1 ORDER BY 1;
SELECT date_trunc('month', created_at) AS month, sum(amount) AS revenue
FROM orders GROUP BY 1 ORDER BY 1;
SELECT date_trunc('month', created_at) AS month, sum(amount) AS revenue
FROM orders GROUP BY 1 ORDER BY 1;
SELECT date_trunc('month', created_at) AS month,
       percentile_cont(0.5) WITHIN GROUP (ORDER BY amount) AS median_order
FROM orders GROUP BY 1 ORDER BY 1;
SELECT date_trunc('month', created_at) AS month,
       percentile_cont(0.5) WITHIN GROUP (ORDER BY amount) AS median_order
FROM orders GROUP BY 1 ORDER BY 1;
SELECT date_trunc('month', created_at) AS month,
       percentile_cont(0.5) WITHIN GROUP (ORDER BY amount) AS median_order
FROM orders GROUP BY 1 ORDER BY 1;
