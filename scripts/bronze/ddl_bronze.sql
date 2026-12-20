--Create table for each source file in the bronze layer

-- Befor each table creation adding checks for if table and schema exists or not

CREATE SCHEMA IF NOT EXISTS bronze;

create table if not exists bronze.crm_cust_info(
	cst_id int,
	cst_key text,
	cst_firstname text,
	cst_lastname text,
	cst_marital_status text,
	cst_gndr text,
	cst_create_date date
);

create table if not exists bronze.crm_prd_info(
	prd_id int,
	prd_key text,
	prd_nm text,
	prd_cost int,
	prd_line text,
	prd_start_dt date,
	prd_end_dt date
);

create table if not exists bronze.crm_sales_details(
	sls_ord_num text,
	sls_prd_key text,
	sls_cust_id INT,
	sls_order_dt int,
	sls_ship_dt int,
	sls_due_dt int,
	sls_sales int,
	sls_quantity int,
	sls_price int
);

create table if not exists bronze.erp_cust_az12(
	CID text,
	BDATE date,
	GEN text
);

create table if not exists bronze.erp_loc_a101(
	CID text,
	CNTRY text
);

create table if not exists bronze.erp_px_cat_g1v2(
	ID text,
	CAT text,
	SUBCAT text,
	MAINTENANCE text
);