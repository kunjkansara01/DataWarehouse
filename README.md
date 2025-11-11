# SQL Data Warehouse Project (Bronze/Silver/Gold)

This repository contains a small, end-to-end SQL Server data warehouse built with the Medallion Architecture:

- Bronze: raw ingestion from CSV (BULK INSERT)
- Silver: cleansing, standardization, and modeling-ready tables
- Gold: business-ready views (star schema) for analytics

Everything runs locally on SQL Server (e.g., SQLEXPRESS) and can be executed via the included PowerShell scripts.

---

## Prerequisites

- Windows with PowerShell
- SQL Server (e.g., SQL Server Express) with Windows Authentication
- `sqlcmd` available in PATH (installed with SSMS or SQL Server tools)

Optional but useful:
- SQL Server Management Studio (SSMS) for exploring the database and running queries

---

## Repository Structure

```
.
├─ datasets/
│  ├─ source_crm/
│  │  ├─ cust_info.csv
│  │  ├─ prd_info.csv
│  │  └─ sales_details.csv
│  └─ source_erp/
│     ├─ CUST_AZ12.csv
│     ├─ LOC_A101.csv
│     └─ PX_CAT_G1V2.csv
├─ scripts/
│  ├─ init_database.sql               # Creates database + bronze/silver/gold schemas
│  ├─ setup_datasets.ps1              # Copies datasets to the folder used by BULK INSERT
│  ├─ run_end_to_end.ps1              # Orchestrates full run (init -> bronze -> silver -> gold)
│  ├─ bronze/
│  │  ├─ ddl_bronze.sql               # Bronze tables
│  │  └─ proc_load_bronze.sql         # BULK INSERT from CSVs into bronze
│  ├─ silver/
│  │  ├─ ddl_silver.sql               # Silver tables
│  │  └─ proc_load_silver.sql         # Transform/clean from bronze to silver
│  └─ gold/
│     └─ ddl_gold.sql                 # Gold views (dimensions + fact)
├─ tests/
│  ├─ quality_checks_silver.sql       # Data quality checks for silver
│  └─ quality_checks_gold.sql         # Data quality checks for gold
└─ LICENSE
```

---

## Quick Start

1) Prepare datasets for BULK INSERT

The bronze loader expects CSVs under `C:\sql\dwh_project\datasets` (with specific filenames). Run the helper script to copy the repo CSVs to that location with the expected names and attempt to grant read access to SQL Server service accounts:

```powershell
./scripts/setup_datasets.ps1
```

2) Run the end-to-end pipeline

This will create the `DataWarehouse` database (dropping it if it exists), create bronze/silver tables, create load procedures, load bronze and silver, and create gold views.

```powershell
./scripts/run_end_to_end.ps1 -ServerInstance ".\SQLEXPRESS" -Database "DataWarehouse"
```

Notes:
- Change `-ServerInstance` if your SQL Server instance is not `SQLEXPRESS`.
- The script uses Windows Authentication (`-E` to `sqlcmd`). Ensure your account can create databases.

3) Run data quality checks (optional but recommended)

Open the `.sql` files in SSMS and execute against `DataWarehouse`, or run via `sqlcmd`:

```powershell
sqlcmd -S .\SQLEXPRESS -E -d DataWarehouse -i tests\quality_checks_silver.sql
sqlcmd -S .\SQLEXPRESS -E -d DataWarehouse -i tests\quality_checks_gold.sql
```

4) Explore the results

Example queries:

```sql
SELECT TOP 10 * FROM gold.dim_customers;
SELECT TOP 10 * FROM gold.dim_products;
SELECT TOP 10 * FROM gold.fact_sales;
```

---

## How It Works

- Bronze layer
  - Tables are defined in `scripts/bronze/ddl_bronze.sql`.
  - `scripts/bronze/proc_load_bronze.sql` uses `BULK INSERT` to load CSVs from `C:\sql\dwh_project\datasets`.
- Silver layer
  - Tables are defined in `scripts/silver/ddl_silver.sql`.
  - `scripts/silver/proc_load_silver.sql` cleans and standardizes data (dates, codes, derived values).
- Gold layer
  - Views are defined in `scripts/gold/ddl_gold.sql` to present star-schema-like dimensions and a fact view.

The orchestrator `scripts/run_end_to_end.ps1` runs these pieces in order using `sqlcmd`.

---

## Troubleshooting

- BULK INSERT cannot open file
  - Ensure the files exist under `C:\sql\dwh_project\datasets\...`.
  - Make sure the SQL Server service account has read permission on `C:\sql\dwh_project\datasets`. The setup script attempts to grant common service accounts access; you can grant manually with `icacls` if needed.
- `sqlcmd` is not recognized
  - Install SSMS or the SQL Server command-line utilities and ensure `sqlcmd` is in PATH.
- Cannot connect to `.\SQLEXPRESS`
  - Verify your instance name and that SQL Server is running. Replace `-ServerInstance` with your actual instance.

---

## License

This project is licensed under the [MIT License](LICENSE).

