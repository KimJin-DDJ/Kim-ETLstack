/* Kim-ETLstack | paste_ids_template.sql   (T-SQL, AGENT_MASKED)
   Query ID: T-YYYY-MM-DD-NN      Target: <server>/<database>      Purpose: <one line>
   Expected grain of result 2: one row per input ID.

   How to use: paste IDs (one per line, digits only, leading zeros kept) between the markers.
   Result 1 always comes first: target, identity, and input checks. If input is empty, invalid
   or over the limit, result 2 returns no rows.
*/
SET NOCOUNT ON;
DECLARE @max_ids int = 500;
DECLARE @raw nvarchar(max) = N'
--- PASTE IDS BELOW THIS LINE ---
00012345
00067890
--- PASTE IDS ABOVE THIS LINE ---
';

DECLARE @lines TABLE (line_no int IDENTITY(1,1), val nvarchar(200));
INSERT @lines (val)
SELECT LTRIM(RTRIM(REPLACE(value, CHAR(13), N'')))
FROM STRING_SPLIT(@raw, CHAR(10))
WHERE LTRIM(RTRIM(REPLACE(value, CHAR(13), N''))) <> N''
  AND value NOT LIKE N'%---%';

DECLARE @n_total int    = (SELECT COUNT(*) FROM @lines);
DECLARE @n_invalid int  = (SELECT COUNT(*) FROM @lines WHERE val LIKE N'%[^0-9]%');
DECLARE @n_distinct int = (SELECT COUNT(DISTINCT val) FROM @lines);
DECLARE @ok bit = CASE WHEN @n_total = 0 OR @n_invalid > 0 OR @n_distinct > @max_ids THEN 0 ELSE 1 END;

-- Result 1: preflight (safe to share)
SELECT @@SERVERNAME AS server_name, DB_NAME() AS database_name, SUSER_SNAME() AS login_name,
       @n_total AS ids_received, @n_distinct AS ids_distinct, @n_total - @n_distinct AS ids_duplicated,
       @n_invalid AS ids_invalid, @max_ids AS id_limit,
       CASE @ok WHEN 1 THEN 'OK' ELSE 'STOPPED: fix input' END AS input_status;

-- Result 2: business result, masked; runs only when input is valid
SELECT '#' + LOWER(LEFT(CONVERT(varchar(64), HASHBYTES('SHA2_256', CAST(i.val AS varchar(100))), 2), 10)) AS id_token,  -- same token as MySQL SHA2 / Python (standards/OUTPUT_PRIVACY.md)
       CASE WHEN f.ticket_id IS NULL THEN 'not found' ELSE 'found' END AS match_status,
       f.status, f.created_date, f.is_resolved
FROM (SELECT DISTINCT val FROM @lines) AS i
LEFT JOIN core.fact_ticket AS f ON f.ticket_id = i.val      -- replace with your table and key
WHERE @ok = 1;
