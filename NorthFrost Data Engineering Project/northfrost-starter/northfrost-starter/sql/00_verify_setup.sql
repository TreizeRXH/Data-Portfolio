-- Run in SSMS. If this returns a row, you have a working database engine.
-- If SSMS cannot connect to anything, you have SSMS but not SQL Server itself.
SELECT  @@SERVERNAME                          AS server_name,
        SERVERPROPERTY('ProductMajorVersion') AS major_version,   -- 17 = 2025, 16 = 2022
        SERVERPROPERTY('Edition')             AS edition;
