--Get rid of the null and duplicate values.
select * from (
	select *, 
	row_number() over (partition by cci.cst_id order by cci.cst_create_date desc) 
	as flag_last from bronze.crm_cust_info cci where cci.cst_id is not null
) as t where t.flag_last = 1;

--Check the unwanted space in the string spaces.
select cci.cst_firstname  from bronze.crm_cust_info cci where cci.cst_firstname != Trim(cci.cst_firstname);
select cci.cst_lastname   from bronze.crm_cust_info cci where cci.cst_lastname != Trim(cci.cst_lastname);
select cci.cst_gndr   from bronze.crm_cust_info cci where cci.cst_gndr != Trim(cci.cst_gndr);

--Data Standardization and consistency
select distinct cci.cst_gndr  from bronze.crm_cust_info cci 

--Transformations

--crm_cust_info table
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

--crm_prd_info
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
