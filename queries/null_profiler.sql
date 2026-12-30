-- NULL profile for every column in one table
DECLARE @schema SYSNAME = 'dbo';
DECLARE @table  SYSNAME = 'Transactions';   -- change this
DECLARE @sql    NVARCHAR(MAX);

SELECT @sql = STRING_AGG(CAST(
    'SELECT ''' + c.name + ''' AS column_name, '
  + 'COUNT(*) AS total_rows, '
  + 'COUNT(*) - COUNT(' + QUOTENAME(c.name) + ') AS null_count, '
  + 'CAST(100.0 * (COUNT(*) - COUNT(' + QUOTENAME(c.name) + ')) / NULLIF(COUNT(*),0) AS DECIMAL(5,1)) AS pct_null '
  + 'FROM ' + QUOTENAME(@schema) + '.' + QUOTENAME(@table)
  AS NVARCHAR(MAX)), ' UNION ALL ')
  WITHIN GROUP (ORDER BY c.column_id)
FROM sys.columns c
WHERE c.object_id = OBJECT_ID(QUOTENAME(@schema) + '.' + QUOTENAME(@table));

SET @sql = 'SELECT * FROM (' + @sql + ') x ORDER BY null_count DESC, column_name;';

EXEC sys.sp_executesql @sql;