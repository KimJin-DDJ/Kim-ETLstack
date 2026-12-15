/* Kim-ETLstack | checks_inventory_and_reconcile.sql
   Read-only checks. Give each block its own query ID and file when you use it (see /etl-query).
*/

-- T-<date>-01  Inventory of layer objects (no business data). Grain: one row per object.
SELECT s.name AS schema_name, o.name AS object_name, o.type_desc, o.create_date, o.modify_date
FROM sys.objects o JOIN sys.schemas s ON s.schema_id = o.schema_id
WHERE s.name IN ('stg', 'core', 'serve') AND o.type IN ('U', 'V', 'P')
ORDER BY s.name, o.type_desc, o.name;

-- T-<date>-02  Column dictionary for one object (no business data). Grain: one row per column.
SELECT c.column_id, c.name AS column_name, t.name AS data_type, c.max_length, c.is_nullable
FROM sys.columns c JOIN sys.types t ON t.user_type_id = c.user_type_id
WHERE c.object_id = OBJECT_ID('core.fact_ticket')
ORDER BY c.column_id;

-- T-<date>-03  Grain check. Expected: duplicate_keys = 0, null_keys = 0.
SELECT COUNT(*) AS row_count,
       COUNT(*) - COUNT(DISTINCT ticket_id) AS duplicate_keys,
       SUM(CASE WHEN ticket_id IS NULL THEN 1 ELSE 0 END) AS null_keys
FROM core.fact_ticket;

-- T-<date>-04  Stage reconciliation for one window. Expected: distinct keys equal across stages.
DECLARE @ws datetime2(0) = '2026-01-01', @we datetime2(0) = '2026-02-01';
SELECT 'stg.helpdesk_tickets' AS layer, COUNT(*) AS rows_, COUNT(DISTINCT ticket_id) AS distinct_keys
FROM stg.helpdesk_tickets WHERE updated_at_utc >= @ws AND updated_at_utc < @we
UNION ALL
SELECT 'stg.tickets_clean', COUNT(*), COUNT(DISTINCT ticket_id)
FROM stg.tickets_clean WHERE updated_at_utc >= @ws AND updated_at_utc < @we
UNION ALL
SELECT 'core.fact_ticket', COUNT(*), COUNT(DISTINCT ticket_id)
FROM core.fact_ticket WHERE updated_at_utc >= @ws AND updated_at_utc < @we;

-- S-<date>-05  Same window on the SOURCE (run on the source system). Compare with T-<date>-04.
-- SELECT COUNT(*) AS rows_, COUNT(DISTINCT ticket_id) AS distinct_keys
-- FROM dbo.tickets WHERE updated_at_utc >= '2026-01-01' AND updated_at_utc < '2026-02-01';
