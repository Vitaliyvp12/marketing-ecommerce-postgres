# Marketing & E-Commerce Analytics PostgreSQL Project

This project contains a local PostgreSQL database setup for marketing and e-commerce analytics using Docker, PostgreSQL, DBeaver, and SQL.

## Dataset tables

The database consists of five tables:

| Table | Description |
|---|---|
| campaigns | Marketing campaign metadata |
| customers | Customer profile and acquisition data |
| products | Product catalog |
| events | User behavior events |
| transactions | Purchase transactions |

## Row counts

| Table | Rows |
|---|---:|
| campaigns | 50 |
| customers | 100,000 |
| products | 2,000 |
| events | 2,000,000 |
| transactions | 103,127 |

## Tech stack

- PostgreSQL 16
- Docker Desktop
- DBeaver
- SQL
- GitHub

## Project structure

```text
postgres_ecommerce/
│
├── sql/
│   ├── 01_create_tables.sql
│   ├── 02_load_data.sql
│   ├── 03_create_indexes.sql
│   └── 04_analysis_queries.sql
│
├── docker-compose.yml
├── README.md
└── .gitignore
```

## How to run

Start Docker Desktop.

Then run PostgreSQL container from the project folder:

```bash
docker compose up -d
```

Connect to PostgreSQL in DBeaver:

```text
Host: localhost
Port: 5432
Database: ecommerce_db
Username: postgres
Password: postgres
```

Run SQL scripts in this order:

```text
sql/01_create_tables.sql
sql/02_load_data.sql
sql/03_create_indexes.sql
sql/04_analysis_queries.sql
```

The first three scripts prepare the database.  
The fourth script contains analytical queries and can be run query by query.

## CSV files

CSV files are not included in this repository because `events.csv` is larger than 100 MB.

Expected CSV files:

```text
campaigns.csv
customers.csv
products.csv
events.csv
transactions.csv
```

Inside the Docker container, the dataset folder is mounted as:

```text
/data
```

Example import command:

```sql
COPY events
FROM '/data/events.csv'
DELIMITER ','
CSV HEADER;
```

## Analysis queries

The project includes analytical SQL queries for:

- Revenue by month
- Transactions by product category
- Top products by revenue
- Campaign performance
- Conversion funnel by event_type
- Customer segmentation by country and loyalty_tier
- Refund rate
- Average order value
- Revenue by acquisition channel
- Experiment group comparison

## Example analytical query

```sql
SELECT
    t.transaction_id,
    t.timestamp,
    c.country,
    c.loyalty_tier,
    p.category,
    p.brand,
    t.quantity,
    t.gross_revenue
FROM transactions t
LEFT JOIN customers c 
    ON t.customer_id = c.customer_id
LEFT JOIN products p 
    ON p.product_id = t.product_id::INT
LIMIT 100;
```

## Notes

The `product_id` columns in `events` and `transactions` are stored as `NUMERIC(10,1)` because the source CSV files contain values like `1004.0`.

When joining with the `products` table, use casting:

```sql
p.product_id = t.product_id::INT
```

## Useful Docker commands

Start the PostgreSQL container:

```bash
docker compose up -d
```

Stop the PostgreSQL container:

```bash
docker compose down
```

Check running containers:

```bash
docker ps
```

Check whether CSV files are visible inside the container:

```bash
docker exec -it ecommerce_postgres ls /data
```

## Status

The local PostgreSQL database was successfully created and populated with CSV data.

The data was checked by row counts after import.

The repository also includes analytical SQL queries for further marketing and e-commerce analysis.
