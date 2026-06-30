# Dataset — E-Commerce Schema

All exercises across the 10 modules use this schema. It models a small e-commerce operation and is deliberately designed with edge cases that expose common SQL pitfalls.

## Tables

### `exercicios.pedidos` — Orders

| Column | Type | Notes |
|--------|------|-------|
| `pedido_id` | INTEGER | Primary key |
| `cliente_id` | INTEGER | FK → clientes |
| `produto_id` | INTEGER | FK → produtos |
| `data_pedido` | DATE | |
| `valor` | DOUBLE | **NULL for order #7** — tests aggregation behavior |
| `status` | VARCHAR | `entregue`, `cancelado`, `pendente` |
| `vendedor_id` | INTEGER | **NULL for order #9** — tests JOIN behavior |

### `exercicios.clientes` — Customers

| Column | Type | Notes |
|--------|------|-------|
| `cliente_id` | INTEGER | Primary key |
| `nome` | VARCHAR | |
| `cidade` | VARCHAR | |
| `segmento` | VARCHAR | `Premium` or `Padrão` |
| `data_cadastro` | DATE | **Customer #106 has no orders** — tests LEFT JOIN |

### `exercicios.produtos` — Products

| Column | Type | Notes |
|--------|------|-------|
| `produto_id` | INTEGER | Primary key |
| `nome` | VARCHAR | |
| `categoria` | VARCHAR | |
| `subcategoria` | VARCHAR | |
| `preco` | DOUBLE | **NULL for product #205** — tests division and filtering |

### `exercicios.eventos` — User Events

Used in Module 06 for sessionization exercises.

| Column | Type | Notes |
|--------|------|-------|
| `event_id` | INTEGER | |
| `usuario_id` | INTEGER | |
| `evento` | VARCHAR | `page_view`, `click`, `purchase` |
| `ts` | TIMESTAMP | Session boundary at >30 min gap |

### `exercicios.dim_clientes_scd` — SCD Type 2 Dimension

Used in Module 07 for slowly changing dimension exercises. Customer #101 has two records (segmento changed from `Padrão` to `Premium`).

### `exercicios.categorias` — Product Hierarchy

Used in Module 09 for recursive CTE exercises. Two-level hierarchy (Eletrônicos → Computadores → Notebooks).

## Setup

```bash
duckdb study.duckdb < schema/setup.sql
```

Expected output:
```
┌───────────────────┬────────┐
│ table             │ rows   │
├───────────────────┼────────┤
│ pedidos           │ 10     │
│ clientes          │ 6      │
│ produtos          │ 5      │
│ eventos           │ 7      │
│ dim_clientes_scd  │ 4      │
│ categorias        │ 10     │
└───────────────────┴────────┘
```
