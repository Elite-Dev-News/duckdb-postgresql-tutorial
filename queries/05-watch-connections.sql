-- Run in a second terminal while 05-big-scan.sql runs: how many connections does DuckDB open?
SELECT to_char(clock_timestamp(), 'HH24:MI:SS.MS') AS at,
       count(*) FILTER (WHERE application_name = 'DuckDB') AS duckdb_connections
FROM pg_stat_activity \watch i=0.1 c=12
