/* Kim-ETLstack | 03_core_model.sql  (Stage 3: shared facts and dimensions)
   Writers: core.usp_load_dim_category writes core.dim_category; core.usp_load_fact_ticket writes core.fact_ticket.
   One writer per table. Per-row derived attributes live on the fact (computed here, during the load).
*/

-- Grain: one row per category_code. Key: category_code. Unknown member keeps facts joinable.
CREATE TABLE core.dim_category (
    category_code   nvarchar(50)  NOT NULL CONSTRAINT pk_core_dim_category PRIMARY KEY,
    category_name   nvarchar(200) NOT NULL,
    team            nvarchar(100) NOT NULL
);
INSERT core.dim_category VALUES (N'UNKNOWN', N'Unknown', N'Unassigned');
GO

-- Grain: one row per ticket. Key: ticket_id.
CREATE TABLE core.fact_ticket (
    ticket_id              varchar(20)   NOT NULL CONSTRAINT pk_core_fact_ticket PRIMARY KEY,
    requester_key          varchar(20)   NULL,      -- internal key, never displayed to an agent unmasked
    category_code          nvarchar(50)  NOT NULL,  -- FK to core.dim_category ('UNKNOWN' when missing)
    priority               varchar(10)   NULL,
    status                 varchar(20)   NULL,
    created_at_utc         datetime2(0)  NULL,
    resolved_at_utc        datetime2(0)  NULL,
    created_date           date          NULL,      -- derived per row: period assignment uses created date
    resolution_hours       decimal(9,2)  NULL,      -- derived per row
    is_resolved            bit           NOT NULL,  -- derived per row; rule: status = 'Resolved' AND resolved_at_utc present
    updated_at_utc         datetime2(0)  NOT NULL
);
GO

CREATE OR ALTER PROCEDURE core.usp_load_dim_category
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    MERGE core.dim_category AS t
    USING (
        SELECT UPPER(LTRIM(RTRIM(category_code))) AS category_code,
               MAX(LTRIM(RTRIM(category_name)))   AS category_name,
               MAX(COALESCE(NULLIF(LTRIM(RTRIM(team)), N''), N'Unassigned')) AS team
        FROM stg.sharepoint_category_mapping
        WHERE NULLIF(LTRIM(RTRIM(category_code)), N'') IS NOT NULL
        GROUP BY UPPER(LTRIM(RTRIM(category_code)))
    ) AS s ON t.category_code = s.category_code
    WHEN MATCHED THEN UPDATE SET category_name = s.category_name, team = s.team
    WHEN NOT MATCHED BY TARGET THEN INSERT (category_code, category_name, team)
         VALUES (s.category_code, s.category_name, s.team);
    -- No delete: retiring a category is a business decision, not a load side effect.
END;
GO

CREATE OR ALTER PROCEDURE core.usp_load_fact_ticket
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    MERGE core.fact_ticket AS t
    USING (
        SELECT c.ticket_id,
               c.requester_id AS requester_key,
               COALESCE(d.category_code, N'UNKNOWN') AS category_code,
               c.priority, c.status, c.created_at_utc, c.resolved_at_utc,
               CAST(c.created_at_utc AS date) AS created_date,
               CASE WHEN c.resolved_at_utc >= c.created_at_utc
                    THEN CAST(DATEDIFF(MINUTE, c.created_at_utc, c.resolved_at_utc) / 60.0 AS decimal(9,2)) END AS resolution_hours,
               CASE WHEN c.status = 'Resolved' AND c.resolved_at_utc IS NOT NULL THEN 1 ELSE 0 END AS is_resolved,
               c.updated_at_utc
        FROM stg.tickets_clean c
        LEFT JOIN core.dim_category d ON d.category_code = c.category_code
    ) AS s ON t.ticket_id = s.ticket_id
    WHEN MATCHED AND s.updated_at_utc >= t.updated_at_utc THEN UPDATE SET
        requester_key = s.requester_key, category_code = s.category_code, priority = s.priority,
        status = s.status, created_at_utc = s.created_at_utc, resolved_at_utc = s.resolved_at_utc,
        created_date = s.created_date, resolution_hours = s.resolution_hours, is_resolved = s.is_resolved,
        updated_at_utc = s.updated_at_utc
    WHEN NOT MATCHED BY TARGET THEN INSERT
        (ticket_id, requester_key, category_code, priority, status, created_at_utc, resolved_at_utc,
         created_date, resolution_hours, is_resolved, updated_at_utc)
        VALUES (s.ticket_id, s.requester_key, s.category_code, s.priority, s.status, s.created_at_utc, s.resolved_at_utc,
         s.created_date, s.resolution_hours, s.is_resolved, s.updated_at_utc);
END;
GO

-- Stage 4 validation called by ADF: throws (fails the run) if the grain is broken.
CREATE OR ALTER PROCEDURE core.usp_assert_fact_ticket_grain
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM core.fact_ticket GROUP BY ticket_id HAVING COUNT(*) > 1)
        THROW 50001, 'core.fact_ticket: duplicate ticket_id', 1;
    IF EXISTS (SELECT 1 FROM core.fact_ticket f LEFT JOIN core.dim_category d ON d.category_code = f.category_code WHERE d.category_code IS NULL)
        THROW 50002, 'core.fact_ticket: category_code not in core.dim_category', 1;
END;
GO
