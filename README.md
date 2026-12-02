# Data Warehouse and Analytics Project

Welcome to the **Data Warehouse and Analytics Project** repository 🚀  
This project demonstrates a comprehensive data warehousing and analytics solution, from building an end-to-end data warehouse to generating actionable business insights. Designed as a portfolio project, it highlights industry best practices in data engineering and analytics.

---

## 🏗️ Architecture & Data Flow

This solution follows the **Medallion Architecture** (**Bronze**, **Silver**, and **Gold** layers) implemented in **SQL Server**:

![Architecture des données](docs/project_data_architecture.jpg)




- **Bronze Layer:** Raw ingestion of CSV source files from ERP and CRM systems without transformation.
- **Silver Layer:** Data cleansing, standardization, deduplication, and normalization.
- **Gold Layer:** Business-ready Star Schema (`fact_sales`, `dim_customers`, `dim_products`) optimized for analytical queries.

---

## 📋 Project Requirements

### 1. Building the Data Warehouse (Data Engineering)
- **Objective:** Develop a modern data warehouse using SQL Server to consolidate sales data, enabling analytical reporting and informed decision-making.
- **Data Sources:** Import data from two source systems (**ERP** and **CRM**) provided as CSV files.
- **Data Quality:** Cleanse and resolve data quality issues prior to analysis.
- **Integration:** Combine both sources into a single, user-friendly data model designed for analytical queries.
- **Scope:** Focus on the latest dataset only; historization of data is not required.
- **Documentation:** Provide clear documentation of the data model to support both business stakeholders and analytics teams.

### 2. BI: Analytics & Reporting (Data Analysis)
- **Objective:** Develop SQL-based analytics to deliver detailed insights into:
  - **Customer Behavior**
  - **Product Performance**
  - **Sales Trends**

---

## ✨ Custom Enhancements & Documentation (`docs/`)

Beyond the core implementation, this repository includes **custom data quality rules and architectural refinements** (such as CRM/ERP master-source prioritization and edge-case handling).  

All technical modifications, transformation rationales, and schema definitions are documented in the **`docs/`** directory:

- **[Technical Decisions & Customizations (`docs/technical_decisions.md`)](docs/technical_decisions.md):** Detailed log of custom SQL transformations, master-source rules, and data quality fixes applied across the Silver and Gold layers.
- **[Data Catalog (`docs/data_catalog.md`)](docs/data_catalog.md):** Complete dictionary of Gold layer tables, columns, data types, and business rules.
- **[Star Schema Diagram (`docs/star_schema.png`)](docs/star_schema.png):** Visual representation of relationships between fact and dimension tables.

---

## 📂 Repository Structure

```text
├── datasets/               # Raw CSV source files (CRM & ERP)
├── docs/                   # Architecture diagrams, data catalog & custom technical decisions
│   ├── architecture_dwh.png
│   ├── star_schema.png
│   ├── data_catalog.md
│   └── technical_decisions.md
├── scripts/                # SQL DDL & ETL scripts organized by Medallion layer
│   ├── bronze/
│   ├── silver/
│   └── gold/
└── README.md               # Project overview and documentation guide
