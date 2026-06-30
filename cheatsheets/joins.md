# JOINs — Cheatsheet

## Join Types

```sql
-- INNER JOIN: only matching rows from both tables
SELECT * FROM a INNER JOIN b ON a.id = b.id

-- LEFT JOIN: all rows from a; NULLs on b side when no match
SELECT * FROM a LEFT JOIN b ON a.id = b.id

-- RIGHT JOIN: all rows from b (uncommon — just swap table order and use LEFT)
SELECT * FROM a RIGHT JOIN b ON a.id = b.id

-- FULL OUTER JOIN: all rows from both; NULLs where no match
SELECT * FROM a FULL OUTER JOIN b ON a.id = b.id

-- CROSS JOIN: cartesian product (every row × every row)
SELECT * FROM a CROSS JOIN b  -- use deliberately, never by accident
```

## ON vs WHERE — Critical Difference for LEFT JOIN

```sql
-- Filter in ON: applied BEFORE the join — preserves all left rows
SELECT * FROM clientes c
LEFT JOIN pedidos p ON c.id = p.cliente_id AND p.status = 'entregue'
-- Result: all customers; only delivered orders on right side

-- Filter in WHERE: applied AFTER the join — eliminates NULLs → behaves like INNER JOIN
SELECT * FROM clientes c
LEFT JOIN pedidos p ON c.id = p.cliente_id
WHERE p.status = 'entregue'
-- Result: only customers who have delivered orders
```

## Fanout — The Silent Multiplier

Fanout occurs when a JOIN multiplies rows due to a many-to-many relationship.

```sql
-- If one customer has 3 orders and you JOIN to a table with 2 entries per order:
-- 1 customer × 3 orders × 2 entries = 6 rows → SUM() will be inflated

-- Detect fanout: check if COUNT changes after JOIN
SELECT COUNT(*) FROM a;             -- baseline
SELECT COUNT(*) FROM a JOIN b ...;  -- if higher, you have fanout
```

Fix: aggregate before joining, or use `DISTINCT` with caution.

## Anti-Join — "Records NOT in another table"

```sql
-- Method 1: LEFT JOIN + IS NULL (most readable)
SELECT a.*
FROM a
LEFT JOIN b ON a.id = b.a_id
WHERE b.a_id IS NULL

-- Method 2: NOT EXISTS (most explicit, immune to NULLs)
SELECT a.*
FROM a
WHERE NOT EXISTS (SELECT 1 FROM b WHERE b.a_id = a.id)

-- Method 3: NOT IN (avoid — breaks silently if subquery returns NULLs)
SELECT a.* FROM a WHERE a.id NOT IN (SELECT a_id FROM b)
```

## Self-Join

```sql
-- Find pairs of customers in the same city
SELECT a.nome, b.nome, a.cidade
FROM clientes a
JOIN clientes b ON a.cidade = b.cidade AND a.cliente_id < b.cliente_id
-- a.id < b.id avoids duplicate pairs and self-match
```

## USING — Shorthand for same-name columns

```sql
-- Equivalent to ON a.cliente_id = b.cliente_id
SELECT * FROM pedidos JOIN clientes USING (cliente_id)
```
