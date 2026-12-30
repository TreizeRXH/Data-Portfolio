--USE Northfrost;

SELECT TOP 5 * FROM devices; --connected to sites table via site_id
SELECT TOP 5 * FROM sites; --connected to customers table via customer_id
SELECT TOP 5 * FROM customers; --contains region info: to get region of devices, need to join sitess to get customer_id and then join to devices
SELECT TOP 5 * FROM readings;

SELECT status, COUNT(*) AS devices--, region
FROM devices d 
JOIN sites s on s.site_id = d.site_id
JOIN customers c on c.customer_id = s.customer_id
GROUP BY status--, region
order by status asc

select count(*) 
from devices

select * from customers

select * from devices