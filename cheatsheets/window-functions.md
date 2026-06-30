# Window Functions — Cheatsheet

## Anatomy

```sql
function_name() OVER (
  PARTITION BY col1, col2   -- reset the window per group (optional)
  ORDER BY col3 DESC        -- ordering within each partition (optional)
  ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW  -- frame (optional)
)
```

Window functions run AFTER WHERE and GROUP BY but BEFORE ORDER BY. Use `QUALIFY` to filter on them (DuckDB/BigQuery), or wrap in a CTE.

## Ranking Functions

| Function | Ties | Gaps |
|----------|------|------|
| `ROW_NUMBER()` | unique number always | — |
| `RANK()` | same rank for ties | gaps after ties (1,1,3) |
| `DENSE_RANK()` | same rank for ties | no gaps (1,1,2) |
| `NTILE(n)` | distributes rows into n buckets | — |

```sql
SELECT
  nome,
  valor,
  ROW_NUMBER()  OVER (ORDER BY valor DESC) AS rn,
  RANK()        OVER (ORDER BY valor DESC) AS rank,
  DENSE_RANK()  OVER (ORDER BY valor DESC) AS dense_rank,
  NTILE(4)      OVER (ORDER BY valor DESC) AS quartile
FROM exercicios.pedidos;
```

## LAG and LEAD

```sql
LAG(col, offset, default)  OVER (...)   -- look back
LEAD(col, offset, default) OVER (...)   -- look forward

-- Period-over-period change:
SELECT
  mes,
  receita,
  LAG(receita, 1, 0) OVER (ORDER BY mes) AS receita_anterior,
  receita - LAG(receita, 1, 0) OVER (ORDER BY mes) AS variacao
FROM receita_mensal;
```

## FIRST_VALUE and LAST_VALUE

```sql
FIRST_VALUE(col) OVER (PARTITION BY x ORDER BY y)
-- Safe: default frame is RANGE UNBOUNDED PRECEDING — reaches back to partition start

LAST_VALUE(col) OVER (PARTITION BY x ORDER BY y)
-- DANGEROUS: default frame stops at current row, not partition end
-- Fix: always specify the frame explicitly
LAST_VALUE(col) OVER (
  PARTITION BY x ORDER BY y
  ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
)
```

## Aggregate as Window Function

```sql
-- Running total
SUM(valor) OVER (ORDER BY data_pedido)

-- Partition total (denominator for share %)
SUM(valor) OVER (PARTITION BY categoria)

-- Moving average (last 3 rows)
AVG(valor) OVER (ORDER BY data ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)
```

## ROWS vs RANGE Frame

| Frame | Behavior |
|-------|----------|
| `ROWS BETWEEN ... AND CURRENT ROW` | physical rows — exact count |
| `RANGE BETWEEN ... AND CURRENT ROW` | logical range — includes all ties at boundary |

For running totals, `ROWS` is almost always what you want.

## QUALIFY — Filter on Window Function Result

```sql
-- Top 1 per group (DuckDB and BigQuery)
SELECT cliente_id, produto_id, valor,
  ROW_NUMBER() OVER (PARTITION BY cliente_id ORDER BY valor DESC) AS rn
FROM exercicios.pedidos
QUALIFY rn = 1;

-- Without QUALIFY: wrap in CTE or subquery
WITH ranked AS (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY cliente_id ORDER BY valor DESC) AS rn
  FROM exercicios.pedidos
)
SELECT * FROM ranked WHERE rn = 1;
```
