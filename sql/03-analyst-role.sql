-- A separate login just for DuckDB / analytics. Starts with NO access to the tables.
DROP ROLE IF EXISTS analyst;
CREATE ROLE analyst LOGIN PASSWORD 'analyst_dev_pw';
-- Later steps (queries/07-analyst-role.sql runs them):
--   GRANT pg_read_all_data TO analyst;                    -- read every table, write nothing
--   ALTER ROLE analyst SET statement_timeout = '250ms';   -- tiny on purpose; use e.g. '5min' in real life
