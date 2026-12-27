--Transformations

/*
===============================================================================
Run from the repository root with psql:
  psql -h localhost -p 5432 -U postgres -d datawarehouse -v ON_ERROR_STOP=1 -f scripts/silver/load_silver.sql
===============================================================================
*/

\set ON_ERROR_STOP on
\timing on

\echo '================================================'
\echo 'Loading Silver Layer'
\echo '================================================'


select 'Truncating crm_cust_info' as message;

begin;
	--crm_cust_info table
	\echo '>>Truncating crm_cust_info';
	truncate table silver.crm_cust_info;
	\echo '>> Loading crm_cust_info';
	insert into silver.crm_cust_info (cst_id, cst_key, cst_firstname, cst_lastname, cst_gndr, cst_marital_status, cst_create_date)
	select t.cst_id, 
	t.cst_key, 
	Trim(t.cst_firstname) as cst_firstname, 
	trim(t.cst_lastname) as cst_lastname, 
	case 
		when upper(trim(t.cst_gndr)) = 'F' then 'Female' 
		when upper(trim(t.cst_gndr)) = 'M' then 'Male' 
		else 'n/a'
	end as cst_gndr ,
	case 
		when upper(trim(t.cst_marital_status)) = 'S' then 'Single' 
		when upper(trim(t.cst_marital_status)) = 'M' then 'Married' 
		else 'n/a'
	end as cst_marital_status ,
	t.cst_create_date 
	from (
		select *, 
		row_number() over (partition by cci.cst_id order by cci.cst_create_date desc) 
		as flag_last from bronze.crm_cust_info cci where cci.cst_id is not null
	) as t where t.flag_last = 1;
commit;


--crm_prd_info
begin;
	\echo '>> Truncating crm_prd_info' as message;
	truncate table silver.crm_prd_info;
	\echo '>> Loading crm_prd_info' as message;
	insert into silver.crm_prd_info (prd_id, cat_id, prd_key, prd_nm, prd_cost, prd_line, prd_start_dt, prd_end_dt)
	select cpi.prd_id,
	replace(substring(cpi.prd_key, 1, 5), '-', '_') as cat_id,
	substring(cpi.prd_key,7, length(cpi.prd_key)) as prd_key,
	cpi.prd_nm ,
	COALESCE(cpi.prd_cost,0) prd_cost ,
	case upper(trim(cpi.prd_line))
		when 'M' then 'Mountain'
		when 'R' then 'Road'
		when 'S' then 'Other Sales'
		when 'T' then 'Touring'
		else 'n/a'
	end as prd_line,
	cpi.prd_start_dt ,
	lead(cpi.prd_start_dt) over (partition by cpi.prd_key order by cpi.prd_start_dt)-1 as prd_end_dt
	from bronze.crm_prd_info cpi;
end;

--crm_sales_details
begin;
	\echo '>> Truncating crm_sales_details' as message;
	truncate table silver.crm_sales_details;
	\echo '>> Loading crm_sales_details' as message;
	insert into silver.crm_sales_details (sls_ord_num, sls_prd_key, sls_cust_id, sls_order_dt, sls_ship_dt, sls_due_dt, sls_sales, sls_quantity, sls_price)
	select 
		csd.sls_ord_num, 
		csd.sls_prd_key,
		csd.sls_cust_id ,
		case when csd.sls_order_dt = 0 or  length(cast (csd.sls_order_dt as text)) !=8 then null 
			else cast(cast (csd.sls_order_dt as text) as date)
		end as sls_order_dt,
		case when csd.sls_ship_dt = 0 or  length(cast (csd.sls_ship_dt as text)) !=8 then null 
			else cast(cast (csd.sls_ship_dt as text) as date)
		end as sls_ship_dt,
		case when csd.sls_due_dt = 0 or  length(cast (csd.sls_due_dt as text)) !=8 then null 
			else cast(cast (csd.sls_due_dt as text) as date)
		end as sls_due_dt,
		case when csd.sls_sales is null or csd.sls_sales <=0 or csd.sls_sales != csd.sls_quantity * csd.sls_price then csd.sls_quantity * abs(csd.sls_price)
			else csd.sls_sales
		end as sls_sales,
		csd.sls_quantity ,
		case when csd.sls_price is null or csd.sls_price <=0 then csd.sls_sales / nullif(csd.sls_quantity, 0)
			else csd.sls_price
		end as sls_price
	from bronze.crm_sales_details csd;
end;


--erp_cust_az12
begin;
	\echo '>> Truncating erp_cust_az12' as message;
	truncate table silver.erp_cust_az12;
	\echo '>> Loading erp_cust_az12' as message;
	insert into silver.erp_cust_az12 (cid, bdate, gen)
	select l
	case when eca.cid like 'NAS%' then substring(eca.cid, 4, length(eca.cid))
		else eca.cid
	end as cid,
	case when eca.bdate > current_date then null
		else eca.bdate
	end as bdate,
	case when upper(trim(eca.gen)) in ('F', 'FEMALE') then 'Female'
		when upper(trim(eca.gen)) in ('M', 'MALE') then 'Male'
		else 'n/a'
	end as gen
	from bronze.erp_cust_az12 eca;
end;

--erp_loc_a101 
begin;
	\echo '>> Truncating erp_loc_a101' as message;
	truncate table silver.erp_loc_a101;
	\echo '>> Loading erp_loc_a101' as message;
	insert into silver.erp_loc_a101 (cid, cntry)
	select replace(ela.cid, '-', '') cid, 
	case when trim(ela.cntry) = 'DE' then 'Germany'
		when trim(ela.cntry) in ('USA', 'US') then 'United States'
		when trim(ela.cntry) is null or trim(ela.cntry) = '' then 'n/a'
		else trim(ela.cntry)
	end cntry
	from bronze.erp_loc_a101 ela;
end;

--erp_px_cat_g1v2
begin;
	\echo '>> Truncating erp_px_cat_g1v2' as message;
	truncate table silver.erp_px_cat_g1v2;
	\echo '>> Loading erp_px_cat_g1v2' as message;
	insert into silver.erp_px_cat_g1v2 (id, cat, subcat, maintenance )
	select epcgv.id , epcgv.cat , epcgv.subcat , epcgv.maintenance  from bronze.erp_px_cat_g1v2 epcgv;
end;