# Module 06 — Window Functions: Analytical Patterns

> 📋 **Planned** — exercises will be added upon completion of this module.

## Topics

- Running totals and moving averages with explicit frames
- `ROWS BETWEEN` vs `RANGE BETWEEN` difference
- Share percentage: `SUM(x) OVER (PARTITION BY group)` as denominator
- Cohort retention: 4-CTE pattern with `DATE_TRUNC` and relative month calculation
- Sessionization: `LAG` for gap detection + `SUM() OVER` as session counter
- `QUALIFY` applied to analytical queries

## References

- *SQL Cookbook* — Molinaro, Appendix A, Chapters 7 & 12
