# NULL Behavior — Cheatsheet

## The Golden Rule

> NULL is the absence of a value. Any comparison with NULL produces UNKNOWN, not TRUE or FALSE.

## Comparisons

```sql
NULL = NULL       → UNKNOWN  -- use IS NULL instead
NULL != 'x'       → UNKNOWN  -- rows with NULL are excluded from WHERE
NULL IS NULL      → TRUE     -- only safe way to test for NULL
NULL IS NOT NULL  → FALSE
COALESCE(NULL, 0) → 0        -- first non-NULL wins
NULLIF(x, 0)      → NULL if x = 0, else x
```

## Three-Valued Logic

| A | B | A AND B | A OR B |
|---|---|---------|--------|
| TRUE | NULL | **UNKNOWN** | **TRUE** |
| FALSE | NULL | **FALSE** | **UNKNOWN** |
| NULL | NULL | **UNKNOWN** | **UNKNOWN** |

`NOT NULL → UNKNOWN`

## Aggregation Behavior

| Function | Handles NULL |
|----------|-------------|
| `COUNT(*)` | counts all rows |
| `COUNT(col)` | skips NULLs |
| `SUM(col)` | skips NULLs |
| `AVG(col)` | skips NULLs in numerator AND denominator |
| `MIN / MAX` | skips NULLs |

`AVG(col) ≠ SUM(col) / COUNT(*)` when NULLs are present.

## The NOT IN + NULL Trap

```sql
-- DANGEROUS: returns 0 rows if subquery has any NULL
WHERE id NOT IN (SELECT id FROM other_table)

-- SAFE: NOT EXISTS is immune to NULLs
WHERE NOT EXISTS (SELECT 1 FROM other_table WHERE other_table.id = t.id)
```

## NULL in JOINs

```sql
-- INNER JOIN: excludes rows where join key is NULL on either side
-- LEFT JOIN: preserves left rows; right-side columns are NULL when no match
-- Trap: filtering on right-side column in WHERE converts LEFT to INNER
SELECT * FROM a LEFT JOIN b ON a.id = b.id
WHERE b.col = 'x'  -- ← this eliminates the NULL rows from the LEFT JOIN
```

## ORDER BY

```sql
ORDER BY col ASC NULLS FIRST   -- NULLs at top
ORDER BY col ASC NULLS LAST    -- NULLs at bottom (DuckDB default for ASC)
ORDER BY col DESC NULLS LAST   -- NULLs at bottom
```

## Window Functions

`LAG` returns NULL for the first row (no previous row exists):
```sql
LAG(valor, 1, 0) OVER (ORDER BY data)  -- third arg = default when NULL
```

`LAST_VALUE` requires explicit frame to work correctly:
```sql
LAST_VALUE(col) OVER (
  PARTITION BY x ORDER BY y
  ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING  -- required
)
```
