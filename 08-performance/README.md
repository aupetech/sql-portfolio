# Module 08 — Query Performance

> 📋 **Planned** — exercises will be added upon completion of this module.

## Topics

- Column-oriented storage: why `SELECT *` is expensive in analytical engines
- Partition pruning: why functions on partitioned columns defeat the optimizer
- Obfuscated conditions: `EXTRACT(YEAR FROM date) = 2024` vs `date BETWEEN ...`
- Hash Join: how analytical engines join large tables
- CTEs vs TEMP TABLE: when a CTE is re-evaluated vs materialized
- Reading execution plans

## References

- *Designing Data-Intensive Applications* — Kleppmann, Chapter 3
- *SQL Performance Explained* — Winand, Chapters 1, 2 & 4
