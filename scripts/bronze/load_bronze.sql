/*
===============================================================================
PostgreSQL Bronze Loader: CSV files -> bronze tables

Run from the repository root with psql:
  psql -h localhost -p 5432 -U postgres -d datawarehouse -v ON_ERROR_STOP=1 -f scripts/bronze/load_bronze.sql

Important:
- This is a psql script, not a stored procedure.
- \copy reads files from the client machine running psql.
- Paths are repository-relative, so the command must be run from the repo root.
- The load is a full refresh: existing bronze rows are truncated first.
===============================================================================
*/

\set ON_ERROR_STOP on
\timing on

\echo '================================================'
\echo 'Loading Bronze Layer'
\echo '================================================'

--Table: crm_cust_info

BEGIN;

\echo '>> Truncating table: bronze.crm_cust_info'
TRUNCATE TABLE bronze.crm_cust_info;

\echo '>> Loading CSV: datasets/source_crm/cust_info.csv'
\copy bronze.crm_cust_info (cst_id,cst_key,cst_firstname,cst_lastname,cst_marital_status,cst_gndr,cst_create_date) FROM 'datasets/source_crm/cust_info.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '', QUOTE '"', ESCAPE '"');

COMMIT;

\echo '>> Row count: bronze.crm_cust_info'
SELECT COUNT(*) AS row_count
FROM bronze.crm_cust_info;


--Table: crm_prd_info

BEGIN;

\echo '>> Truncating table: bronze.crm_prd_info'
TRUNCATE TABLE bronze.crm_prd_info;

\echo '>> Loading CSV: datasets/source_crm/cust_info.csv'
\copy bronze.crm_prd_info (prd_id, prd_key, prd_nm, prd_cost, prd_line, prd_start_dt, prd_end_dt) FROM 'datasets/source_crm/prd_info.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '', QUOTE '"', ESCAPE '"');

COMMIT;

\echo '>> Row count: bronze.crm_prd_info'
SELECT COUNT(*) AS row_count
FROM bronze.crm_prd_info;

--Table: crm_sales_details

BEGIN;

\echo '>> Truncating table: bronze.crm_sales_details'
TRUNCATE TABLE bronze.crm_sales_details;

\echo '>> Loading CSV: datasets/source_crm/sales_details.csv'
\copy bronze.crm_sales_details (sls_ord_num, sls_prd_key, sls_cust_id, sls_order_dt, sls_ship_dt, sls_due_dt, sls_sales, sls_quantity, sls_price) FROM 'datasets/source_crm/sales_details.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '', QUOTE '"', ESCAPE '"');

COMMIT;

\echo '>> Row count: bronze.crm_sales_details'
SELECT COUNT(*) AS row_count
FROM bronze.crm_sales_details;

--Table: erp_cust_az12

BEGIN;

\echo '>> Truncating table: bronze.erp_cust_az12'
TRUNCATE TABLE bronze.erp_cust_az12;

\echo '>> Loading CSV: datasets/source_erp/CUST_AZ12.csv'
\copy bronze.erp_cust_az12 (CID,BDATE,GEN) FROM 'datasets/source_erp/CUST_AZ12.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '', QUOTE '"', ESCAPE '"');

COMMIT;

\echo '>> Row count: bronze.erp_cust_az12'
SELECT COUNT(*) AS row_count
FROM bronze.erp_cust_az12;

--Table: erp_loc_a101

BEGIN;

\echo '>> Truncating table: bronze.erp_loc_a101'
TRUNCATE TABLE bronze.erp_loc_a101;

\echo '>> Loading CSV: datasets/source_erp/LOC_A101.csv'
\copy bronze.erp_loc_a101 (CID,CNTRY) FROM 'datasets/source_erp/LOC_A101.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '', QUOTE '"', ESCAPE '"');

COMMIT;

\echo '>> Row count: bronze.erp_loc_a101'
SELECT COUNT(*) AS row_count
FROM bronze.erp_loc_a101;

--Table: erp_px_cat_g1v2

BEGIN;

\echo '>> Truncating table: bronze.erp_px_cat_g1v2'
TRUNCATE TABLE bronze.erp_px_cat_g1v2;

\echo '>> Loading CSV: datasets/source_erp/PX_CAT_G1V2.csv'
\copy bronze.erp_px_cat_g1v2 (ID, CAT, SUBCAT, MAINTENANCE) FROM 'datasets/source_erp/PX_CAT_G1V2.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '', QUOTE '"', ESCAPE '"');

COMMIT;

\echo '>> Row count: bronze.erp_px_cat_g1v2'
SELECT COUNT(*) AS row_count
FROM bronze.erp_px_cat_g1v2;

\echo '================================================'
\echo 'Bronze Layer Load Completed'
\echo '================================================'
