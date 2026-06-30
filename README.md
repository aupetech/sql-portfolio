# SQL Mastery — 10-Week Study Program

A structured, hands-on SQL study program covering analytical SQL from fundamentals to advanced patterns — built around real data engineering use cases.

**Engine:** DuckDB 1.3 &nbsp;|&nbsp; **Modules:** 10 &nbsp;|&nbsp; **Weekly commitment:** 4h

---

## About

This repository documents a self-directed 10-week SQL program designed to reach senior-level proficiency in analytical SQL. Each module combines conceptual notes, runnable exercises, and key takeaways grounded in production data engineering scenarios.

The curriculum is deliberately practical: exercises use a consistent e-commerce dataset with intentional edge cases (NULLs, missing foreign keys, duplicates) that mirror real-world data quality issues. Every query runs locally on DuckDB — no cloud account required.

---

## Contents

| # | Module | Topics | Status |
|---|--------|--------|--------|
| 01 | [NULL Behavior & Filtering](01-null-and-filtering/) | Three-valued logic, NOT IN trap, COALESCE, NULLIF | ✅ |
| 02 | [JOIN Types & Anti-Patterns](02-joins/) | INNER/LEFT/FULL, fanout detection, anti-join, ON vs WHERE | 📋 |
| 03 | [Aggregation & Subqueries](03-aggregation-subqueries/) | GROUP BY, HAVING, correlated subqueries, top-1-per-group | 📋 |
| 04 | [CTEs & Conditional Logic](04-ctes-conditional-logic/) | Layered CTEs, CASE pivot, UNION/EXCEPT, recursive CTEs | 📋 |
| 05 | [Window Functions — Ranking](05-window-functions-ranking/) | ROW_NUMBER, RANK, DENSE_RANK, NTILE, LAG/LEAD, QUALIFY | 📋 |
| 06 | [Window Functions — Analytics](06-window-functions-analytics/) | Frames, running totals, cohort retention, sessionization | 📋 |
| 07 | [Dimensional Modeling](07-dimensional-modeling/) | Grain, fact types, SCD Type 2, temporal JOINs | 📋 |
| 08 | [Query Performance](08-performance/) | Column storage, partition pruning, obfuscated conditions, Hash Join | 📋 |
| 09 | [Advanced SQL](09-advanced-sql/) | Recursive hierarchies, gap/island analysis, statistical functions | 📋 |
| 10 | [Final Assessment](10-final-assessment/) | Timed mock interview problems covering all modules | 📋 |

`✅ Complete` &nbsp; `🔄 In Progress` &nbsp; `📋 Planned`

---

## Dataset

All exercises use the same schema — an e-commerce dataset with intentional edge cases:

| Table | Rows | Key edge cases |
|-------|------|----------------|
| `pedidos` (orders) | 10 | 1 NULL value, 1 NULL vendor, 1 pending order |
| `clientes` (customers) | 6 | 1 customer with no orders |
| `produtos` (products) | 5 | 1 product with NULL price |
| `eventos` (events) | 7 | Session boundary gaps for sessionization |

→ See [schema/](schema/) for full table definitions and setup instructions.

---

## How to Run

**Requirements:** WSL (Ubuntu) or any Linux environment with DuckDB installed.

```bash
# 1. Install DuckDB (one-time)
wget https://github.com/duckdb/duckdb/releases/download/v1.3.0/duckdb_cli-linux-amd64.zip
unzip duckdb_cli-linux-amd64.zip && chmod +x duckdb && mv duckdb /usr/local/bin/

# 2. Initialize the study database (one-time)
duckdb study.duckdb < schema/setup.sql

# 3. Open an interactive session
duckdb study.duckdb

# 4. Run a specific module
duckdb study.duckdb < 01-null-and-filtering/exercises.sql
```

---

## Skills Demonstrated

- **SQL fundamentals:** NULL semantics, filtering, set operations
- **Analytical patterns:** window functions, cohort analysis, sessionization, running totals
- **Data modeling:** dimensional modeling (Kimball), SCD Type 2, grain definition
- **Performance:** column-oriented storage, partition pruning, execution plan interpretation
- **Advanced SQL:** recursive CTEs, gap/island detection, statistical functions (percentiles, IQR, outlier detection)

---

## About

Senior Data Engineer with focus on credit risk analytics. This repository tracks a structured upskilling program in analytical SQL, with a second phase planned covering domain-specific credit risk patterns, dbt, and data quality engineering.
