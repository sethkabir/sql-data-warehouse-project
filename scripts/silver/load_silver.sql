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
