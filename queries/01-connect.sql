-- Chapter: connect DuckDB to Postgres (read-only)
INSTALL postgres;
LOAD postgres;
SELECT extension_name, extension_version, installed_from
FROM duckdb_extensions() WHERE extension_name = 'postgres_scanner';

-- Keep the password out of the connection string: put it in a secret.
CREATE SECRET (
  TYPE postgres,
  HOST '127.0.0.1', PORT 5438,
  DATABASE 'shop', USER 'shop', PASSWORD 'shop_dev_pw'
);
ATTACH '' AS pg (TYPE postgres, READ_ONLY);

SHOW TABLES FROM pg;
DESCRIBE pg.orders;
SELECT count(*) AS orders FROM pg.orders;
SELECT id, customer_id, status::VARCHAR AS status, amount, created_at FROM pg.orders ORDER BY id LIMIT 5;
