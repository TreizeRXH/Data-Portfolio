-- Run after DE-101 and again after DE-104. Every line should say PASS.
USE Northfrost;
GO
SET NOCOUNT ON;
DROP TABLE IF EXISTS #check;
CREATE TABLE #check (ticket char(6), check_name varchar(80), query nvarchar(max), expected bigint, actual bigint NULL, note nvarchar(400) NULL);
INSERT #check (ticket, check_name, query, expected) VALUES
('DE-101','raw.customers row count',            N'SELECT @n = COUNT(*) FROM raw.customers', 43),
('DE-101','raw.sites row count',                N'SELECT @n = COUNT(*) FROM raw.sites', 120),
('DE-101','raw.devices row count',              N'SELECT @n = COUNT(*) FROM raw.devices', 600),
('DE-101','raw.readings row count',             N'SELECT @n = COUNT(*) FROM raw.readings', 190131),
('DE-104','core.customer has one row each',     N'SELECT @n = COUNT(*) FROM core.customer', 40),
('DE-104','customer names have no extra spaces',N'SELECT @n = COUNT(*) FROM core.customer WHERE DATALENGTH(customer_name) <> DATALENGTH(TRIM(customer_name))', 0),
('DE-104','core.device row count',              N'SELECT @n = COUNT(*) FROM core.device', 600),
('DE-104','core.reading row count',             N'SELECT @n = COUNT(*) FROM core.reading', 185712),
('DE-104','core.reading_reject row count',      N'SELECT @n = COUNT(*) FROM core.reading_reject', 2551),
('DE-104','rejected: unknown device',           N'SELECT @n = COUNT(*) FROM core.reading_reject WHERE reject_reason = ''UNKNOWN_DEVICE''', 1008),
('DE-104','no message is lost or counted twice',N'SELECT @n = (SELECT COUNT(DISTINCT message_id) FROM raw.readings) - (SELECT COUNT(*) FROM core.reading) - (SELECT COUNT(*) FROM core.reading_reject)', 0),
('DE-104','freezers outside -25 to -10 C',      N'SELECT @n = COUNT(*) FROM core.reading r JOIN core.device d ON d.device_id = r.device_id WHERE d.device_type = ''Freezer'' AND r.temperature_c NOT BETWEEN -25 AND -10', 0),
('DE-104','refrigerators outside 0 to 10 C',    N'SELECT @n = COUNT(*) FROM core.reading r JOIN core.device d ON d.device_id = r.device_id WHERE d.device_type = ''Refrigerator'' AND r.temperature_c NOT BETWEEN 0 AND 10', 0),
('DE-104','primary keys on all five core tables',N'SELECT @n = COUNT(*) FROM sys.key_constraints k JOIN sys.tables t ON t.object_id = k.parent_object_id WHERE k.type = ''PK'' AND SCHEMA_NAME(t.schema_id) = ''core'' AND t.name IN (''customer'',''site'',''device'',''reading'',''reading_reject'')', 5);

DECLARE @name varchar(80), @q nvarchar(max), @n bigint;
DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT check_name, query FROM #check;
OPEN c;
FETCH NEXT FROM c INTO @name, @q;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @n = NULL;
    BEGIN TRY
        EXEC sp_executesql @q, N'@n bigint OUTPUT', @n = @n OUTPUT;
        UPDATE #check SET actual = @n WHERE check_name = @name;
    END TRY
    BEGIN CATCH
        UPDATE #check SET note = ERROR_MESSAGE() WHERE check_name = @name;   -- usually a table you have not built yet
    END CATCH;
    FETCH NEXT FROM c INTO @name, @q;
END;
SELECT ticket, check_name, CASE WHEN actual = expected THEN 'PASS' ELSE 'FAIL' END AS result, expected, actual, note
FROM #check ORDER BY ticket, check_name;
