-- Chapter: the "forgot TYPE postgres" trap
-- No (TYPE postgres): DuckDB treats the string as a FILE NAME and creates a new, empty DuckDB file.
ATTACH 'host=127.0.0.1 port=5438 dbname=shop user=shop password=shop_dev_pw' AS shop;
SHOW TABLES FROM shop;
SELECT count(*) FROM shop.orders;

-- And a wrong password prints the whole connection string in the error.
ATTACH 'host=127.0.0.1 port=5438 dbname=shop user=shop password=wrong_pw' AS pg (TYPE postgres);

-- The fix: say TYPE postgres (and READ_ONLY), then check what you attached.
ATTACH 'host=127.0.0.1 port=5438 dbname=shop user=shop password=shop_dev_pw' AS pg (TYPE postgres, READ_ONLY);
SHOW TABLES FROM pg;
