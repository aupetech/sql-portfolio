# Module 01 — NULL Behavior & Filtering

## Why This Matters

NULL is the most common source of silent bugs in analytical SQL. Unlike most programming languages where null is simply an absent value, SQL uses **three-valued logic** (TRUE / FALSE / UNKNOWN), which produces counterintuitive results in WHERE clauses, aggregations, and JOIN conditions.

Understanding NULL at a deep level is a prerequisite for every other topic in this curriculum.

---

## Concepts Covered

### Execution Order

SQL clauses are logically executed in this order — which explains why aliases defined in SELECT are not available in WHERE:

```
FROM → JOIN → WHERE → GROUP BY → HAVING → SELECT → DISTINCT → ORDER BY → LIMIT
```

### Three-Valued Logic

Any comparison with NULL produces UNKNOWN, not TRUE or FALSE:

| Expression | Result |
|------------|--------|
| `NULL = NULL` | UNKNOWN |
| `NULL != 'x'` | UNKNOWN |
| `NULL IS NULL` | **TRUE** |
| `TRUE AND NULL` | UNKNOWN |
| `FALSE AND NULL` | **FALSE** ← short-circuit |
| `TRUE OR NULL` | **TRUE** ← short-circuit |

**Consequence:** rows where a condition evaluates to UNKNOWN are excluded from WHERE, same as FALSE.

### The NOT IN + NULL Trap

This is one of the most dangerous SQL pitfalls:

```sql
-- If the subquery returns any NULL, this returns zero rows — silently.
SELECT * FROM clientes
WHERE cliente_id NOT IN (SELECT cliente_id FROM pedidos);
```

Why: `NOT IN` expands to `id != v1 AND id != v2 AND ... AND id != NULL`. The last condition is always UNKNOWN, making the whole expression UNKNOWN for every row.

**Fix:** use `NOT EXISTS` instead.

### Aggregation and NULL

| Function | NULL behavior |
|----------|---------------|
| `COUNT(*)` | counts all rows including NULLs |
| `COUNT(col)` | counts only non-NULL values |
| `SUM(col)` | ignores NULLs |
| `AVG(col)` | ignores NULLs in both numerator and denominator |

`AVG(valor) ≠ SUM(valor) / COUNT(*)` when there are NULLs. Which one is correct depends on the business question.

---

## Exercises

→ [exercises.sql](exercises.sql)

| Exercise | Concept |
|----------|---------|
| 1.1 | NULL filtering: `!=` vs `IS NULL` |
| 1.2 | `COUNT(*)` vs `COUNT(col)` vs `SUM` |
| 1.3 | `NOT IN` + NULL trap and `NOT EXISTS` fix |
| 1.4 | `COALESCE` and `NULLIF` |
| 1.5 | `AVG` vs manual average with NULLs |
| 1.6 | NULLs introduced by LEFT JOIN + `COALESCE` |
| 1.7 | Safe division with `NULLIF` |
| 1.8 | Open-ended integrative challenge |

---

## Key Takeaways

1. Never use `= NULL` — always use `IS NULL` or `IS NOT NULL`
2. `NOT IN` with a subquery is dangerous if the subquery can return NULLs — use `NOT EXISTS`
3. `AVG` ignores NULLs; `SUM/COUNT(*)` does not — choose based on business meaning
4. `COALESCE(x, default)` returns the first non-NULL value
5. `NULLIF(x, y)` returns NULL if `x = y`, useful to avoid division by zero

---

## References

- *Learning SQL* — Beaulieu, Chapters 3 & 4
- *SQL Antipatterns* — Karwin, Chapter 14 (Fear of the Unknown)
