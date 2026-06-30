# Local Setup

## Requirements

- Linux or WSL (Ubuntu 22.04+)
- DuckDB CLI 1.3+
- No cloud account or server required

## Install DuckDB

```bash
wget https://github.com/duckdb/duckdb/releases/download/v1.3.0/duckdb_cli-linux-amd64.zip
unzip duckdb_cli-linux-amd64.zip
chmod +x duckdb
sudo mv duckdb /usr/local/bin/duckdb

# Verify
duckdb --version
# v1.3.0
```

## Initialize the Study Database

```bash
git clone https://github.com/YOUR_USERNAME/sql-portfolio.git
cd sql-portfolio

duckdb study.duckdb < schema/setup.sql
# Output: row counts for all tables confirming successful setup
```

## Run Exercises

```bash
# Interactive session (recommended for writing and testing queries)
duckdb study.duckdb

# Run a full module
duckdb study.duckdb < 01-null-and-filtering/exercises.sql

# Run a specific section (pipe through head)
duckdb study.duckdb < 01-null-and-filtering/exercises.sql 2>&1 | head -50
```

## DuckDB Quick Reference

```sql
-- Inside duckdb prompt:
SHOW TABLES;                          -- list all tables
DESCRIBE exercicios.pedidos;          -- table structure
.help                                 -- show all dot commands
.exit                                 -- quit
.read path/to/file.sql                -- execute a file
```

## BigQuery Syntax Differences

If you are used to BigQuery, these are the key differences in DuckDB:

| BigQuery | DuckDB |
|----------|--------|
| `FORMAT_DATE('%Y-%m', d)` | `strftime(d, '%Y-%m')` |
| `DATE_DIFF(d1, d2, DAY)` | `d1 - d2` (returns integer) |
| `DATE_ADD(d, INTERVAL 1 DAY)` | `d + INTERVAL '1 day'` |
| `SAFE_DIVIDE(a, b)` | `CASE WHEN b = 0 OR b IS NULL THEN NULL ELSE a/b END` |
| `CAST(x AS STRING)` | `CAST(x AS VARCHAR)` or `x::VARCHAR` |
| `PERCENTILE_CONT(col, 0.5) OVER ()` | `PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY col)` |
| `QUALIFY` | supported ✓ |
| `WITH RECURSIVE` | supported ✓ |
