# Data Warehouse and Analytics Project
Building a modern data warehouse with SQL server, including ETL processes, data modeling, and analytics

## 📒 Project Overview
1. Design the architecture: a modern data warehouse with 3 layers, bronze, silver and gold.
2. Build the ETL pipelines: load the source files and move the data through the layers.
3. Model the data: facts and dimensions, ready for reports.
4. Analyze it: answer business questions with SQL.

## ✅ Project Requirements
### Building the Data Warehouse (Data Engineering)
#### Objective
Develop a modern data warehouse using SQL Server to consolidate sales data, enabling analytical reporting and informed decision-making.

#### Specifications
- Data Sources: Import data from two source systems (ERP and CRM) provided as CSV files.
- Data Quality: Cleanse and resolve data quality issues prior to analysis.
- Integration: Combine both sources into a single, user-friendly data model designed for analytical queries.
- Scope: Focus on the latest dataset only; historization of data is not required.
- Documentation: Provide clear documentation of the data model to support both business stakeholders and analytics teams.

## ⚙️ Setup
The folder structure should look like this
```
sql-data-warehouse-project/
├── 00_setup/               the setup guide
├── 01_datasets/            the six source files the project loads
│   ├── source_crm/         three files from the CRM system
│   └── source_erp/         three files from the ERP system
├── 02_docs/                the requirements, the diagrams and the notes
├── 03_scripts/             the project scripts, in the order of the videos
│   ├── init_database.sql   creates the database: run it first
│   ├── bronze/             loads the raw files
│   ├── silver/             cleans and prepares the data
│   └── gold/               builds the tables for analysis
└── 04_tests/               checks the quality of the silver and gold data
```
