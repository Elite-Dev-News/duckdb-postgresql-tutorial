-- 200,000 customers and 5,000,000 orders across 2026. Takes about a minute.
SELECT setseed(0.28);

INSERT INTO customers (name, email, country, created_at)
SELECT 'Customer ' || g,
       'customer' || g || '@example.com',
       (ARRAY['US','US','US','IN','IN','GB','DE','BR','JP','CA'])[1 + floor(random() * 10)::int],
       timestamptz '2024-01-01 00:00+00' + random() * interval '730 days'
FROM generate_series(1, 200000) AS g;

INSERT INTO orders (customer_id, status, amount, details, created_at)
SELECT 1 + floor(random() * 200000)::int,
       CASE WHEN r < 0.60 THEN 'paid' WHEN r < 0.85 THEN 'shipped'
            WHEN r < 0.95 THEN 'pending' ELSE 'refunded' END::order_status,
       round((5 * exp(random() * 4))::numeric, 2),
       jsonb_build_object(
         'channel', (ARRAY['web','app','store'])[1 + floor(random() * 3)::int],
         'items',   1 + floor(random() * 5)::int),
       timestamptz '2026-01-01 00:00+00' + random() * interval '351 days'
FROM (SELECT g, random() AS r FROM generate_series(1, 5000000) AS g) AS s;

INSERT INTO fx_rates VALUES
  ('EUR', 1.0434782608695652173913043478),
  ('GBP', 1.2658227848101265822784810127),
  ('INR', 0.0110619469026548672566371681),
  ('JPY', 0.0063856960408684546615581098);

-- Indexes after the bulk load (faster than maintaining them row by row).
CREATE INDEX orders_customer_id_idx ON orders (customer_id);
CREATE INDEX orders_created_at_idx  ON orders (created_at);
VACUUM ANALYZE;
