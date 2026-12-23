/* Kim-ETLstack | seed.sql  (demo helpdesk, synthetic data)
   Loads the two sample CSVs into stg, runs Stage 2 and Stage 3, then prints the row count of every stage.
   Run it in an EMPTY TEST DATABASE, after the schemas in 00 and the scripts 01-04. It writes to stg and core.
   Safe to re-run: it removes its own rows first. It stops without changes if it finds rows that are not from the demo.
   Run the whole file at once. It is one batch on purpose, so an error stops everything.
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @load_id varchar(64) = 'demo-seed';
DECLARE @loaded_at datetime2(0) = SYSUTCDATETIME();
DECLARE @codes TABLE (category_code nvarchar(50) PRIMARY KEY);
INSERT @codes VALUES (N'ACC'), (N'HW'), (N'SW'), (N'NET');
DECLARE @tickets TABLE (ticket_id varchar(20) PRIMARY KEY);
INSERT @tickets VALUES ('T-0001'), ('T-0002'), ('T-0003'), ('T-0004'), ('T-0005'), ('T-0006'),
                       ('T-0007'), ('T-0008'), ('T-0009'), ('T-0010'), ('T-0011');

-- Guard: any row that is not from the demo stops the script.
IF EXISTS (SELECT 1 FROM stg.helpdesk_tickets WHERE _load_id <> @load_id)
   OR EXISTS (SELECT 1 FROM stg.sharepoint_category_mapping AS m
              WHERE NOT EXISTS (SELECT 1 FROM @codes AS c WHERE c.category_code = m.category_code))
   OR EXISTS (SELECT 1 FROM stg.tickets_clean AS t
              WHERE NOT EXISTS (SELECT 1 FROM @tickets AS d WHERE d.ticket_id = t.ticket_id))
   OR EXISTS (SELECT 1 FROM core.fact_ticket AS f
              WHERE NOT EXISTS (SELECT 1 FROM @tickets AS d WHERE d.ticket_id = f.ticket_id))
   OR EXISTS (SELECT 1 FROM core.dim_category AS k
              WHERE k.category_code <> N'UNKNOWN'
                AND NOT EXISTS (SELECT 1 FROM @codes AS c WHERE c.category_code = k.category_code))
BEGIN;
    THROW 50010, 'Rows that are not from the demo were found. Use an empty test database.', 1;
END;

BEGIN TRANSACTION;

DELETE FROM core.fact_ticket;
DELETE FROM core.dim_category WHERE category_code <> N'UNKNOWN';
DELETE FROM stg.tickets_clean;
DELETE FROM stg.sharepoint_category_mapping;
DELETE FROM stg.helpdesk_tickets;

-- Stage 1: source_tickets.csv, 12 rows as-is. An empty CSV field is NULL, never '' ('' would become 1900-01-01).
INSERT INTO stg.helpdesk_tickets
    (ticket_id, requester_id, category_code, priority, status, created_at_utc, resolved_at_utc, updated_at_utc, _load_id, _loaded_at_utc)
VALUES
    ('T-0001', 'R-101', 'ACC',  'High',   'Resolved',    '2026-01-03T09:10:00', '2026-01-03T13:40:00', '2026-01-03T13:40:00', @load_id, @loaded_at),
    ('T-0002', 'R-102', 'HW',   'Low',    'Open',        '2026-01-05T11:00:00', NULL,                  '2026-01-05T11:00:00', @load_id, @loaded_at),
    ('T-0003', 'R-103', 'sw',   'Medium', 'Open',        '2026-01-07T08:30:00', NULL,                  '2026-01-07T08:30:00', @load_id, @loaded_at),
    ('T-0003', 'R-103', 'SW',   'Medium', 'Resolved',    '2026-01-07T08:30:00', '2026-01-09T10:00:00', '2026-01-09T10:00:00', @load_id, @loaded_at),
    ('T-0004', 'R-104', 'ACC',  'Medium', 'Resolved',    '2026-01-12T15:00:00', '2026-01-12T16:15:00', '2026-01-12T16:15:00', @load_id, @loaded_at),
    ('T-0005', 'R-101', 'NET',  'High',   'Resolved',    '2026-01-20T07:45:00', '2026-01-21T09:00:00', '2026-01-21T09:00:00', @load_id, @loaded_at),
    ('T-0006', 'R-105', 'HW',   'Low',    'Resolved',    '2026-01-25T10:00:00', NULL,                  '2026-01-26T12:00:00', @load_id, @loaded_at),
    ('T-0007', 'R-106', 'SW',   'High',   'In Progress', '2026-02-02T09:00:00', NULL,                  '2026-02-03T09:00:00', @load_id, @loaded_at),
    ('T-0008', 'R-107', 'ACC',  'Low',    'Resolved',    '2026-02-04T14:00:00', '2026-02-04T14:30:00', '2026-02-04T14:30:00', @load_id, @loaded_at),
    ('T-0009', 'R-108', 'NET',  'Medium', 'Resolved',    '2026-02-10T08:00:00', '2026-02-11T17:00:00', '2026-02-11T17:00:00', @load_id, @loaded_at),
    ('T-0010', 'R-102', 'HW',   'High',   'Resolved',    '2026-02-15T12:00:00', '2026-02-15T18:30:00', '2026-02-15T18:30:00', @load_id, @loaded_at),
    ('T-0011', 'R-109', 'NET9', 'Low',    'Open',        '2026-02-20T16:00:00', NULL,                  '2026-02-20T16:00:00', @load_id, @loaded_at);

-- Stage 1: source_category_mapping.csv, 4 rows.
INSERT INTO stg.sharepoint_category_mapping (category_code, category_name, team)
VALUES
    (N'ACC', N'Account access', N'Identity'),
    (N'HW',  N'Hardware',       N'Field support'),
    (N'SW',  N'Software',       N'Applications'),
    (N'NET', N'Network',        N'Infrastructure');

-- Stage 2 and Stage 3: the dimension loads before the fact.
EXEC stg.usp_clean_tickets @window_start_utc = '2026-01-01T00:00:00', @window_end_utc = '2026-03-01T00:00:00';
EXEC core.usp_load_dim_category;
EXEC core.usp_load_fact_ticket;
EXEC core.usp_assert_fact_ticket_grain;

COMMIT TRANSACTION;

-- Result: actual must equal expected on every line.
SELECT step, actual, expected
FROM (
    SELECT 1 AS n, 'Stage 1: ticket rows landed' AS step, COUNT(*) AS actual, 12 AS expected FROM stg.helpdesk_tickets
    UNION ALL SELECT 2, 'Stage 1: mapping rows landed', COUNT(*), 4 FROM stg.sharepoint_category_mapping
    UNION ALL SELECT 3, 'Stage 2: tickets after dedupe', COUNT(*), 11 FROM stg.tickets_clean
    UNION ALL SELECT 4, 'Stage 3: categories (4 + UNKNOWN)', COUNT(*), 5 FROM core.dim_category
    UNION ALL SELECT 5, 'Stage 3: tickets in the fact', COUNT(*), 11 FROM core.fact_ticket
    UNION ALL SELECT 6, 'Stage 4: status says Resolved', COUNT(*), 8 FROM serve.fact_ticket WHERE status = 'Resolved'
    UNION ALL SELECT 7, 'Stage 4: counted as resolved', COUNT(*), 7 FROM serve.fact_ticket WHERE is_resolved = 1
    UNION ALL SELECT 8, 'Stage 4: category UNKNOWN', COUNT(*), 1 FROM serve.fact_ticket WHERE category_code = N'UNKNOWN'
) AS r
ORDER BY n;
