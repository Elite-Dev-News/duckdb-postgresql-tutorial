import os
import duckdb

con = duckdb.connect()
con.execute(f"""CREATE SECRET (TYPE postgres, HOST '127.0.0.1', PORT {os.environ.get('PG_PORT', '5438')},
                DATABASE 'shop', USER 'analyst', PASSWORD 'analyst_dev_pw')""")
con.execute("ATTACH '' AS pg (TYPE postgres, READ_ONLY)")
rows = con.sql("""SELECT strftime(created_at, '%Y-%m') AS month, median(amount) AS median_order
                  FROM pg.orders GROUP BY 1 ORDER BY 1""").fetchall()
for month, median_order in rows:
    print(month, median_order)
