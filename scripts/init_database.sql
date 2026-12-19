-- Create Database 'DataWarehouse'
create database DataWarehouse

-- Drop and recreate the 'DataWarehouse' database
DROP DATABASE IF EXISTS "DataWarehouse" WITH (FORCE);

-- Create schemas
create schema bronze;
create schema silver;
create schema gold;