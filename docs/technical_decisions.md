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

---

### 2. Source Selection for the `category` Attribute (`gold.dim_products`)
- **Context:** Both the CRM product table (`silver.crm_prd_info`) and the ERP category master (`silver.erp_px_cat_g1v2`) contain product classification attributes. However, `silver.crm_prd_info` tracks commercial product lines (`prd_line`)—which includes a generic `'Other Sales'` bucket—rather than a true product taxonomy.
- **Decision:** Designated the ERP system (`silver.erp_px_cat_g1v2`) as the authoritative source for `category`, `subcategory`, and `maintenance`, while retaining `prd_line` from the CRM (`silver.crm_prd_info`) as a separate `product_line` attribute.
- **Rationale:** Separating commercial sales lines (CRM) from the official product catalog hierarchy (ERP) preserves dimensional integrity in `gold.dim_products` and prevents conflating sales-channel groupings (`'Other Sales'`) with core product categories during downstream BI slicing.

---

### 3. Handling Orphaned Product Categories (`gold.dim_products`)
- **Context:** Post-load data quality checks on `gold.dim_products` revealed **7 pedal products** with `NULL` values in `category` and `subcategory`. Root-cause analysis showed that while these products exist in the CRM (`silver.crm_prd_info`) with a valid `prd_line`, their category keys are missing from the ERP category master (`silver.erp_px_cat_g1v2`).
- **Decision:** Identified the missing ERP master records (`Components` / `Pedals`) and prevented `NULL` dimension members from propagating into BI reports by applying explicit fallback handling (`COALESCE(..., 'n/a')` or mapped `'Components'`), while flagging the 7 SKUs for upstream ERP Master Data remediation.
- **Rationale:** Unhandled `NULL` attributes in dimension tables generate `(Blank)` buckets in downstream BI visuals and skew category-level aggregations. Documenting and isolating the gap bridges technical ETL execution with real-world Master Data Management (MDM) governance.
