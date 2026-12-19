-- Side note: naming a brand-new column directly made DuckDB reload that table's schema by itself.
CREATE SECRET (TYPE postgres, HOST '127.0.0.1', PORT 5438, DATABASE 'shop', USER 'shop', PASSWORD 'shop_dev_pw');
ATTACH '' AS pg (TYPE postgres, READ_ONLY);
SELECT count(*) AS columns_known FROM duckdb_columns() WHERE database_name = 'pg' AND table_name = 'customers';
.shell docker compose exec -T db psql -U shop -d shop -c "ALTER TABLE customers ADD COLUMN tier text NOT NULL DEFAULT 'bronze'"
SELECT count(*) AS columns_known FROM duckdb_columns() WHERE database_name = 'pg' AND table_name = 'customers';
SELECT tier, count(*) AS customers FROM pg.customers GROUP BY 1;
SELECT count(*) AS columns_known FROM duckdb_columns() WHERE database_name = 'pg' AND table_name = 'customers';
.shell docker compose exec -T db psql -U shop -d shop -c "ALTER TABLE customers DROP COLUMN tier"
