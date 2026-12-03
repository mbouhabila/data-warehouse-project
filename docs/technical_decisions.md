

# Technical Decisions & Transformation Log

This document outlines the key engineering choices, data quality fixes, and business rules implemented across the Silver and Gold layers.

---

## Gold Layer (`gold.*`)

### 1. Standardization of the `gender` Attribute (`gold.dim_customers`)
- **Context:** Discrepancies exist between CRM (`cst_gndr`) and ERP (`gen`) records, including `NULL` values and `'n/a'` string placeholders.
- **Decision:** Defined the CRM system as the **Master Source**, falling back to ERP only when CRM data is missing or explicitly marked `'n/a'`.
- **My Refactoring & Rationale:** While the initial reference implementation relied on a `CASE WHEN` statement, I refactored it into a declarative `COALESCE` + `NULLIF` pattern. This eliminates SQL tri-valued logic pitfalls (where `NULL != 'n/a'` evaluates to `UNKNOWN`) and treats placeholders and true `NULL`s uniformly across both source systems.

- **SQL Comparison:**

  *Initial reference query:*
  ```sql
  CASE
      WHEN ci.cst_gndr != 'n/a' THEN ci.cst_gndr
      ELSE COALESCE(ca.gen, 'n/a')
  END AS gender
  ```

  *My refactored production query:*
  ```sql
  COALESCE(
      NULLIF(ci.cst_gndr, 'n/a'),
      NULLIF(ca.gen, 'n/a'),
      'n/a'
  ) AS gender
  ```
