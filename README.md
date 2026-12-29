# Azure Banking Data Engineering Project

An end-to-end banking data engineering project built using Microsoft Azure. This project demonstrates data ingestion, orchestration, transformation, data quality validation, and analytical aggregation using Azure Data Factory, Azure Data Lake Storage Gen2, and Azure Databricks.

The project follows the **Medallion Architecture (Bronze, Silver, and Gold)** to organize and process banking data.

## Architecture

**Azure SQL Database → Azure Data Factory → Azure Data Lake Storage Gen2 → Azure Databricks → Delta Lake**

## Azure Data Factory Pipeline

The pipeline uses a metadata-driven approach to ingest multiple banking tables with full and incremental loading strategies.

![Azure Data Factory Pipeline](Screenshot/Pipeline.png)

## Technologies Used

| Technology | Purpose |
|---|---|
| Azure SQL Database | Source database |
| Azure Data Factory | Data ingestion and orchestration |
| Azure Data Lake Storage Gen2 | Data storage and landing layer |
| Azure Databricks | Data processing and transformation |
| Apache Spark | Distributed data processing |
| PySpark | Data cleansing and transformation |
| Delta Lake | Reliable storage of processed data |
| Unity Catalog | Data governance and access management |
| SQL | Database design and metadata management |
| GitHub | Version control |

## Repository Structure

```text
azure-banking-data-engineering-project/
│
├── Databricks/
│   ├── Bronze/
│   ├── silver/
│   └── gold/
│
├── Screenshot/
│   └── Pipeline.png
│
├── dataset/
│   ├── ds_banking_parquet.json
│   └── ds_banking_sql.json
│
├── factory/
│   └── sfinanceprojectadf.json
│
├── linkedService/
│   ├── s_ls_banking_adb.json
│   ├── s_ls_banking_parquet.json
│   └── s_ls_banking_sql.json
│
├── pipeline/
│   └── financePipeline.json
│
├── sql/
│   ├── 01_create_source_tables.sql
│   ├── 02_create_control_tables.sql
│   ├── 03_create_control_procedures.sql
│   └── 04_insert_sample_data.sql
│
├── .gitignore
├── LICENSE
├── publish_config.json
└── README.md
```

## Project Workflow

### 1. Source Database – Azure SQL Database

Azure SQL Database is used as the source system for banking data.

The project includes the following source tables:

- `accounts`
- `branches`
- `business_calendar`
- `customers`
- `kyc_history`
- `transactions`

Settlement data is provided separately through a sample CSV file.

SQL scripts are included in the `sql/` directory for:
- Source table creation.
- Primary key and foreign key constraints.
- Data validation constraints.
- Control schema and metadata tables.
- Stored procedures for extraction tracking and batch processing.
- Sample data insertion.

### 2. Data Ingestion – Azure Data Factory

Azure Data Factory is used to orchestrate the data ingestion process.

Key implementations:

- Metadata-driven pipeline.
- Lookup activity to retrieve source configuration.
- ForEach activity for dynamic table processing.
- Copy Data activity for data movement.
- Full load and incremental load strategies.
- High-watermark-based incremental extraction.
- Extraction run tracking using control tables.

The ingested data is stored in Azure Data Lake Storage Gen2.

### 3. Bronze Layer – Raw Data

The Bronze layer stores the ingested source data in Delta format.

Key implementations:

- Reads data from ADLS Gen2.
- Creates Bronze Delta tables.
- Preserves source data for downstream processing.
- Adds ingestion metadata such as batch ID, load mode, source, and ingestion time.
- Ingests settlement data from a sample CSV file.

### 4. Silver Layer – Data Cleansing and Validation

The Silver layer processes and validates data using PySpark.

Key implementations:

- Data type conversion.
- Primary key validation.
- Null value checks.
- Duplicate detection and deduplication.
- Transaction data validation.
- Settlement amount validation.
- Business date derivation using the Asia/Kolkata timezone.

### 5. Gold Layer – Business Aggregations

The Gold layer contains aggregated Delta tables designed for analytical reporting.

**Daily Transaction Summary**

Table: `gold.daily_transaction_summary`

Aggregations include:
- Total transactions.
- Total transaction amount.
- Average transaction amount.

Grouped by:
- Business date.
- Currency.
- Transaction type.
- Transaction status.

**Daily Settlement Summary**

Table: `gold.daily_settlement_summary`

Aggregations include:
- Total settlements.
- Total gross amount.
- Total fees.
- Total net amount.

Grouped by:
- Settlement date.
- Currency.
- Processor.
- Settlement status.

## Databricks Catalog Structure

Catalog: `sfinanceprojectadbws`

```text
sfinanceprojectadbws
│
├── bronze
│   ├── accounts
│   ├── branches
│   ├── business_calendar
│   ├── customers
│   ├── kyc_history
│   ├── transactions
│   └── settlements
│
├── silver
│   ├── accounts
│   ├── branches
│   ├── business_calendar
│   ├── customers
│   ├── kyc_history
│   ├── transactions
│   └── settlements
│
└── gold
    ├── daily_transaction_summary
    └── daily_settlement_summary
```

## Key Features

- Metadata-driven data ingestion.
- Full and incremental data loading.
- High-watermark-based extraction.
- Dynamic pipeline execution using ADF activities.
- Bronze, Silver, and Gold data processing.
- Data quality validation and deduplication.
- Delta Lake table storage.
- Business-level aggregations.
- Unity Catalog integration.
- SQL-based source and metadata table management.

## How to Run the Project

1. Set up the required Azure resources.
2. Create the Azure SQL Database and execute the SQL scripts in the `sql/` directory.
3. Configure the Azure Data Factory linked services and datasets.
4. Import and configure the ADF pipeline.
5. Configure ADLS Gen2 access in Azure Databricks.
6. Execute the Bronze notebooks.
7. Execute the Silver notebooks.
8. Execute the Gold notebooks.

**Note:** Azure resources, permissions, linked services, storage configurations, and credentials must be configured in your own environment before execution. The repository contains project source files and configuration exports, not a ready-to-deploy Azure environment.

## Security

- No passwords, access keys, or credentials should be committed.
- Configure connection details securely within Azure.
- Only use synthetic sample data in the repository.
- Do not commit real customer information or sensitive banking records.

---

**Project:** Azure Banking Data Engineering  
**Cloud Platform:** Microsoft Azure  
**Architecture:** Medallion Architecture  
**Languages:** SQL, Python, PySpark
