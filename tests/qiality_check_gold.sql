/*
-------------------------------------------------------------------------------
GOLD LAYER - DATA QUALITY & INTEGRITY VALIDATION
-------------------------------------------------------------------------------
Objective : Validate dimensional model reliability prior to BI consumption.
Scope     : 
    1. Uniqueness of surrogate keys across dimension tables.
    2. Referential integrity between fact and dimension tables.

Rule      : Every query must return 0 rows (zero tolerance for anomalies).
-------------------------------------------------------------------------------
*/

-- ----------------------------------------------------------------------------
-- 1. DIMENSION: gold.dim_customers (Surrogate Key Uniqueness)
-- ----------------------------------------------------------------------------
SELECT
    customer_key,
    COUNT(*) AS duplicate_count
FROM gold.dim_customers
GROUP BY customer_key
HAVING COUNT(*) > 1;


-- ----------------------------------------------------------------------------
-- 2. DIMENSION: gold.dim_products (Surrogate Key Uniqueness)
-- ----------------------------------------------------------------------------
SELECT
    product_key,
    COUNT(*) AS duplicate_count
FROM gold.dim_products
GROUP BY product_key
HAVING COUNT(*) > 1;


-- ----------------------------------------------------------------------------
-- 3. FACT: gold.fact_sales (Orphaned Keys / Referential Integrity Check)
-- ----------------------------------------------------------------------------
SELECT *
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c
    ON c.customer_key = f.customer_key
LEFT JOIN gold.dim_products p
    ON p.product_key = f.product_key
WHERE p.product_key IS NULL
   OR c.customer_key IS NULL;
