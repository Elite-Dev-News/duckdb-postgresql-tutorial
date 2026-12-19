-- Chapter: a read-only analytics role with a statement timeout (run from the repo root)
.shell docker compose exec -T db psql -U shop -d shop < sql/03-analyst-role.sql

CREATE SECRET analyst_pg (TYPE postgres, HOST '127.0.0.1', PORT 5438, DATABASE 'shop', USER 'analyst', PASSWORD 'analyst_dev_pw');
ATTACH '' AS ro (TYPE postgres, SECRET analyst_pg, READ_ONLY);
SHOW TABLES FROM ro;

-- 1. The role can log in and see the tables, but not read them yet.
SELECT count(*) FROM ro.orders;

-- 2. Grant read access to everything (Postgres 14+ built-in role).
.shell docker compose exec -T db psql -U shop -d shop -c "GRANT pg_read_all_data TO analyst"
SELECT count(*) FROM ro.orders;

-- 3. Cap how long any single statement from this role may run.
.shell docker compose exec -T db psql -U shop -d shop -c "ALTER ROLE analyst SET statement_timeout = '250ms'"
DETACH ro;
ATTACH '' AS ro (TYPE postgres, SECRET analyst_pg, READ_ONLY);
SELECT * FROM postgres_query('ro', 'SELECT current_user, current_setting(''statement_timeout'') AS statement_timeout');
.timer on
-- Top customers: pushed down to Postgres as ONE big statement, which takes longer than 250 ms.
SELECT customer_id, sum(amount) AS spent FROM ro.orders GROUP BY 1 ORDER BY 2 DESC LIMIT 3;
-- Monthly median: DuckDB reads the table in many small slices, each one well under 250 ms.
SELECT date_trunc('month', created_at) AS month, median(amount) AS median_order
FROM ro.orders GROUP BY 1 ORDER BY 1 LIMIT 3;

-- Back to a realistic limit for the rest of the lab (and for python/report.py).
.shell docker compose exec -T db psql -U shop -d shop -c "ALTER ROLE analyst SET statement_timeout = '5min'"
