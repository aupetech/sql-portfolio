-- Study schema for SQL Mastery — 10-Week Program
-- Engine: DuckDB 1.3+
-- Run: duckdb study.duckdb < schema/setup.sql

CREATE SCHEMA IF NOT EXISTS exercicios;

-- ── Orders ────────────────────────────────────────────────────────────────────
-- Edge cases: order #7 has NULL valor; order #9 has NULL vendedor_id
CREATE OR REPLACE TABLE exercicios.pedidos (
  pedido_id   INTEGER,
  cliente_id  INTEGER,
  produto_id  INTEGER,
  data_pedido DATE,
  valor       DOUBLE,
  status      VARCHAR,
  vendedor_id INTEGER
);

INSERT INTO exercicios.pedidos VALUES
  (1,  101, 201, DATE '2024-01-05', 250.00, 'entregue',  1),
  (2,  101, 202, DATE '2024-01-20',  89.90, 'entregue',  1),
  (3,  102, 201, DATE '2024-02-03', 250.00, 'cancelado', 2),
  (4,  103, 203, DATE '2024-02-10', 430.00, 'entregue',  1),
  (5,  101, 204, DATE '2024-03-01', 175.00, 'entregue',  2),
  (6,  104, 201, DATE '2024-03-15', 250.00, 'entregue',  3),
  (7,  102, 205, DATE '2024-03-22',   NULL, 'pendente',  2),
  (8,  105, 202, DATE '2024-04-01',  89.90, 'entregue',  1),
  (9,  103, 203, DATE '2024-04-10', 430.00, 'entregue',  NULL),
  (10, 101, 201, DATE '2024-04-20', 250.00, 'entregue',  1);

-- ── Customers ─────────────────────────────────────────────────────────────────
-- Edge case: customer #106 never placed an order
CREATE OR REPLACE TABLE exercicios.clientes (
  cliente_id    INTEGER,
  nome          VARCHAR,
  cidade        VARCHAR,
  segmento      VARCHAR,
  data_cadastro DATE
);

INSERT INTO exercicios.clientes VALUES
  (101, 'Ana Silva',    'São Paulo',      'Premium', DATE '2022-06-10'),
  (102, 'Bruno Costa',  'Rio de Janeiro', 'Padrão',  DATE '2023-01-15'),
  (103, 'Carla Mendes', 'Belo Horizonte', 'Premium', DATE '2021-11-20'),
  (104, 'Diego Rocha',  'São Paulo',      'Padrão',  DATE '2023-07-05'),
  (105, 'Eva Lima',     'Curitiba',       'Premium', DATE '2022-03-18'),
  (106, 'Felipe Neto',  'Brasília',       'Padrão',  DATE '2024-01-01');

-- ── Products ──────────────────────────────────────────────────────────────────
-- Edge case: product #205 has NULL preco
CREATE OR REPLACE TABLE exercicios.produtos (
  produto_id   INTEGER,
  nome         VARCHAR,
  categoria    VARCHAR,
  subcategoria VARCHAR,
  preco        DOUBLE
);

INSERT INTO exercicios.produtos VALUES
  (201, 'Notebook Pro',       'Eletrônicos', 'Computadores', 2500.00),
  (202, 'Mouse Sem Fio',      'Eletrônicos', 'Periféricos',    89.90),
  (203, 'Cadeira Ergonômica', 'Móveis',      'Cadeiras',      890.00),
  (204, 'Monitor 27"',        'Eletrônicos', 'Monitores',    1750.00),
  (205, 'Headset',            'Eletrônicos', 'Periféricos',    NULL);

-- ── User Events ───────────────────────────────────────────────────────────────
-- Used in Module 06 for sessionization (>30 min gap = new session)
CREATE OR REPLACE TABLE exercicios.eventos (
  event_id   INTEGER,
  usuario_id INTEGER,
  evento     VARCHAR,
  ts         TIMESTAMP
);

INSERT INTO exercicios.eventos VALUES
  (1, 1001, 'page_view', TIMESTAMP '2024-01-10 09:00:00'),
  (2, 1001, 'click',     TIMESTAMP '2024-01-10 09:05:00'),
  (3, 1001, 'purchase',  TIMESTAMP '2024-01-10 09:12:00'),
  (4, 1001, 'page_view', TIMESTAMP '2024-01-10 11:00:00'),
  (5, 1002, 'page_view', TIMESTAMP '2024-01-10 10:00:00'),
  (6, 1002, 'page_view', TIMESTAMP '2024-01-10 10:08:00'),
  (7, 1001, 'page_view', TIMESTAMP '2024-01-11 08:00:00');

-- ── SCD Type 2 Dimension (Module 07) ─────────────────────────────────────────
-- Customer #101 changed segmento from 'Padrão' to 'Premium' on 2023-03-01
CREATE OR REPLACE TABLE exercicios.dim_clientes_scd (
  sk_cliente  INTEGER,
  cliente_id  INTEGER,
  nome        VARCHAR,
  cidade      VARCHAR,
  segmento    VARCHAR,
  data_inicio DATE,
  data_fim    DATE,
  is_current  BOOLEAN
);

INSERT INTO exercicios.dim_clientes_scd VALUES
  (1, 101, 'Ana Silva',    'São Paulo',      'Padrão',  DATE '2022-06-10', DATE '2023-02-28', false),
  (2, 101, 'Ana Silva',    'São Paulo',      'Premium', DATE '2023-03-01', NULL,              true),
  (3, 102, 'Bruno Costa',  'Rio de Janeiro', 'Padrão',  DATE '2023-01-15', NULL,              true),
  (4, 103, 'Carla Mendes', 'Belo Horizonte', 'Premium', DATE '2021-11-20', NULL,              true);

-- ── Product Hierarchy (Module 09) ─────────────────────────────────────────────
CREATE OR REPLACE TABLE exercicios.categorias (
  id        INTEGER,
  nome      VARCHAR,
  parent_id INTEGER
);

INSERT INTO exercicios.categorias VALUES
  (1,  'Eletrônicos',  NULL),
  (2,  'Computadores', 1),
  (3,  'Periféricos',  1),
  (4,  'Móveis',       NULL),
  (5,  'Cadeiras',     4),
  (6,  'Mesas',        4),
  (7,  'Notebooks',    2),
  (8,  'Desktops',     2),
  (9,  'Mouses',       3),
  (10, 'Teclados',     3);

-- ── Verification ──────────────────────────────────────────────────────────────
SELECT 'pedidos'          AS "table", COUNT(*) AS rows FROM exercicios.pedidos
UNION ALL SELECT 'clientes',          COUNT(*) FROM exercicios.clientes
UNION ALL SELECT 'produtos',          COUNT(*) FROM exercicios.produtos
UNION ALL SELECT 'eventos',           COUNT(*) FROM exercicios.eventos
UNION ALL SELECT 'dim_clientes_scd',  COUNT(*) FROM exercicios.dim_clientes_scd
UNION ALL SELECT 'categorias',        COUNT(*) FROM exercicios.categorias;
