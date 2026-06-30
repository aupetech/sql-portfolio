-- Module 01 — NULL Behavior & Filtering
-- Engine: DuckDB 1.3+
-- Run: duckdb study.duckdb < 01-null-and-filtering/exercises.sql

-- ── Exercise 1.1 — NULL filtering: != vs IS NULL ──────────────────────────────
--
-- Problem: Count orders that are NOT cancelled.
-- The dataset has one order with NULL status — does it count as "not cancelled"?

-- Common mistake: excludes the NULL row because NULL != 'cancelado' → UNKNOWN
SELECT COUNT(*) AS not_cancelled_wrong
FROM exercicios.pedidos
WHERE status != 'cancelado';
-- Returns: 9 (misses the NULL row)

-- Correct: explicitly handle each case
SELECT COUNT(*) AS delivered
FROM exercicios.pedidos
WHERE status = 'entregue';
-- Returns: 8

-- Verify: which order has NULL status?
SELECT pedido_id, status
FROM exercicios.pedidos
WHERE status IS NULL;


-- ── Exercise 1.2 — COUNT(*) vs COUNT(col) vs SUM ─────────────────────────────
--
-- Problem: Order #7 has NULL valor. Observe how each function handles it.

SELECT
  COUNT(*)        AS total_rows,       -- counts ALL rows including NULLs: 10
  COUNT(valor)    AS rows_with_value,  -- counts only non-NULLs: 9
  SUM(valor)      AS total_revenue,    -- ignores NULLs in sum
  AVG(valor)      AS avg_ignores_null, -- ignores NULL in both numerator and denominator
  SUM(valor) / COUNT(*) AS avg_includes_null_denominator -- different result
FROM exercicios.pedidos;
-- Key insight: AVG(valor) != SUM(valor)/COUNT(*) when NULLs exist


-- ── Exercise 1.3 — The NOT IN + NULL trap ────────────────────────────────────
--
-- Problem: find customers who have never placed an order.

-- Approach 1: NOT IN — works only if subquery has no NULLs
SELECT cliente_id, nome
FROM exercicios.clientes
WHERE cliente_id NOT IN (
  SELECT cliente_id FROM exercicios.pedidos
);
-- Returns: only customer #106 (correct, because no NULLs in pedidos.cliente_id)

-- Simulating the trap: inject a NULL into the subquery
SELECT cliente_id, nome
FROM exercicios.clientes
WHERE cliente_id NOT IN (
  SELECT cliente_id FROM exercicios.pedidos
  UNION ALL SELECT NULL
);
-- Returns: 0 rows — every comparison with NULL is UNKNOWN → AND chain fails

-- Approach 2: NOT EXISTS — immune to NULLs, always correct
SELECT c.cliente_id, c.nome
FROM exercicios.clientes c
WHERE NOT EXISTS (
  SELECT 1
  FROM exercicios.pedidos p
  WHERE p.cliente_id = c.cliente_id
);
-- Returns: customer #106 regardless of NULLs in subquery


-- ── Exercise 1.4 — COALESCE and NULLIF ───────────────────────────────────────
--
-- COALESCE(a, b, c): returns the first non-NULL argument
-- NULLIF(a, b): returns NULL if a = b, otherwise returns a

SELECT
  pedido_id,
  valor                           AS original_value,
  COALESCE(valor, 0)              AS value_or_zero,    -- replaces NULL with 0
  NULLIF(valor, 250.00)           AS not_250           -- turns 250.00 into NULL
FROM exercicios.pedidos
ORDER BY pedido_id;


-- ── Exercise 1.5 — AVG vs manual average ─────────────────────────────────────
--
-- Business question: what is the average order value?
-- Two interpretations — both are valid depending on context.

SELECT
  AVG(valor)              AS avg_of_orders_with_value,  -- ignores order #7
  SUM(valor) / COUNT(*)   AS avg_treating_null_as_zero  -- includes order #7 in denominator
FROM exercicios.pedidos
WHERE status = 'entregue';
-- When order #7 is filtered out by WHERE, both give the same result.
-- Run without WHERE to see the difference.


-- ── Exercise 1.6 — NULLs introduced by LEFT JOIN ─────────────────────────────
--
-- Problem: list all customers with their total spend.
-- Customer #106 has no orders — they should appear with 0, not NULL.

SELECT
  c.cliente_id,
  c.nome,
  COALESCE(SUM(p.valor), 0) AS total_spent,  -- COALESCE needed: SUM returns NULL for no rows
  COUNT(p.pedido_id)        AS order_count   -- COUNT(col) naturally returns 0 for no rows
FROM exercicios.clientes c
LEFT JOIN exercicios.pedidos p ON c.cliente_id = p.cliente_id
GROUP BY c.cliente_id, c.nome
ORDER BY total_spent DESC;

-- Expected: Felipe Neto (106) → total_spent = 0.0, order_count = 0


-- ── Exercise 1.7 — Safe division with NULLIF ─────────────────────────────────
--
-- Problem: calculate each order's value as a percentage of the product price.
-- Product #205 has NULL price — division would return NULL, not error.
-- If price were 0, division would throw an error without protection.

SELECT
  pe.pedido_id,
  pe.valor                                                AS order_value,
  pr.preco                                                AS product_price,
  ROUND(pe.valor / NULLIF(pr.preco, 0) * 100, 2)        AS pct_of_price
FROM exercicios.pedidos pe
LEFT JOIN exercicios.produtos pr ON pe.produto_id = pr.produto_id
ORDER BY pe.pedido_id;

-- NULLIF(preco, 0): if price = 0, return NULL → division becomes NULL instead of error
-- When preco IS NULL (product #205): NULL / anything = NULL anyway


-- ── Exercise 1.8 — Open-ended integrative challenge ──────────────────────────
--
-- Write a query without looking at previous examples that:
--   1. Lists all products
--   2. Shows the number of delivered orders per product (0 if none)
--   3. Shows total revenue per product (NULL if no delivered orders)
--   4. Shows 'No price set' if product has no price, otherwise the formatted price
--   5. Orders by revenue DESC, products with no revenue last
--
-- Criteria: can you write this from scratch without referencing exercises above?

-- Your solution:


-- Reference solution (attempt first):
SELECT
  pr.produto_id,
  pr.nome,
  COUNT(pe.pedido_id)                                             AS delivered_orders,
  SUM(pe.valor)                                                   AS total_revenue,
  COALESCE(CAST(pr.preco AS VARCHAR), 'No price set')             AS price_display
FROM exercicios.produtos pr
LEFT JOIN exercicios.pedidos pe
  ON pr.produto_id = pe.produto_id AND pe.status = 'entregue'
GROUP BY pr.produto_id, pr.nome, pr.preco
ORDER BY total_revenue DESC NULLS LAST;
