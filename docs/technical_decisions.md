
# Technical Decisions & Transformation Log

This document outlines the key engineering choices, data quality fixes, and business rules implemented across the Silver and Gold layers.

---

## Gold Layer (`gold.*`)

### 1. Fact-Driven Join Strategy (`gold.fact_sales`)

- **Context:** Building the Gold sales view requires enriching transactional records from `silver.crm_sales_details` with surrogate keys and attributes from the customer (`gold.dim_customers`) and product (`gold.dim_products`) dimensions.
- **Decision:** Anchored the query on the fact table (`silver.crm_sales_details`) as the driving table and used **`LEFT JOIN`** (rather than `INNER JOIN`) to link all dimension tables.
- **Rationale:**
  - **Revenue Completeness:** Preserves 100% of sales transactions and guarantees that financial totals are never silently dropped if a foreign key fails to match a dimension record.
  - **Auditability & Resilience:** If a dimension lookup returns `NULL` due to an upstream master data gap, the transaction remains visible in the Gold layer for auditing and fallback handling (`COALESCE`), rather than disappearing from executive reports.

---

### 2. Standardization of the `gender` Attribute (`gold.dim_customers`)

- **Context:** Discrepancies exist between CRM (`cst_gndr`) and ERP (`gen`) records, including `NULL` values and `'n/a'` string placeholders.
- **Decision:** Defined the CRM system as the **Master Source**, falling back to ERP only when CRM data is missing or explicitly marked `'n/a'`.
- **My Refactoring & Rationale:** While the initial reference implementation relied on a `CASE WHEN` statement, I refactored it into a declarative `COALESCE` + `NULLIF` pattern. This eliminates SQL tri-valued logic pitfalls (where `NULL != 'n/a'` evaluates to `UNKNOWN`) and treats placeholders and true `NULL`s uniformly across both source systems.

- **SQL Comparison:**

  **Initial reference query**
  ```sql
  CASE
      WHEN ci.cst_gndr != 'n/a' THEN ci.cst_gndr
      ELSE COALESCE(ca.gen, 'n/a')
  END AS gender
  ```

  **My refactored production query**
  ```sql
  COALESCE(
      NULLIF(ci.cst_gndr, 'n/a'),
      NULLIF(ca.gen, 'n/a'),
      'n/a'
  ) AS gender
  ```

### 3. Source Selection for the `category` Attribute (`gold.dim_products`)
- **Context:** Both the CRM product table (`silver.crm_prd_info`) and the ERP category master (`silver.erp_px_cat_g1v2`) contain product classification attributes. However, `silver.crm_prd_info` tracks commercial product lines (`prd_line`)—which includes a generic `'Other Sales'` bucket—rather than a true product taxonomy.
- **Decision:** Designated the ERP system (`silver.erp_px_cat_g1v2`) as the authoritative source for `category`, `subcategory`, and `maintenance`, while retaining `prd_line` from the CRM (`silver.crm_prd_info`) as a separate `product_line` attribute.
- **Rationale:** Separating commercial sales lines (CRM) from the official product catalog hierarchy (ERP) preserves dimensional integrity in `gold.dim_products` and prevents conflating sales-channel groupings (`'Other Sales'`) with core product categories during downstream BI slicing.

---

### 4. Handling Orphaned Product Categories (`gold.dim_products`)
- **Context:** Post-load data quality checks on `gold.dim_products` revealed **7 pedal products** (`product_key` `552` to `558`) with `NULL` values in `category` and `subcategory`. Root-cause analysis showed that while these products exist in the CRM (`silver.crm_prd_info`) with a valid `prd_line`, their category keys are missing from the ERP category master (`silver.erp_px_cat_g1v2`). Querying `gold.fact_sales` (`WHERE product_key BETWEEN 552 AND 558`) confirmed **0 historical sales** for these items.
- **Decision:** Identified the missing ERP master records (`Components` / `Pedals`), verified zero downstream revenue distortion, and prevented `NULL` dimension members from propagating into BI reports by applying explicit fallback handling (`COALESCE(..., 'n/a')` or mapped `'Components'`), while flagging the 7 SKUs for upstream ERP Master Data remediation.
- **Rationale:** Unhandled `NULL` attributes in dimension tables generate `(Blank)` buckets in downstream BI visuals and skew category-level aggregations. Documenting and isolating the gap bridges technical ETL execution with real-world Master Data Management (MDM) governance.
