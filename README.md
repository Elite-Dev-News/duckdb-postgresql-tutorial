# DuckDB + PostgreSQL Tutorial: fast analytics on your Postgres data

The full code from the Elite Dev News video **DuckDB + PostgreSQL**.

Video: https://youtu.be/guHAYD4C6nE

DuckDB's `postgres` extension lets you attach a running PostgreSQL database and query it with plain SQL from
the DuckDB CLI or Python. Nothing is installed on the Postgres server. This repo is a small online shop
(200,000 customers, 5,000,000 orders) and one SQL file per chapter of the video:

- attach Postgres read-only, with the password kept in a DuckDB secret
- the "forgot `TYPE postgres`" trap that silently creates a local file
- who does the work: since DuckDB 2.0.1 most single-database queries run inside Postgres (remote pushdown);
  DuckDB's own engine kicks in for things Postgres can't do (like `median`) and for joins with local files
- copy a table to Parquet once, then analyse the file
- what it costs the production database: connections, VACUUM blocked by an open transaction, timeouts
- a read-only analytics role with `statement_timeout`
- type traps: unbounded `numeric`, `jsonb`, `timestamptz` day buckets
- writing a summary table back into Postgres, and the schema cache
- the same thing from Python in about 10 lines

Tested with **DuckDB 2.0.1** (CLI and Python package, `postgres_scanner` build 8b9d0bbe8d), **PostgreSQL 18.7**
(`postgres:18-alpine`), uv 0.13.12, Python 3.15.

## Run it

```bash
git clone https://github.com/Elite-Dev-News/duckdb-postgresql-tutorial
cd duckdb-postgresql-tutorial
docker compose up -d --wait      # Postgres 18 on 127.0.0.1:5438
docker compose exec -T db psql -U shop -d shop -v ON_ERROR_STOP=1 < sql/01-schema.sql
docker compose exec -T db psql -U shop -d shop -v ON_ERROR_STOP=1 < sql/02-seed.sql   # about a minute
curl https://install.duckdb.org | sh                                                   # DuckDB CLI
```

Then run the chapters in order, from the repo root (several files call `docker compose exec ... psql` with
`.shell` to play the app's side):

```bash
duckdb -echo < queries/01-connect.sql
duckdb -echo < queries/02-forgot-type.sql
duckdb -echo < queries/03-pushdown.sql
docker compose exec -T db psql -U shop -d shop -e < queries/03-postgres-only.sql
duckdb -echo < queries/03b-pushdown-off.sql
duckdb -echo < queries/04-parquet.sql             # writes orders.parquet + customers.parquet
duckdb -echo < queries/05-big-scan.sql
duckdb -echo < queries/06-vacuum.sql
duckdb -echo < queries/07-analyst-role.sql        # creates the analyst role (sql/03-analyst-role.sql)
duckdb -echo < queries/08-type-traps.sql
duckdb -echo < queries/09-write-back.sql          # needs orders.parquet from chapter 04
duckdb -echo < queries/10-schema-cache.sql
duckdb -echo < queries/10b-named-column.sql
uv run --with duckdb==2.0.1 python/report.py      # uses the analyst role from chapter 07
docker compose down -v
```

To see connections while a scan runs, start the watcher in a second terminal first:
`docker compose exec -T db psql -U shop -d shop -At < queries/05-watch-connections.sql`.
For the "too many clients" error, restart Postgres with fewer connections:
`PG_MAX_CONNECTIONS=20 docker compose up -d --wait`, run `05-big-scan.sql` again, then `05-pool-fix.sql`.

The passwords in `compose.yaml` and the queries (`shop_dev_pw`, `analyst_dev_pw`) are local lab values.
If you change `PG_PORT`, change `PORT 5438` in the queries too (`report.py` reads `PG_PORT`).

## Chapters to code

| Chapter | File |
| --- | --- |
| 0:00 Intro | `queries/03-postgres-only.sql`, `queries/03-pushdown.sql` (median), `queries/05-big-scan.sql` |
| 1:19 Connect safely (ATTACH, secret, READ_ONLY) | `compose.yaml`, `sql/01-schema.sql`, `sql/02-seed.sql`, `queries/01-connect.sql`, `queries/02-forgot-type.sql` |
| 3:36 Who runs your query (pushdown) | `queries/03-pushdown.sql`, `queries/03b-pushdown-off.sql` |
| 5:25 Where DuckDB wins (median, CSV join, Parquet) | `queries/03-pushdown.sql`, `data/ad_spend.csv`, `queries/04-parquet.sql` |
| 7:50 What it costs Postgres (connections, VACUUM, timeouts) | `queries/05-*.sql`, `queries/06-vacuum.sql`, `sql/03-analyst-role.sql`, `queries/07-analyst-role.sql` |
| 11:21 Type traps and write-back | `queries/08-type-traps.sql`, `queries/09-write-back.sql`, `queries/10-schema-cache.sql`, `queries/10b-named-column.sql` |
| 13:45 From Python | `python/report.py` |

## Files

- `compose.yaml`: PostgreSQL 18, port and `max_connections` set from `.env` (see `.env.example`)
- `sql/01-schema.sql`: customers, orders (`numeric(10,2)`, `jsonb`, `timestamptz`, an enum status), fx_rates
- `sql/02-seed.sql`: 200k customers + 5M orders with `generate_series`
- `sql/03-analyst-role.sql`: the read-only analytics login
- `data/ad_spend.csv`: made-up monthly ad spend per country (for the CSV join)
- `queries/`: one file per chapter
- `python/report.py`: median order value per month from Python

## License

MIT. See [LICENSE](LICENSE).
