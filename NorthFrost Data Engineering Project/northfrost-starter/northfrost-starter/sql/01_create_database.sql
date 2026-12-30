-- Creates the training database and the raw landing tables. Safe to run again.
IF DB_ID(N'Northfrost') IS NULL
    CREATE DATABASE Northfrost;
GO
USE Northfrost;
GO
IF SCHEMA_ID(N'raw')  IS NULL EXEC (N'CREATE SCHEMA raw');
IF SCHEMA_ID(N'core') IS NULL EXEC (N'CREATE SCHEMA core');
IF SCHEMA_ID(N'mart') IS NULL EXEC (N'CREATE SCHEMA mart');
GO
-- Raw tables keep every value as text, exactly as it arrived. Typing happens in core.
DROP TABLE IF EXISTS raw.customers, raw.sites, raw.devices, raw.readings;
CREATE TABLE raw.customers (customer_id nvarchar(50), customer_name nvarchar(200), region nvarchar(50), signup_date nvarchar(50));
CREATE TABLE raw.sites     (site_id nvarchar(50), customer_id nvarchar(50), site_name nvarchar(200), site_type nvarchar(50));
CREATE TABLE raw.devices   (device_id nvarchar(50), site_id nvarchar(50), device_type nvarchar(50), firmware nvarchar(50), installed_on nvarchar(50), status nvarchar(50));
CREATE TABLE raw.readings  (message_id nvarchar(50), device_id nvarchar(50), recorded_at nvarchar(50), received_at nvarchar(50), temperature nvarchar(50), battery_pct nvarchar(50));
GO
